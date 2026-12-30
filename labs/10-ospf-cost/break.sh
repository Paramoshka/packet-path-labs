#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp10 FAULTS="A B C D" MARK=r1
healthy() {
    [ "$(next_hops r1 4.4.4.4/32)" -eq 1 ] &&
    on r1 ip route show 4.4.4.4/32 | grep -q 'via 10.0.12.2' && reach r1 4.4.4.4
}

A_why="eth1 on r1 has cost 100 instead of 10. Clue: 100 is more than 50, so the lower path wins."
A_break() { frr r1 'interface eth1' 'ip ospf cost 100'; }
A_fix() { frr r1 'interface eth1' 'ip ospf cost 10'; }

B_why="eth2 on r2 has a huge cost. Clue: the costs on r1 look right. OSPF adds up the whole path, so look at the next routers too."
B_break() { frr r2 'interface eth2' 'ip ospf cost 65000'; }
B_fix() { frr r2 'interface eth2' 'no ip ospf cost'; }

C_why="eth2 on r1 has cost 10, the same as eth1. Clue: r1 now has two next hops and splits the traffic."
C_break() { frr r1 'interface eth2' 'ip ospf cost 10'; }
C_fix() { frr r1 'interface eth2' 'ip ospf cost 50'; }

D_why="r2 no longer runs OSPF on its link to r4. Clue: r2 and r4 are not neighbors, so the cheap path does not exist."
D_break() { frr r2 'router ospf' 'no network 10.0.24.0/30 area 0'; }
D_fix() { frr r2 'router ospf' 'network 10.0.24.0/30 area 0'; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
