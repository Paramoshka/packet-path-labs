#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp08 FAULTS="A B C D" MARK=r1
healthy() {
    [ "$(next_hops r1 4.4.4.4/32)" -eq 2 ] && ping_ok r1 -I eth1 4.4.4.4 && ping_ok r1 -I eth2 4.4.4.4
}

A_why="eth2 on r1 has OSPF cost 100. Clue: both paths exist, but they are no longer equal, so only the cheaper one is installed."
A_break() { frr r1 'interface eth2' 'ip ospf cost 100'; }
A_fix() { frr r1 'interface eth2' 'no ip ospf cost'; }

B_why="eth2 on r3 is passive, so r3 and r4 are not neighbors. Clue: r1 still sees r3, but r3 has no short way to r4."
B_break() { frr r3 'router ospf' 'passive-interface eth2'; }
B_fix() { frr r3 'router ospf' 'no passive-interface eth2'; }

C_why="r1 is limited to one path. Clue: costs are equal and all neighbors are Full, only the number of installed next hops is wrong."
C_break() { frr r1 'router ospf' 'maximum-paths 1'; }
C_fix() { frr r1 'router ospf' 'no maximum-paths'; }

D_why="Forwarding is off on r3. Clue: r1 shows two good next hops, but flows that take r3 disappear. Some connections work and some do not."
D_break() { sysctl_on r3 net.ipv4.ip_forward=0; }
D_fix() { sysctl_on r3 net.ipv4.ip_forward=1; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
