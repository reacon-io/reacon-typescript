set -eu
# A stalled install is killed after 5 min and retried once from a clean node_modules.
npm_install() { timeout -s KILL 300 npm install --ignore-scripts --no-audit --no-fund --cache /cache/npm; }
npm_install || { status=$?; [ "$status" -eq 124 ] || [ "$status" -eq 137 ] || exit "$status"; echo 'npm install exceeded 300 s; retrying once' >&2; rm -rf node_modules; npm_install; }
if [ -z "${REACON_REUSE_ARTIFACTS:-}" ]; then npm run build; fi
node /suite/node-package.mjs
mkdir /cache/retained-npm
cp /results/artifacts/*.tgz /cache/retained-npm/
REACON_REUSE_ARTIFACTS=/cache/retained-npm REACON_TEST_URL="$REACON_RECORDINGS_URL/typescript-esm" REACON_RESULTS_FILE=/results/typescript-esm.json node /suite/node-package.mjs --esm
