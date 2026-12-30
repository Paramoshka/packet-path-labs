#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp07 FAULTS="A B C D" MARK=r1
healthy() { has_route r3 10.10.10.0/24 && ! has_route r3 10.20.20.0/24; }
refresh_r2() { on r2 vtysh -c 'clear bgp 10.0.23.2 soft out'; }

A_why="r1 stopped sending communities to r2. Clue: both prefixes arrive on r2, but without any tag, so the policy matches nothing."
A_break() { frr r1 'router bgp 65001' 'address-family ipv4 unicast' 'no neighbor 10.0.12.2 send-community'; on r1 vtysh -c 'clear bgp *'; }
A_fix() { frr r1 'router bgp 65001' 'address-family ipv4 unicast' 'neighbor 10.0.12.2 send-community'; on r1 vtysh -c 'clear bgp *'; }

B_why="The list named BLUE on r2 matches 65001:200, which is the red tag. Clue: r3 has the red prefix and not the blue one."
B_break() {
    frr r2 'no bgp community-list standard BLUE permit 65001:100' 'bgp community-list standard BLUE permit 65001:200'
    refresh_r2
}
B_fix() {
    frr r2 'no bgp community-list standard BLUE permit 65001:200' 'bgp community-list standard BLUE permit 65001:100'
    refresh_r2
}

C_why="r1 tags the blue prefix 65001:300 instead of 65001:100. Clue: r2 receives a tag, just not the one its policy looks for."
C_break() { frr r1 'route-map TAG permit 10' 'set community 65001:300'; on r1 vtysh -c 'clear bgp *'; }
C_fix() { frr r1 'route-map TAG permit 10' 'set community 65001:100'; on r1 vtysh -c 'clear bgp *'; }

D_why="EXPORT-BLUE on r2 has an extra permit without a match, so it lets everything through. Clue: r3 has both prefixes."
D_break() { frr r2 'route-map EXPORT-BLUE permit 20'; refresh_r2; }
D_fix() { frr r2 'no route-map EXPORT-BLUE permit 20'; refresh_r2; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
