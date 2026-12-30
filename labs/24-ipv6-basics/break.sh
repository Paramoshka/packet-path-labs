#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp24 FAULTS="A B C D" MARK=h1
healthy() { ping_ok h1 -6 2001:db8:1::2 && ping_ok h2 -6 2001:db8:1::1; }

A_why="h2 has an address in 2001:db8:2::/64, h1 is in 2001:db8:1::/64. Clue: link-local ping works, so the link is fine."
A_break() { on h2 ip -6 addr del 2001:db8:1::2/64 dev eth1; on h2 ip -6 addr add 2001:db8:2::2/64 dev eth1; }
A_fix() { on h2 ip -6 addr del 2001:db8:2::2/64 dev eth1; on h2 ip -6 addr add 2001:db8:1::2/64 dev eth1; }

B_why="h1 has a permanent neighbor entry with a wrong MAC for h2. Clue: no Neighbor Solicitation is sent, and the entry says PERMANENT."
B_break() { on h1 ip -6 neigh replace 2001:db8:1::2 lladdr 02:00:00:00:00:99 dev eth1 nud permanent; }
B_fix() { on h1 ip -6 neigh del 2001:db8:1::2 dev eth1; }

C_why="IPv6 is switched off on eth1 of h2. Clue: the interface does not even have an fe80:: address."
C_break() { sysctl_on h2 net.ipv6.conf.eth1.disable_ipv6=1; }
C_fix() { sysctl_on h2 net.ipv6.conf.eth1.disable_ipv6=0; on h2 ip -6 addr add 2001:db8:1::2/64 dev eth1; }

D_why="h1 has prefix length /128 instead of /64, so it does not see h2 as a neighbor. Clue: 'ip -6 route get' does not point to eth1."
D_break() { on h1 ip -6 addr del 2001:db8:1::1/64 dev eth1; on h1 ip -6 addr add 2001:db8:1::1/128 dev eth1; }
D_fix() { on h1 ip -6 addr del 2001:db8:1::1/128 dev eth1; on h1 ip -6 addr add 2001:db8:1::1/64 dev eth1; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
