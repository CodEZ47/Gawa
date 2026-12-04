begin;
create extension if not exists pgtap with schema extensions;
select plan(6);

-- 1. Only the reviewed shared-data tables exist
select tables_are('public', array[
  'currencies','profiles','groups','group_members','group_invites','expenses',
  'expense_payers','expense_shares','expense_items','expense_item_shares',
  'expense_revisions','settlements','activity'
], 'public schema holds only shared-data tables');
select tables_are('private', array['invite_attempts'], 'private schema holds only invite rate-limit data');

-- 2. Every column is on the reviewed allowlist (base tables only; views excluded)
select set_eq(
  $$ select c.table_name::text || '.' || c.column_name::text
     from information_schema.columns c
     join information_schema.tables t on t.table_schema = c.table_schema and t.table_name = c.table_name
     where c.table_schema = 'public' and t.table_type = 'BASE TABLE' $$,
  array[
    'currencies.code','currencies.minor_unit',
    'profiles.id','profiles.display_name','profiles.avatar_url','profiles.default_currency',
    'profiles.created_at','profiles.updated_at','profiles.version',
    'groups.id','groups.name','groups.color_hex','groups.currency','groups.simplify_debts',
    'groups.members_can_invite','groups.created_by','groups.created_at','groups.updated_at',
    'groups.version','groups.archived_at','groups.archived_by',
    'group_members.id','group_members.group_id','group_members.user_id','group_members.display_name',
    'group_members.role','group_members.status','group_members.joined_at','group_members.left_at',
    'group_members.added_by','group_members.created_at','group_members.updated_at','group_members.version',
    'group_invites.id','group_invites.group_id','group_invites.created_by','group_invites.code_hash',
    'group_invites.placeholder_member_id','group_invites.max_uses','group_invites.use_count',
    'group_invites.expires_at','group_invites.revoked_at','group_invites.created_at',
    'expenses.id','expenses.group_id','expenses.title','expenses.amount_minor','expenses.currency',
    'expenses.category_key','expenses.spent_at','expenses.split_method','expenses.created_by',
    'expenses.updated_by','expenses.last_mutation_id','expenses.created_at','expenses.updated_at',
    'expenses.version','expenses.deleted_at','expenses.deleted_by',
    'expense_payers.expense_id','expense_payers.group_id','expense_payers.member_id','expense_payers.paid_minor',
    'expense_shares.expense_id','expense_shares.group_id','expense_shares.member_id',
    'expense_shares.owed_minor','expense_shares.share_input',
    'expense_items.id','expense_items.expense_id','expense_items.group_id','expense_items.position',
    'expense_items.kind','expense_items.split',
    'expense_items.name','expense_items.amount_minor','expense_items.category_key',
    'expense_item_shares.item_id','expense_item_shares.expense_id','expense_item_shares.group_id',
    'expense_item_shares.member_id','expense_item_shares.weight','expense_item_shares.exact_minor',
    'expense_item_shares.owed_minor',
    'expense_revisions.id','expense_revisions.expense_id','expense_revisions.group_id',
    'expense_revisions.version','expense_revisions.snapshot','expense_revisions.replaced_by',
    'expense_revisions.replaced_at',
    'settlements.id','settlements.group_id','settlements.kind','settlements.from_member_id',
    'settlements.to_member_id','settlements.amount_minor','settlements.currency','settlements.settled_at',
    'settlements.method','settlements.created_by','settlements.last_mutation_id','settlements.created_at',
    'settlements.updated_at','settlements.version','settlements.deleted_at','settlements.deleted_by',
    'activity.id','activity.group_id','activity.actor_id','activity.kind','activity.entity_id',
    'activity.summary','activity.created_at'
  ],
  'every server column is on the reviewed allowlist');

-- 3. No name that suggests notes, SMS, wallets, budgets or personal transactions
select is_empty($$
  select table_schema, table_name, column_name from information_schema.columns
  where table_schema in ('public','private')
    and column_name ~* '(^|_)(note|notes|memo|description|sms|body|raw|message|wallet|budget|transactions?)($|_)' $$,
  'no column can hold notes, SMS text, wallets, budgets or personal transactions');

-- 4. Free-form JSON only where the server itself builds it from allowlisted columns
select set_eq(
  $$ select c.table_name::text || '.' || c.column_name::text
     from information_schema.columns c
     join information_schema.tables t on t.table_schema = c.table_schema and t.table_name = c.table_name
     where c.table_schema = 'public' and t.table_type = 'BASE TABLE' and c.data_type in ('json','jsonb') $$,
  array['activity.summary','expense_revisions.snapshot'],
  'only server-built JSON columns exist');

-- 5. The write RPC refuses a note field
select throws_ok(
  $$ select public.save_expense('{"id":"00000000-0000-0000-0000-000000000001","note":"x"}'::jsonb, null, gen_random_uuid()) $$,
  '22023', null, 'save_expense rejects a note field');

select * from finish();
rollback;
