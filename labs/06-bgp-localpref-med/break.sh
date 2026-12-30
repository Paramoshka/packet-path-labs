#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp06 FAULTS="A B C D E" MARK=edge1
P=203.0.113.0/24
healthy() {
    on edge1 ip route show $P | grep -q 'via 10.0.0.2' &&
    on edge2 ip route show $P | grep -q 'via 192.0.2.6' &&
    on edge1 vtysh -c "show bgp ipv4 unicast $P" | grep -q '2 available'
}

A_why="edge2 no longer sets local preference 200 on routes from up2. Clue: both paths have local preference 100, so MED decides and up1 wins."
A_break() { frr edge2 'router bgp 65000' 'address-family ipv4 unicast' 'no neighbor 192.0.2.6 route-map HIGH-LOCALPREF in'; on edge2 vtysh -c 'clear bgp *'; }
A_fix() { frr edge2 'router bgp 65000' 'address-family ipv4 unicast' 'neighbor 192.0.2.6 route-map HIGH-LOCALPREF in'; on edge2 vtysh -c 'clear bgp *'; }

B_why="edge1 sets local preference 300 on routes from up1. Clue: 300 beats 200, and local preference is shared inside the AS, so both edges move."
B_break() {
    frr edge1 'route-map PREFER-UP1 permit 10' 'set local-preference 300' 'router bgp 65000' 'address-family ipv4 unicast' 'neighbor 192.0.2.2 route-map PREFER-UP1 in'
    on edge1 vtysh -c 'clear bgp *'
}
B_fix() {
    frr edge1 'router bgp 65000' 'address-family ipv4 unicast' 'no neighbor 192.0.2.2 route-map PREFER-UP1 in'
    frr edge1 'no route-map PREFER-UP1'
    on edge1 vtysh -c 'clear bgp *'
}

C_why="edge2 no longer sets itself as next hop. Clue: edge1 sees the path with next hop 192.0.2.6, has no route to it, and cannot use the path."
C_break() { frr edge2 'router bgp 65000' 'address-family ipv4 unicast' 'no neighbor 10.0.0.1 next-hop-self'; on edge2 vtysh -c 'clear bgp *'; }
C_fix() { frr edge2 'router bgp 65000' 'address-family ipv4 unicast' 'neighbor 10.0.0.1 next-hop-self'; on edge2 vtysh -c 'clear bgp *'; }

D_why="up1 stopped announcing the prefix. Clue: traffic still works through up2, but edge1 has only one path. The backup is gone and nobody noticed."
D_break() { frr up1 'router bgp 65100' 'address-family ipv4 unicast' "no network $P"; }
D_fix() { frr up1 'router bgp 65100' 'address-family ipv4 unicast' "network $P"; }

E_why="edge1 gives up1 weight 500. Clue: weight is compared before local preference and stays on one router, so only edge1 is wrong."
E_break() { frr edge1 'router bgp 65000' 'address-family ipv4 unicast' 'neighbor 192.0.2.2 weight 500'; on edge1 vtysh -c 'clear bgp *'; }
E_fix() { frr edge1 'router bgp 65000' 'address-family ipv4 unicast' 'no neighbor 192.0.2.2 weight 500'; on edge1 vtysh -c 'clear bgp *'; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
