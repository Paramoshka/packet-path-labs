#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp18 FAULTS="A B C D" MARK=edge1
healthy() { has_route edge2 203.0.113.0/24 && has_route edge1 100.64.0.0/24; }

A_why="edge1 no longer sets itself as next hop. Clue: edge2 has the route in BGP with next hop 192.0.2.2 and does not know how to get there."
A_break() { frr edge1 'router bgp 65000' 'address-family ipv4 unicast' 'no neighbor 2.2.2.2 next-hop-self'; }
A_fix() { frr edge1 'router bgp 65000' 'address-family ipv4 unicast' 'neighbor 2.2.2.2 next-hop-self'; }

B_why="core does not run OSPF on its link to edge2. Clue: the edges cannot reach each other's loopbacks, and iBGP depends on that."
B_break() { frr core 'router ospf' 'no network 10.0.2.0/30 area 0'; }
B_fix() { frr core 'router ospf' 'network 10.0.2.0/30 area 0'; }

C_why="isp1 stopped announcing 203.0.113.0/24. Clue: nothing is wrong inside your network. edge1 does not receive the prefix either."
C_break() { frr isp1 'router bgp 65100' 'address-family ipv4 unicast' 'no network 203.0.113.0/24'; }
C_fix() { frr isp1 'router bgp 65100' 'address-family ipv4 unicast' 'network 203.0.113.0/24'; }

D_why="edge1 turned off IPv4 routes on the session with edge2. Clue: loopbacks ping, but 2.2.2.2 is missing from the IPv4 summary on edge1."
D_break() { frr edge1 'router bgp 65000' 'address-family ipv4 unicast' 'no neighbor 2.2.2.2 activate'; }
D_fix() { frr edge1 'router bgp 65000' 'address-family ipv4 unicast' 'neighbor 2.2.2.2 activate' 'neighbor 2.2.2.2 next-hop-self'; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
