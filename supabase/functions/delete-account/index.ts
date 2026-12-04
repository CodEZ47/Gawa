// Edge Function `delete-account`: deletes the signed-in user's Gawa account
// (docs/supabase-design.md §11.3).
//
//   POST /functions/v1/delete-account     Authorization: Bearer <the user's access token>
//
// 1. Verifies the caller's JWT and gets their user id from Supabase Auth (never
//    from the request body: a user can only delete themselves).
// 2. Calls public.delete_my_account() AS THE USER (their JWT, so auth.uid() is
//    them and RLS/grants apply): hands over ownership, archives groups nobody
//    else can use, turns their memberships into "Deleted user".
// 3. Deletes the auth user with the Auth admin API. Profiles cascade; created_by
//    and similar columns become null.
//
// JWT verification is on twice: the platform gateway checks the token's signature
// before this code runs (verify_jwt = true in supabase/config.jsonc; never deploy with
// --no-verify-jwt), and getUser() below asks Supabase Auth whether the user exists.
// The request body and query string are never read.
//
// The service role key is read only here, from the Edge Function environment
// (SUPABASE_SERVICE_ROLE_KEY, a built-in Edge Function secret). It is never in
// the app, the repo or CI, and it is used for nothing but the admin delete.
//
// Failure and retry (the app simply calls again until it gets 200):
//   * step 2 fails: its transaction rolls back, nothing has changed;
//   * step 3 fails after step 2 succeeded: the user still exists with their groups
//     already cleaned up; a retry re-runs step 2 (idempotent: it finds nothing, or
//     cleans up a group they rejoined meanwhile) and then step 3;
//   * step 3 succeeds but the response is lost: on retry Auth reports the token's
//     user no longer exists, and since the gateway has verified the token, that means
//     this very account is gone, so the answer is 200 "deleted" again.
// No path deletes the auth user before the group cleanup has committed.
import { createClient } from "jsr:@supabase/supabase-js@2";

const json = (status: number, body: Record<string, unknown>) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });

Deno.serve(async (req) => {
  if (req.method !== "POST") {
    return json(405, { error: "method_not_allowed" });
  }

  const authHeader = req.headers.get("Authorization") ?? "";
  const token = authHeader.startsWith("Bearer ") ? authHeader.slice(7) : "";
  if (!token) {
    return json(401, { error: "not_signed_in" });
  }

  const url = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !anonKey || !serviceKey) {
    return json(500, { error: "misconfigured" });
  }

  // A client that acts as the caller: their JWT on every request.
  const asUser = createClient(url, anonKey, {
    global: { headers: { Authorization: `Bearer ${token}` } },
    auth: { persistSession: false, autoRefreshToken: false },
  });

  // The ONLY source of the user id: Supabase Auth's answer for this verified token.
  const { data: userData, error: userError } = await asUser.auth.getUser(token);
  if (userError?.code === "user_not_found") {
    return json(200, { status: "deleted", archived_groups: 0 });   // a retry after success
  }
  const userId = userData?.user?.id;
  if (userError || !userId) {
    return json(401, { error: "not_signed_in" });
  }

  // Step 1: group cleanup, as the user.
  const { data: cleanup, error: rpcError } = await asUser.rpc("delete_my_account");
  if (rpcError) {
    console.error("delete_my_account failed", rpcError.code);
    return json(500, { error: "cleanup_failed" });
  }

  // Step 2: delete the auth user (admin API; service role key from the Edge secret).
  const admin = createClient(url, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { error: deleteError } = await admin.auth.admin.deleteUser(userId);
  if (deleteError) {
    console.error("auth admin deleteUser failed", deleteError.status);
    return json(500, { error: "delete_failed" });
  }

  return json(200, {
    status: "deleted",
    archived_groups: (cleanup as { archived_groups?: number } | null)?.archived_groups ?? 0,
  });
});
