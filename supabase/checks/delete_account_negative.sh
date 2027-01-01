#!/usr/bin/env bash
# supabase/checks/delete_account_negative.sh: the delete-account Edge Function
# must refuse every caller that isn't a signed-in user deleting themselves
# (docs/supabase-design.md §11.3). Each request here must be refused, so the
# script changes nothing; it prints only HTTP status codes, never a key.
#
#   bash supabase/checks/delete_account_negative.sh            # reads budget/.env
#
# Expected: every line "ok". 401 comes from the platform gateway (verify_jwt)
# or from the function itself; either is a refusal.
set -u
cd "$(dirname "$0")/../.."
env_file=budget/.env
[ -f "$env_file" ] || { echo "missing $env_file"; exit 2; }
# Read the two values without echoing them.
url=$(grep -E '^SUPABASE_URL=' "$env_file" | head -1 | cut -d= -f2- | tr -d '\r"')
anon=$(grep -E '^SUPABASE_ANON_KEY=' "$env_file" | head -1 | cut -d= -f2- | tr -d '\r"')
[ -n "$url" ] && [ -n "$anon" ] || { echo "SUPABASE_URL or SUPABASE_ANON_KEY is empty"; exit 2; }
fn="$url/functions/v1/delete-account"
other_id=$(node -e 'console.log(require("crypto").randomUUID())' 2>/dev/null || echo 00000000-0000-4000-8000-000000000001)

fail=0
check() { # name, expected codes (regex), curl args...
  local name=$1 want=$2; shift 2
  local code
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$@")
  if [[ $code =~ ^($want)$ ]]; then echo "ok    $code  $name"; else echo "FAIL  $code  $name (want $want)"; fail=1; fi
}

# A well-formed token that was never signed by the project: header and claims are
# real JSON, the signature is the word "signature". Built here so no token-shaped
# literal sits in the repo.
b64url() { printf '%s' "$1" | base64 | tr -d '=\n' | tr '/+' '_-'; }
forged="$(b64url '{"alg":"HS256","typ":"JWT"}').$(b64url '{"sub":"00000000-0000-4000-8000-000000000001","role":"authenticated"}').$(b64url signature)"

check "no Authorization header"            '401'     -X POST "$fn" -H "apikey: $anon"
check "the anon key as the bearer token"   '401'     -X POST "$fn" -H "apikey: $anon" -H "Authorization: Bearer $anon"
check "a forged JWT"                       '401'     -X POST "$fn" -H "apikey: $anon" \
  -H "Authorization: Bearer $forged"
check "another user's id in the body"      '401'     -X POST "$fn" -H "apikey: $anon" -H "Authorization: Bearer $anon" \
  -H 'Content-Type: application/json' --data-raw "{\"user_id\":\"$other_id\",\"id\":\"$other_id\"}"
check "another user's id in the query"     '401'     -X POST "$fn?user_id=$other_id" -H "apikey: $anon"
check "GET instead of POST"                '401|405' "$fn" -H "apikey: $anon"

exit $fail
