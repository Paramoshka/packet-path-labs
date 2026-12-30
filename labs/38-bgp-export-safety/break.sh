#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp38 FAULTS="A B C D" MARK=customer
healthy() {
    has_route up2 203.0.113.0/24 && ! has_route up2 198.51.100.0/24 && has_route customer 198.51.100.0/24
}
refresh() { on "$1" vtysh -c 'clear bgp * soft'; }

A_why="customer uses ALLOW-ALL towards up2 instead of OWN-ONLY. Clue: up2 learned 198.51.100.0/24 through the customer. This is a route leak."
A_break() { frr customer 'router bgp 65001' 'address-family ipv4 unicast' 'neighbor 10.38.34.2 route-map ALLOW-ALL out'; refresh customer; }
A_fix() { frr customer 'router bgp 65001' 'address-family ipv4 unicast' 'neighbor 10.38.34.2 route-map OWN-ONLY out'; refresh customer; }

B_why="The prefix-list OWN permits 203.0.113.0/25, but the network is a /24. Clue: the filter is attached and matches nothing, so up2 gets no routes."
B_break() { frr customer 'no ip prefix-list OWN seq 5 permit 203.0.113.0/24' 'ip prefix-list OWN seq 5 permit 203.0.113.0/25'; refresh customer; }
B_fix() { frr customer 'no ip prefix-list OWN seq 5 permit 203.0.113.0/25' 'ip prefix-list OWN seq 5 permit 203.0.113.0/24'; refresh customer; }

C_why="up1 lost its export policy towards the customer. Clue: up1 has the route to 198.51.100.0/24, but its summary says (Policy) and the customer gets nothing."
C_break() { frr up1 'router bgp 65002' 'address-family ipv4 unicast' 'no neighbor 10.38.23.2 route-map ALLOW-ALL out'; refresh up1; }
C_fix() { frr up1 'router bgp 65002' 'address-family ipv4 unicast' 'neighbor 10.38.23.2 route-map ALLOW-ALL out'; refresh up1; }

D_why="OWN-ONLY has an extra permit without a match, so it lets everything out. Clue: the right map is attached to the neighbor, the mistake is inside it."
D_break() { frr customer 'route-map OWN-ONLY permit 20'; refresh customer; }
D_fix() { frr customer 'no route-map OWN-ONLY permit 20'; refresh customer; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
