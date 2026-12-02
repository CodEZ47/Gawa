#!/usr/bin/env bash
# Mirrors every line of `flutter run` or `flutter build` to budget/logs/.
# Usage (from budget/):
#   ./scripts/flutter-with-logs.sh run
#   ./scripts/flutter-with-logs.sh run --release
#   ./scripts/flutter-with-logs.sh build apk
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
mkdir -p logs

if [[ "${1:-}" != "run" && "${1:-}" != "build" ]]; then
  echo "Usage: $0 run|build [flutter arguments...]" >&2
  exit 2
fi

CMD="$1"
shift
STAMP="$(date +%Y%m%d-%H%M%S)"
LATEST="$ROOT/logs/flutter-${CMD}-latest.log"
ARCHIVE="$ROOT/logs/flutter-${CMD}-${STAMP}.log"

{
  echo "=== flutter ${CMD} $(date -u +"%Y-%m-%dT%H:%M:%SZ") (cwd: ${ROOT}) ==="
  flutter "$CMD" "$@" 2>&1
} | tee "$LATEST" | tee "$ARCHIVE"
