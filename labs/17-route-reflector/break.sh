#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp17 FAULTS="A B C D" MARK=r1
healthy() {
    has_route r1 2.2.2.2/32 && has_route r1 3.3.3.3/32 && has_route r2 1.1.1.1/32 &&
    has_route r2 3.3.3.3/32 && has_route r3 1.1.1.1/32 && has_route r3 2.2.2.2/32
}

A_why="r1 and r2 are not route-reflector clients any more. Clue: r3 still sees everything, but r1 and r2 do not see each other. The RR does not pass routes between two ordinary iBGP peers."
A_break() {
    frr rr 'router bgp 65000' 'address-family ipv4 unicast' 'no neighbor 10.0.1.2 route-reflector-client' 'no neighbor 10.0.2.2 route-reflector-client'
}
A_fix() {
    frr rr 'router bgp 65000' 'address-family ipv4 unicast' 'neighbor 10.0.1.2 route-reflector-client' 'neighbor 10.0.2.2 route-reflector-client'
}

B_why="r1 has no route to 10.0.2.0/30, where the next hop for 2.2.2.2 lives. Clue: the prefix is in the BGP table on r1, but it is not valid and not installed."
B_break() { on r1 ip route del 10.0.2.0/30; }
B_fix() { on r1 ip route add 10.0.2.0/30 via 10.0.1.1; }

C_why="r3 stopped announcing 3.3.3.3/32. Clue: the route is missing on the RR too, so reflection is not the problem."
C_break() { frr r3 'router bgp 65000' 'address-family ipv4 unicast' 'no network 3.3.3.3/32'; }
C_fix() { frr r3 'router bgp 65000' 'address-family ipv4 unicast' 'network 3.3.3.3/32'; }

D_why="r1 has the same router ID as r2. Clue: r1 sees its own ID as the originator of routes from r2 and drops them as a loop. r2 does the same."
D_break() { frr r1 'router bgp 65000' 'bgp router-id 2.2.2.2'; on r1 vtysh -c 'clear bgp *'; }
D_fix() { frr r1 'router bgp 65000' 'bgp router-id 1.1.1.1'; on r1 vtysh -c 'clear bgp *'; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
