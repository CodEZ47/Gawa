-- Gawa server, migration 4: integrity triggers (docs/supabase-design.md §4.5) and the
-- activity feed (§4.4 `activity`). Trigger functions need no EXECUTE grant: Postgres
-- doesn't check it when a trigger fires. They're all revoked from the API roles.

-- updated_at / version / immutable columns
create trigger touch before insert or update on public.profiles      for each row execute function private.touch_row();
create trigger touch before insert or update on public.groups        for each row execute function private.touch_row();
create trigger touch before insert or update on public.group_members for each row execute function private.touch_row();
create trigger touch before insert or update on public.expenses      for each row execute function private.touch_row();
create trigger touch before insert or update on public.settlements   for each row execute function private.touch_row();

-- One currency per group (v1)
create or replace function private.enforce_group_currency() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.currency is distinct from (select g.currency from public.groups g where g.id = new.group_id) then
    raise exception 'currency must match the group currency' using errcode = '23514';
  end if;
  return new;
end $$;
create trigger group_currency before insert or update on public.expenses    for each row execute function private.enforce_group_currency();
create trigger group_currency before insert or update on public.settlements for each row execute function private.enforce_group_currency();

create or replace function private.lock_group_currency() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.currency <> old.currency and (
       exists (select 1 from public.expenses    e where e.group_id = new.id and e.deleted_at is null) or
       exists (select 1 from public.settlements s where s.group_id = new.id and s.deleted_at is null)) then
    raise exception 'group currency cannot change once it has expenses or settlements' using errcode = '23514';
  end if;
  return new;
end $$;
create trigger lock_currency before update of currency on public.groups for each row execute function private.lock_group_currency();

