#!/usr/bin/env bash
set -euo pipefail

node_dir="${CLEARANCE_NODE_DIR:?CLEARANCE_NODE_DIR must point at the unpacked clearance-node directory}"
run_for="${CLEARANCE_RUN_FOR:-340m}"
drain_for="${CLEARANCE_DRAIN_FOR:-5m}"

if [ -z "${CLEARANCE_CAPACITY:-}" ]; then unset CLEARANCE_CAPACITY; fi
if [ -z "${CLEARANCE_NODE_TOKEN:-}" ]; then
  echo "error: CLEARANCE_NODE_TOKEN is empty; add it as a repository secret" >&2
  exit 2
fi

timeout --foreground --kill-after="$drain_for" "$run_for" "$node_dir/run.sh" >/dev/null 2>&1 </dev/null &
node_pid=$!
trap 'kill -TERM "$node_pid" 2>/dev/null || true' INT TERM

code=0
while :; do
  set +e
  wait "$node_pid"
  code=$?
  set -e
  kill -0 "$node_pid" 2>/dev/null || break
done

case "$code" in
  124 | 137)
    pkill -KILL -f "$node_dir/index.js" 2>/dev/null || true
    echo "run window of $run_for reached, node stopped (exit $code); handing off to next run"
    echo "handoff=true" >> "${GITHUB_OUTPUT:-/dev/null}"
    ;;
  *)
    echo "node exited with code $code"
    exit "$code"
    ;;
esac
