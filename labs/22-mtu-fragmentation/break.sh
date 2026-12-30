#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp22 FAULTS="A B C D" MARK=h1
healthy() {
    on h1 ip route flush cache
    ping_ok h1 -M do -s 1100 10.0.2.2 && ping_ok h1 -M dont -s 1400 10.0.2.2 || return 1
    on h1 ip route flush cache
    on h1 ping -c 2 -W 1 -M do -s 1400 10.0.2.2 2>&1 | grep -Eq 'mtu ?= ?1200'
}

A_why="A policy rule on r1 throws away everything r1 itself sends to h1. Clue: large DF packets vanish and h1 never gets 'Fragmentation needed'. Forwarded traffic is fine. See 'ip rule' on r1."
A_break() { on r1 ip rule add priority 50 iif lo to 10.0.1.2 blackhole; }
A_fix() { on r1 ip rule del priority 50; }

B_why="eth2 on r1 has MTU 1000 instead of 1200. Clue: r1 reports the real limit in its ICMP message. Read the number."
B_break() { on r1 ip link set eth2 mtu 1000; }
B_fix() { on r1 ip link set eth2 mtu 1200; }

C_why="eth1 on h2 has MTU 1000 while r1 sends up to 1200 bytes. Clue: r1 sends the packet, h2 never sees it, and nobody reports an error. Both ends of a link need the same MTU."
C_break() { on h2 ip link set eth1 mtu 1000; }
C_fix() { on h2 ip link set eth1 mtu 1200; }

D_why="h2 has no route back to 10.0.1.0/24. Clue: even the smallest ping fails, so this is not about MTU at all."
D_break() { on h2 ip route del 10.0.1.0/24; }
D_fix() { on h2 ip route add 10.0.1.0/24 via 10.0.2.1; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
