#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp28 FAULTS="A B C D" MARK=leaf1
healthy() { [ "$(next_hops leaf1 10.3.0.0/24)" -eq 2 ] && [ "$(next_hops leaf3 10.1.0.0/24)" -eq 2 ]; }

A_why="spine2 shut its session to leaf1. Clue: only leaf1 is affected, and spine2 says Idle (Admin)."
A_break() { frr spine2 'router bgp 65000' 'neighbor 10.0.21.2 shutdown'; }
A_fix() { frr spine2 'router bgp 65000' 'no neighbor 10.0.21.2 shutdown'; }

B_why="leaf1 may install only one path. Clue: both routes are in BGP on leaf1, only one goes into the routing table. leaf3 is fine."
B_break() { frr leaf1 'router bgp 65101' 'address-family ipv4 unicast' 'maximum-paths 1'; }
B_fix() { frr leaf1 'router bgp 65101' 'address-family ipv4 unicast' 'maximum-paths 2'; }

C_why="leaf3 makes its AS path longer towards spine2. Clue: both paths reach leaf1, but one is longer, so they are not equal any more."
C_break() {
    frr leaf3 'route-map PREPEND permit 10' 'set as-path prepend 65103 65103' 'router bgp 65103' 'address-family ipv4 unicast' 'neighbor 10.0.23.1 route-map PREPEND out'
    on leaf3 vtysh -c 'clear bgp 10.0.23.1 soft out'
}
C_fix() {
    frr leaf3 'router bgp 65103' 'address-family ipv4 unicast' 'no neighbor 10.0.23.1 route-map PREPEND out'
    frr leaf3 'no route-map PREPEND'
    on leaf3 vtysh -c 'clear bgp 10.0.23.1 soft out'
}

D_why="spine1 expects AS 65130 from leaf3, which is AS 65103. Clue: the session keeps restarting with 'Bad Peer AS'."
D_break() { frr spine1 'router bgp 65000' 'neighbor 10.0.13.2 remote-as 65130'; }
D_fix() { frr spine1 'router bgp 65000' 'neighbor 10.0.13.2 remote-as 65103'; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
