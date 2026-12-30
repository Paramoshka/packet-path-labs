#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp03 FAULTS="A B C D E" MARK=r1
healthy() { reach r1 3.3.3.3; }

A_why="r3 put the r2-r3 link in area 1, r2 has it in area 0. Clue: hellos arrive on both sides, but the routers never become neighbors."
A_break() { frr r3 'router ospf' 'no network 10.0.23.0/30 area 0' 'network 10.0.23.0/30 area 1'; }
A_fix() { frr r3 'router ospf' 'no network 10.0.23.0/30 area 1' 'network 10.0.23.0/30 area 0'; }

B_why="r1 sends hellos every 5 seconds, r2 expects 10. Clue: compare the hello interval in 'show ip ospf interface eth1' on both routers."
B_break() { frr r1 'interface eth1' 'ip ospf hello-interval 5'; }
B_fix() { frr r1 'interface eth1' 'ip ospf hello-interval 10'; }

C_why="r3 no longer announces 3.3.3.3/32. Clue: all neighbors are Full, only this one route is missing."
C_break() { frr r3 'router ospf' 'no network 3.3.3.3/32 area 0'; }
C_fix() { frr r3 'router ospf' 'network 3.3.3.3/32 area 0'; }

D_why="Forwarding is off on r2. Clue: OSPF is perfect and r1 has the route, but packets stop inside r2. A correct route table does not prove that packets move."
D_break() { sysctl_on r2 net.ipv4.ip_forward=0; }
D_fix() { sysctl_on r2 net.ipv4.ip_forward=1; }

E_why="eth2 on r2 is passive: it is announced, but sends no hellos. Clue: r3 sends hellos on that link and hears none."
E_break() { frr r2 'router ospf' 'passive-interface eth2'; }
E_fix() { frr r2 'router ospf' 'no passive-interface eth2'; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
