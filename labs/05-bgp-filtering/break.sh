#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp05 FAULTS="A B C D E" MARK=r1
healthy() { reach r1 3.3.3.3 -I 1.1.1.1 && ! has_route r1 33.33.33.33/32; }
refresh_r2() { on r2 vtysh -c 'clear bgp 10.0.12.1 soft out'; }

A_why="The prefix-list on r2 permits 3.3.3.0/32 instead of 3.3.3.3/32. Clue: r2 has the route and does not send it to r1."
A_break() {
    frr r2 'no ip prefix-list TO-R1 seq 5 permit 3.3.3.3/32' 'ip prefix-list TO-R1 seq 5 permit 3.3.3.0/32'
    refresh_r2
}
A_fix() {
    frr r2 'no ip prefix-list TO-R1 seq 5 permit 3.3.3.0/32' 'ip prefix-list TO-R1 seq 5 permit 3.3.3.3/32'
    refresh_r2
}

B_why="r2 uses ALLOW-ALL towards r1 instead of the filter. Clue: everything pings, but r1 also learned 33.33.33.33/32."
B_break() { frr r2 'router bgp 65002' 'address-family ipv4 unicast' 'neighbor 10.0.12.1 route-map ALLOW-ALL out'; refresh_r2; }
B_fix() { frr r2 'router bgp 65002' 'address-family ipv4 unicast' 'neighbor 10.0.12.1 route-map FILTER-TO-R1 out'; refresh_r2; }

C_why="r1 lost its import policy for r2. Clue: r2 advertises the prefix, but the summary on r1 says (Policy)."
C_break() { frr r1 'router bgp 65001' 'address-family ipv4 unicast' 'no neighbor 10.0.12.2 route-map ALLOW-ALL in'; on r1 vtysh -c 'clear bgp 10.0.12.2'; }
C_fix() { frr r1 'router bgp 65001' 'address-family ipv4 unicast' 'neighbor 10.0.12.2 route-map ALLOW-ALL in'; on r1 vtysh -c 'clear bgp 10.0.12.2'; }

D_why="ALLOW-ALL on r3 starts with a deny rule, so the map does the opposite of its name. Clue: r2 receives nothing from r3."
D_break() { frr r3 'route-map ALLOW-ALL deny 5'; on r3 vtysh -c 'clear bgp *'; }
D_fix() { frr r3 'no route-map ALLOW-ALL deny 5'; on r3 vtysh -c 'clear bgp *'; }

E_why="A deny with a lower number sits before the permit in TO-R1. Clue: the permit is still there, but the first match wins."
E_break() { frr r2 'ip prefix-list TO-R1 seq 1 deny 3.3.3.0/24 le 32'; refresh_r2; }
E_fix() { frr r2 'no ip prefix-list TO-R1 seq 1 deny 3.3.3.0/24 le 32'; refresh_r2; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