-- Σ payers = Σ shares = amount. The RPCs call this directly (so the error comes back
-- from the call); the deferred constraint triggers check it again at COMMIT.
create or replace function private.assert_expense_balanced(p_expense_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare v_amount bigint; v_paid bigint; v_owed bigint;
begin
  select amount_minor into v_amount from public.expenses where id = p_expense_id;
  if not found then return; end if;
  select coalesce(sum(paid_minor), 0) into v_paid from public.expense_payers where expense_id = p_expense_id;
  select coalesce(sum(owed_minor), 0) into v_owed from public.expense_shares where expense_id = p_expense_id;
  if v_paid <> v_amount or v_owed <> v_amount then
    raise exception 'expense does not balance (amount %, paid %, owed %)', v_amount, v_paid, v_owed
      using errcode = '23514';
  end if;
end $$;

create or replace function private.check_expense_totals() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_table_name = 'expenses' then
    perform private.assert_expense_balanced(coalesce(new.id, old.id));
  else
    perform private.assert_expense_balanced(coalesce(new.expense_id, old.expense_id));
  end if;
  return null;
end $$;
create constraint trigger expense_totals after insert or update on public.expenses
  deferrable initially deferred for each row execute function private.check_expense_totals();
create constraint trigger expense_totals after insert or update or delete on public.expense_payers
  deferrable initially deferred for each row execute function private.check_expense_totals();
create constraint trigger expense_totals after insert or update or delete on public.expense_shares
  deferrable initially deferred for each row execute function private.check_expense_totals();

-- Any child change bumps the parent so it syncs. gawa.saving_expense only skips a
-- redundant update inside the expense RPCs; it is NOT a security check (no client can
-- write these tables at all, §5.2).
create or replace function private.bump_parent_expense() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if coalesce(current_setting('gawa.saving_expense', true), '') <> 'on' then
    update public.expenses set updated_at = clock_timestamp()
     where id = coalesce(new.expense_id, old.expense_id);
  end if;
  return null;
end $$;
create trigger bump_parent after insert or update or delete on public.expense_payers      for each row execute function private.bump_parent_expense();
create trigger bump_parent after insert or update or delete on public.expense_shares      for each row execute function private.bump_parent_expense();
create trigger bump_parent after insert or update or delete on public.expense_items       for each row execute function private.bump_parent_expense();
create trigger bump_parent after insert or update or delete on public.expense_item_shares for each row execute function private.bump_parent_expense();

-- ---------------------------------------------------------------------------
-- Activity feed. Summaries hold only: title, amount_minor, currency, display names
-- (member, from, to, on_behalf_of) and role. Never notes, ids of personal data, or
-- anything the client sent beyond the allowlisted columns.

create or replace function private.log_activity(p_group uuid, p_kind text, p_entity uuid, p_summary jsonb)
returns void language sql security definer set search_path = '' as $$
  insert into public.activity (group_id, actor_id, kind, entity_id, summary)
  values (p_group, auth.uid(), p_kind, p_entity, jsonb_strip_nulls(coalesce(p_summary, '{}'::jsonb)));
$$;

create or replace function private.member_name(p_member_id uuid)
returns text language sql stable security definer set search_path = '' as $$
  select display_name from public.group_members where id = p_member_id
$$;

create or replace function private.log_group() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    perform private.log_activity(new.id, 'group.created', new.id, jsonb_build_object('title', new.name));
  elsif old.archived_at is null and new.archived_at is not null then
    perform private.log_activity(new.id, 'group.archived', new.id, jsonb_build_object('title', new.name));
  elsif old.archived_at is not null and new.archived_at is null then
    perform private.log_activity(new.id, 'group.unarchived', new.id, jsonb_build_object('title', new.name));
  elsif (old.name, old.color_hex, old.currency, old.simplify_debts, old.members_can_invite)
        is distinct from (new.name, new.color_hex, new.currency, new.simplify_debts, new.members_can_invite) then
    perform private.log_activity(new.id, 'group.updated', new.id,
      jsonb_build_object('title', new.name, 'currency', new.currency));
  end if;
  return null;
end $$;
create trigger log_activity after insert or update on public.groups for each row execute function private.log_group();

create or replace function private.log_member() returns trigger
language plpgsql security definer set search_path = '' as $$
declare v_kind text;
begin
  if tg_op = 'INSERT' then
    if new.role = 'owner' then
      return null;                                   -- covered by group.created
    end if;
    v_kind := case when new.user_id is null then 'member.added' else 'member.joined' end;
  elsif old.user_id is not null and new.user_id is null then
    v_kind := 'member.account_deleted';
  elsif old.user_id is null and new.user_id is not null then
    v_kind := 'member.joined';                       -- a placeholder was claimed
  elsif old.status <> new.status then
    v_kind := case new.status when 'left' then 'member.left'
                              when 'removed' then 'member.removed'
                              else 'member.joined' end;
  elsif old.role <> new.role then
    v_kind := 'member.role_changed';
  else
    return null;                                     -- e.g. a display-name change
  end if;
  perform private.log_activity(new.group_id, v_kind, new.id,
    jsonb_build_object('member', new.display_name,
                       'role', case when v_kind = 'member.role_changed' then new.role::text end));
  return null;
end $$;
create trigger log_activity after insert or update on public.group_members for each row execute function private.log_member();

create or replace function private.log_expense() returns trigger
language plpgsql security definer set search_path = '' as $$
declare v_kind text;
begin
  if tg_op = 'INSERT' then
    v_kind := 'expense.created';
  elsif old.deleted_at is null and new.deleted_at is not null then
    v_kind := 'expense.deleted';
  elsif old.deleted_at is not null and new.deleted_at is null
        and coalesce(current_setting('gawa.expense_event', true), '') <> 'reverted' then
    v_kind := 'expense.restored';
  elsif coalesce(current_setting('gawa.expense_event', true), '') = 'reverted' then
    v_kind := 'expense.reverted';
  elsif (old.title, old.amount_minor, old.currency, old.category_key, old.spent_at, old.split_method, old.last_mutation_id)
        is distinct from
        (new.title, new.amount_minor, new.currency, new.category_key, new.spent_at, new.split_method, new.last_mutation_id) then
    v_kind := 'expense.updated';
  else
    return null;                                     -- a pure version bump from a child change
  end if;
  perform private.log_activity(new.group_id, v_kind, new.id,
    jsonb_build_object('title', new.title, 'amount_minor', new.amount_minor, 'currency', new.currency));
  return null;
end $$;
create trigger log_activity after insert or update on public.expenses for each row execute function private.log_expense();

create or replace function private.log_settlement() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  v_kind      text;
  v_creditor  public.group_members%rowtype;
begin
  if tg_op = 'INSERT' then
    v_kind := case new.kind when 'forgiveness' then 'settlement.forgiven' else 'settlement.created' end;
  elsif old.deleted_at is null and new.deleted_at is not null then
    v_kind := 'settlement.deleted';
  elsif (old.kind, old.from_member_id, old.to_member_id, old.amount_minor, old.settled_at, old.method, old.deleted_at)
        is distinct from
        (new.kind, new.from_member_id, new.to_member_id, new.amount_minor, new.settled_at, new.method, new.deleted_at) then
    v_kind := 'settlement.updated';
  else
    return null;
  end if;
  select * into v_creditor from public.group_members where id = new.to_member_id;
  perform private.log_activity(new.group_id, v_kind, new.id,
    jsonb_build_object(
      'amount_minor', new.amount_minor, 'currency', new.currency,
      'from', private.member_name(new.from_member_id), 'to', v_creditor.display_name,
      -- D19: a forgiveness recorded for a placeholder creditor is "on behalf of" them
      'on_behalf_of', case when new.kind = 'forgiveness' and v_creditor.user_id is null
                           then v_creditor.display_name end));
  return null;
end $$;
create trigger log_activity after insert or update on public.settlements for each row execute function private.log_settlement();

revoke all on function
  private.enforce_group_currency(), private.lock_group_currency(), private.assert_expense_balanced(uuid),
  private.check_expense_totals(), private.bump_parent_expense(),
  private.log_activity(uuid, text, uuid, jsonb), private.member_name(uuid),
  private.log_group(), private.log_member(), private.log_expense(), private.log_settlement()
  from public, anon, authenticated, service_role;
