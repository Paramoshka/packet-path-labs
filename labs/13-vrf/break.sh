#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp13 FAULTS="A B C" MARK=r1
healthy() { ping_ok r1 -I vrf-blue 10.0.0.2 && ping_ok r1 -I vrf-red 10.0.0.2; }

A_why="eth2 on r1 is in vrf-blue instead of vrf-red. Clue: table 200 is empty and table 100 has the same network twice."
A_break() { on r1 ip link set eth2 master vrf-blue; }
A_fix() { on r1 ip link set eth2 master vrf-red; }

B_why="Table 200 has a blackhole for 10.0.0.0/25. Clue: the normal /24 is still there, but the more specific route wins, and only in this table."
B_break() { on r1 ip route add blackhole 10.0.0.0/25 table 200; }
B_fix() { on r1 ip route del blackhole 10.0.0.0/25 table 200; }

C_why="The red host has the address 10.0.0.22 instead of 10.0.0.2. Clue: the VRFs on r1 are fine, but ARP in the red one gets no answer."
C_break() {
    on red ip addr del 10.0.0.2/24 dev eth1
    on red ip addr add 10.0.0.22/24 dev eth1
    on r1 ip neigh flush dev eth2
}
C_fix() {
    on red ip addr del 10.0.0.22/24 dev eth1
    on red ip addr add 10.0.0.2/24 dev eth1
    on red ip route replace default via 10.0.0.1
}

. "$(dirname "$0")/../../scripts/fault-lib.sh"
