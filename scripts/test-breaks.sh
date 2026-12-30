#!/bin/sh
# Deploy labs, try every fault and its fix, destroy the labs again.
# usage: sh scripts/test-breaks.sh [LAB...]     (default: all labs)
# JOBS=N labs run at the same time (default 3). Labs that measure speed run alone.
set -u
self=$(cd "$(dirname "$0")" && pwd)/test-breaks.sh
cd "$(dirname "$0")/../labs" || exit 1

if [ "${1:-}" = --one ]; then
    lab=$2 topo=$2/lab.clab.yml
    name=$(sed -n 's/^name: *//p' "$topo")
    if [ -n "$(docker ps -aq --filter "name=^clab-$name-")" ]; then
        echo "SKIP $lab: already deployed, not touching it"; exit 1
    fi
    if sudo -n containerlab deploy -t "$topo" >/dev/null 2>&1; then
        sh "$lab/break.sh" selftest 2>&1; result=$?
    else
        echo "FAIL $lab: deploy failed"; result=1
    fi
    sudo -n containerlab destroy -t "$topo" >/dev/null 2>&1
    exit "$result"
fi

[ $# -gt 0 ] || set -- */
together= alone=
for lab do
    lab=${lab%/}
    [ -f "$lab/lab.clab.yml" ] || { echo "No such lab: $lab" >&2; exit 2; }
    case $lab in 31-*|37-*) alone="$alone $lab" ;; *) together="$together $lab" ;; esac
done

sudo -v || exit 1
while sleep 60; do sudo -n true 2>/dev/null || exit; done &
keepalive=$!
trap 'kill "$keepalive" 2>/dev/null' EXIT

failed=0
# shellcheck disable=SC2086
[ -z "$together" ] || printf '%s\n' $together | xargs -P "${JOBS:-3}" -n 1 sh "$self" --one || failed=1
for lab in $alone; do sh "$self" --one "$lab" || failed=1; done
[ "$failed" -eq 0 ] || { echo 'Some labs did not pass, see FAIL and SKIP above.'; exit 1; }
echo 'All faults show a symptom and all fixes work.'
