#!/bin/bash
# Reproducible verification for Calibra (4D 21.3 LTS, tool4d).
#   1. compile the whole project headlessly
#   2. run the acceptance suite on a fresh scratch data file
#   3. restart on the same data file and check persistence and seed idempotence
# Everything runs in a scratch copy. Only docs/evidence/ in this repository is written.
#
# Usage: scripts/verify.sh [path-to-tool4d]
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
TOOL4D="${1:-/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d}"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/calibra-verify.XXXXXX")"
PKG="$WORK/Calibra"

rm -rf "$PKG"; mkdir -p "$PKG/Data"
cp -R "$REPO/Project" "$PKG/"

# 1. Compile (scratch-only startup method; never added to the repository)
cat > "$PKG/Project/Sources/Methods/compileTest.4dm" <<'M'
MESSAGES OFF
var $r : Object:=Compile project({targets: ["arm64_macOS_lib"; "x86_64_generic"]})
File("/PACKAGE/compile.json"; fk posix path).setText(JSON Stringify($r; *))
QUIT 4D
M
(cd "$PKG" && "$TOOL4D" --project "$PKG/Project/Calibra.4DProject" --startup-method=compileTest --dataless --skip-onstartup > "$WORK/compile.log" 2>&1) || true
python3 - "$PKG/compile.json" <<'P'
import json, sys
d = json.load(open(sys.argv[1]))
print("compile success:", d.get("success"), "errors:", len(d.get("errors", [])))
if not d.get("success") or d.get("errors"):
    sys.exit(1)
P

# 2. Acceptance on a fresh data file
(cd "$PKG" && "$TOOL4D" --project "$PKG/Project/Calibra.4DProject" --startup-method=testAcceptance --data "$PKG/Data/calibra.4DD" --create-data --skip-onstartup > "$WORK/acceptance.log" 2>&1)
python3 -c "import json,sys; d=json.load(open('$PKG/docs/evidence/acceptance-results.json')); print('acceptance:', d['passed'], 'of', d['total'], 'passed;', d['failed'], 'failed')"

# 3. Restart on the same data file
(cd "$PKG" && "$TOOL4D" --project "$PKG/Project/Calibra.4DProject" --startup-method=persistenceCheck --data "$PKG/Data/calibra.4DD" --skip-onstartup > "$WORK/persistence.log" 2>&1)
python3 -c "import json; d=json.load(open('$PKG/docs/evidence/persistence-results.json')); print('persistence: countsUnchanged =', d['countsUnchanged'], '; job 0412 =', d['job0412Status'])"

# Copy evidence back into the repository (test results only, no data file)
mkdir -p "$REPO/docs/evidence"
cp "$PKG/docs/evidence/acceptance-results.json" "$PKG/docs/evidence/persistence-results.json" "$REPO/docs/evidence/"
mkdir -p "$REPO/docs/certificates"
cp "$PKG"/docs/certificates/*.pdf "$REPO/docs/certificates/"
echo "evidence written to $REPO/docs/evidence and certificate PDFs to $REPO/docs/certificates"
echo "scratch folder: $WORK"
