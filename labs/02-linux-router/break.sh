#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp02 FAULTS="A B C D E" MARK=pc1
healthy() { ping_ok pc1 10.0.2.2 && ping_ok pc2 10.0.1.2; }

A_why="pc1 has no route to 10.0.2.0/24. Clue: ping fails at once with 'Network unreachable' and no packet leaves pc1."
A_break() { on pc1 ip route del 10.0.2.0/24; }
A_fix() { on pc1 ip route add 10.0.2.0/24 via 10.0.1.1; }

B_why="pc2 has no route back to 10.0.1.0/24. Clue: requests from pc1 reach pc2, but no reply comes out."
B_break() { on pc2 ip route del 10.0.1.0/24; }
B_fix() { on pc2 ip route add 10.0.1.0/24 via 10.0.2.1; }

C_why="Forwarding is off on r1. Clue: packets enter r1 on eth1 and never leave on eth2, while r1 itself answers ping."
C_break() { sysctl_on r1 net.ipv4.ip_forward=0; }
C_fix() { sysctl_on r1 net.ipv4.ip_forward=1; }

D_why="pc1 uses 10.0.1.9 as its gateway, and nobody has that address. Clue: pc1 sends ARP for 10.0.1.9 and gets no answer."
D_break() { on pc1 ip route replace 10.0.2.0/24 via 10.0.1.9; }
D_fix() { on pc1 ip route replace 10.0.2.0/24 via 10.0.1.1; }

E_why="r1 has a permanent neighbor entry with a wrong MAC for pc2. Clue: the packet does leave r1 on eth2, but its destination MAC is not pc2's."
E_break() { on r1 ip neigh replace 10.0.2.2 lladdr 02:00:00:00:00:99 dev eth2 nud permanent; }
E_fix() { on r1 ip neigh del 10.0.2.2 dev eth2; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
