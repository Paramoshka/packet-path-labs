#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp26 FAULTS="A B C D" MARK=r1
healthy() { reach r1 2001:db8:3::3 -6 -I 2001:db8:1::1; }

A_why="r3 stopped announcing 2001:db8:3::3/128. Clue: sessions are up, but the prefix is already missing on r2."
A_break() { frr r3 'router bgp 65003' 'address-family ipv6 unicast' 'no network 2001:db8:3::3/128'; }
A_fix() { frr r3 'router bgp 65003' 'address-family ipv6 unicast' 'network 2001:db8:3::3/128'; }

B_why="r1 does not use the IPv6 address family with r2. Clue: r2 is missing from the IPv6 summary on r1. An IPv6 session does not automatically carry IPv6 routes."
B_break() { frr r1 'router bgp 65001' 'address-family ipv6 unicast' 'no neighbor 2001:db8:12::2 activate'; }
B_fix() { frr r1 'router bgp 65001' 'address-family ipv6 unicast' 'neighbor 2001:db8:12::2 activate'; }

C_why="IPv6 forwarding is off on r2. Clue: BGP and routes are fine, packets stop inside r2."
C_break() { sysctl_on r2 net.ipv6.conf.all.forwarding=0; }
C_fix() { sysctl_on r2 net.ipv6.conf.all.forwarding=1; }

D_why="r1 stopped announcing its own loopback. Clue: requests reach r3, but r3 has no route back to 2001:db8:1::1."
D_break() { frr r1 'router bgp 65001' 'address-family ipv6 unicast' 'no network 2001:db8:1::1/128'; }
D_fix() { frr r1 'router bgp 65001' 'address-family ipv6 unicast' 'network 2001:db8:1::1/128'; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
