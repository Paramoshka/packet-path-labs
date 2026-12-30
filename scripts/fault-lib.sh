# shellcheck shell=sh
# Shared engine for labs/*/break.sh. Source it at the end of a lab's script.
#
# The lab script defines:
#   LAB, FAULTS   e.g. LAB=pp02 FAULTS="A B C"
#   MARK          a node that remembers which faults were used
#   healthy()     succeeds only when everything the README promises works
#   prepare()     optional: bring the lab to the state faults start from
#   X_why, X_break(), X_fix()   for every fault letter X
# X_break and X_fix must act through on/bg/sysctl_on/frr so `reveal` can print them.

DOCKER=${DOCKER:-docker}
SHOW=

quoted() {
    for _a do
        case $_a in
            *[!A-Za-z0-9_./:=,@%+-]*|'') printf " '%s'" "$(printf '%s' "$_a" | sed "s/'/'\\\\''/g")" ;;
            *) printf ' %s' "$_a" ;;
        esac
    done
    echo
}

# on NODE command...: run inside a node (or just print it in SHOW mode)
on() {
    _n=clab-$LAB-$1; shift
    if [ -n "$SHOW" ]; then printf '  docker exec %s' "$_n"; quoted "$@"; return 0; fi
    $DOCKER exec "$_n" "$@"
}
# bg NODE 'script': the same, detached, for daemons
bg() {
    _n=clab-$LAB-$1
    if [ -n "$SHOW" ]; then printf '  docker exec -d %s sh -c' "$_n"; quoted "$2"; return 0; fi
    $DOCKER exec -d "$_n" sh -c "$2"
}
# frr NODE 'config line'...: vtysh configuration mode
frr() {
    _f=$1; shift
    for _l do shift; set -- "$@" -c "$_l"; done
    on "$_f" vtysh -c 'configure terminal' "$@"
}
sysctl_on() { on "$1" sysctl -w "$2"; }
# value NODE command...: read a runtime value (a MAC, a key), also in SHOW mode
value() { _n=clab-$LAB-$1; shift; $DOCKER exec "$_n" "$@" 2>/dev/null || echo UNKNOWN; }

# --- checks used by healthy() ---
ping_ok() { _s=$1; shift; on "$_s" ping -c 2 -W 1 "$@"; }
# reach NODE DST [ping options]: ping, but not through Docker's management network.
# 1.1.1.1 and friends exist on the real Internet, so a bare ping can lie.
reach() {
    _s=$1 _d=$2; shift 2
    on "$_s" ip route get "$_d" | grep -q 'dev eth0' && return 1
    on "$_s" ping -c 2 -W 1 "$@" "$_d"
}
has_route() { [ -n "$(on "$1" ip route show "$2")" ]; }
next_hops() { on "$1" ip route show "$2" | grep -o 'via [0-9.]*' | sort -u | wc -l; }
full_neighbors() { on "$1" vtysh -c 'show ip ospf neighbor' | grep -c Full; }

# --- engine ---
die() { echo "$*" >&2; exit 1; }
type prepare >/dev/null 2>&1 || prepare() { :; }

# wait_for ok|bad SECONDS: the state must hold for two checks in a row
wait_for() {
    _end=$(($(date +%s) + $2)) _hits=0
    while :; do
        if healthy >/dev/null 2>&1; then _state=ok; else _state=bad; fi
        if [ "$_state" = "$1" ]; then _hits=$((_hits + 1)); else _hits=0; fi
        [ "$_hits" -ge 2 ] && return 0
        [ "$(date +%s)" -ge "$_end" ] && return 1
        sleep 2
    done
}
used() { $DOCKER exec "clab-$LAB-$MARK" cat /tmp/.break-history 2>/dev/null; }
running() { $DOCKER inspect "clab-$LAB-$MARK" >/dev/null 2>&1 || die "Lab $LAB is not running. Deploy it first."; }
known() { case " $FAULTS " in *" $1 "*) ;; *) die "Unknown fault: $1. Choose from: $FAULTS" ;; esac; }

pick() {
    _left=
    for _f in $FAULTS; do used | grep -qx "$_f" || _left="$_left $_f"; done
    [ -n "$_left" ] || _left=$FAULTS
    # shellcheck disable=SC2086
    shuf -n 1 -e $_left
}
install_fault() {
    if [ -n "$(used)" ] && ! healthy >/dev/null 2>&1; then
        die 'The previous fault is still there. Fix it, or destroy and deploy the lab.'
    fi
    prepare >/dev/null 2>&1
    echo 'Checking that the lab works before breaking it...'
    wait_for ok 120 || die 'The lab does not work yet, so nothing was broken. Destroy and deploy it.'
    "$1_break" >/dev/null 2>&1
    $DOCKER exec "clab-$LAB-$MARK" sh -c "echo $1 >> /tmp/.break-history"
    echo 'Something was changed. Waiting until it shows...'
    wait_for bad 120 || die 'The change had no visible effect. Destroy and deploy the lab, then try again.'
    echo 'Done: the lab is broken. Start from the symptom.'
}
reveal() {
    eval "printf '%s\n' \"Fault $1: \$$1_why\""
    SHOW=1
    echo 'What was run:'; "$1_break"
    echo 'One way to fix it:'; "$1_fix"
    SHOW=
}
selftest() {
    _bad=0
    prepare >/dev/null 2>&1
    wait_for ok 180 || die "FAIL $LAB: the lab does not work even before a fault"
    echo "ok   $LAB baseline"
    for _t in $FAULTS; do
        "$_t"_break >/dev/null 2>&1
        if ! wait_for bad 120; then echo "FAIL $LAB $_t: no symptom"; _bad=1; fi
        "$_t"_fix >/dev/null 2>&1
        wait_for ok 240 || die "FAIL $LAB $_t: the fix does not bring the lab back"
        echo "done $LAB $_t"
    done
    [ "$_bad" -eq 0 ] || die "FAIL $LAB"
    echo "PASS $LAB"
}

case ${1:-random} in
    random) running; install_fault "$(pick)" ;;
    check)
        running
        if wait_for ok 20; then echo 'Everything the README promises works.'
        else echo 'Not working yet.'; exit 1; fi ;;
    reveal)
        if [ -n "${2:-}" ]; then known "$2"; reveal "$2"
        else
            running; _last=$(used | tail -n 1)
            [ -n "$_last" ] || die 'Nothing was broken in this deployment.'
            reveal "$_last"
        fi ;;
    selftest) running; selftest ;;
    -h|--help|help)
        echo 'usage: sh break.sh            break something at random and say nothing about it'
        echo '       sh break.sh check      does the lab work again?'
        echo '       sh break.sh reveal     spoiler: what was broken and how to fix it'
        echo "       sh break.sh X          a chosen fault ($FAULTS)"
        echo '       sh break.sh selftest   try every fault and its fix (spoilers)' ;;
    *) known "$1"; running; install_fault "$1" ;;
esac
