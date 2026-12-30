#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp01 FAULTS="A B C D" MARK=pc1
healthy() { ping_ok pc1 10.0.0.2 && ping_ok pc2 10.0.0.1; }

A_why="pc2 got the address 10.0.0.3 instead of 10.0.0.2. Clue: pc1 sends ARP requests for 10.0.0.2, pc2 receives them and stays silent."
A_break() {
    on pc2 ip addr del 10.0.0.2/24 dev eth1
    on pc2 ip addr add 10.0.0.3/24 dev eth1
    on pc1 ip neigh flush dev eth1
}
A_fix() { on pc2 ip addr del 10.0.0.3/24 dev eth1; on pc2 ip addr add 10.0.0.2/24 dev eth1; }

B_why="eth1 on pc2 was switched off. Clue: ip link on pc1 shows eth1 without carrier, so nothing above layer 1 matters yet."
B_break() { on pc2 ip link set eth1 down; }
B_fix() { on pc2 ip link set eth1 up; }

C_why="pc1 has a permanent neighbor entry with a wrong MAC for 10.0.0.2. Clue: no ARP at all, and the frames leave with a MAC that belongs to nobody."
C_break() { on pc1 ip neigh replace 10.0.0.2 lladdr 02:00:00:00:00:99 dev eth1 nud permanent; }
C_fix() { on pc1 ip neigh del 10.0.0.2 dev eth1; }

D_why="pc1 has mask /32 instead of /24, so it thinks 10.0.0.2 is not its neighbor. Clue: ip route get 10.0.0.2 points to eth0, and eth1 is silent."
D_break() { on pc1 ip addr del 10.0.0.1/24 dev eth1; on pc1 ip addr add 10.0.0.1/32 dev eth1; }
D_fix() { on pc1 ip addr del 10.0.0.1/32 dev eth1; on pc1 ip addr add 10.0.0.1/24 dev eth1; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
