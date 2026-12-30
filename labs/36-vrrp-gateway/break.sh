#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp36 FAULTS="A B C D" MARK=client
owns() { on "$1" ip -4 addr show | grep -q "inet $2/"; }
healthy() {
    owns gw1 10.36.0.1 && owns gw1 10.36.1.254 || return 1
    owns gw2 10.36.0.1 && return 1
    owns gw2 10.36.1.254 && return 1
    on gw2 pgrep keepalived || return 1
    on client ip route get 10.36.1.10 | grep -q 'via 10.36.0.1 ' || return 1
    on server ip route get 10.36.0.10 | grep -q 'via 10.36.1.254 ' || return 1
    ping_ok client 10.36.1.10
}

A_why="keepalived is not running on gw2. Clue: traffic is fine, but there is no backup. You would notice only when gw1 fails."
A_break() { on gw2 pkill -TERM keepalived; }
A_fix() { on gw2 keepalived --use-file=/etc/lab/keepalived.conf --log-console; }

B_why="eth2 on gw1 is down, so gw2 took over. Clue: traffic works, because failover did its job. The broken part is gw1."
B_break() { on gw1 ip link set eth2 down; }
B_fix() { on gw1 ip link set eth2 up; }

C_why="VRRP messages from gw1 do not reach gw2, so gw2 thinks gw1 is dead. Clue: both gateways have the virtual addresses at the same time (split brain)."
C_break() { on gw1 ip route add blackhole 10.36.0.3/32; on gw1 ip route add blackhole 10.36.1.3/32; }
C_fix() { on gw1 ip route del blackhole 10.36.0.3/32; on gw1 ip route del blackhole 10.36.1.3/32; }

D_why="The server sends replies to 10.36.1.3, the real address of gw2, instead of the virtual one. Clue: it works today and fails when gw2 does. The two directions also use different gateways."
D_break() { on server ip route replace 10.36.0.0/24 via 10.36.1.3; }
D_fix() { on server ip route replace 10.36.0.0/24 via 10.36.1.254; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
