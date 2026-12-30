#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp09 FAULTS="A B C D" MARK=r1
healthy() {
    reach r1 3.3.3.3 || return 1
    for _r in r1 r2 r3 r4; do [ "$(full_neighbors $_r)" -eq 2 ] || return 1; done
}

A_why="eth2 on r3 is passive, so r3 and r4 are not neighbors. Clue: ping works, but the ring is open and the next failure cuts it."
A_break() { frr r3 'router ospf' 'passive-interface eth2'; }
A_fix() { frr r3 'router ospf' 'no passive-interface eth2'; }

B_why="r4 put the r1-r4 link in area 1, r1 has it in area 0. Clue: both send hellos and ignore each other."
B_break() { frr r4 'router ospf' 'no network 10.0.14.0/30 area 0' 'network 10.0.14.0/30 area 1'; }
B_fix() { frr r4 'router ospf' 'no network 10.0.14.0/30 area 1' 'network 10.0.14.0/30 area 0'; }

C_why="eth2 on r2 is down. Clue: ping still works, but r1 has one next hop for 3.3.3.3 instead of two."
C_break() { on r2 ip link set eth2 down; }
C_fix() { on r2 ip link set eth2 up; }

D_why="eth1 on r4 has MTU 1400, r3 has 1500. Clue: the neighbors see each other but hang in ExStart or Exchange and never reach Full."
D_break() { on r4 ip link set eth1 down; on r4 ip link set eth1 mtu 1400; on r4 ip link set eth1 up; }
D_fix() { on r4 ip link set eth1 down; on r4 ip link set eth1 mtu 1500; on r4 ip link set eth1 up; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
