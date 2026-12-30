#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp25 FAULTS="A B C D" MARK=r1
healthy() { reach r1 2001:db8:3::3 -6; }

A_why="r3 put eth1 in area 1, r2 has the link in area 0. Clue: hellos arrive on both sides, but there is no neighbor."
A_break() { frr r3 'interface eth1' 'no ipv6 ospf6 area 0.0.0.0' 'ipv6 ospf6 area 0.0.0.1'; }
A_fix() { frr r3 'interface eth1' 'no ipv6 ospf6 area 0.0.0.1' 'ipv6 ospf6 area 0.0.0.0'; }

B_why="IPv6 forwarding is off on r2. Clue: neighbors and routes are fine, packets stop inside r2."
B_break() { sysctl_on r2 net.ipv6.conf.all.forwarding=0; }
B_fix() { sysctl_on r2 net.ipv6.conf.all.forwarding=1; }

C_why="The loopback of r3 is not in OSPFv3. Clue: all neighbors are Full, only 2001:db8:3::3 is missing."
C_break() { frr r3 'interface lo' 'no ipv6 ospf6 area 0.0.0.0'; }
C_fix() { frr r3 'interface lo' 'ipv6 ospf6 area 0.0.0.0'; }

D_why="r1 sends hellos every 5 seconds, r2 expects 10. Clue: compare the timers in 'show ipv6 ospf6 interface eth1' on both sides."
D_break() { frr r1 'interface eth1' 'ipv6 ospf6 hello-interval 5'; }
D_fix() { frr r1 'interface eth1' 'ipv6 ospf6 hello-interval 10'; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
