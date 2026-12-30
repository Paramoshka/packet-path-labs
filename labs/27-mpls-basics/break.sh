#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp27 FAULTS="A B C D" MARK=r1
healthy() {
    on r1 ip route show 3.3.3.3/32 | grep -q 'encap mpls' &&
    on r3 ip route show 1.1.1.1/32 | grep -q 'encap mpls' &&
    reach r1 3.3.3.3
}

A_why="r2 does not run LDP on eth2. Clue: r2 has only one LDP neighbor, r3 has none, and ping still works as plain IP."
A_break() { frr r2 'mpls ldp' 'address-family ipv4' 'no interface eth2'; }
A_fix() { frr r2 'mpls ldp' 'address-family ipv4' 'interface eth2'; }

B_why="r1 does not run LDP on eth1. Clue: OSPF is fine, but routes on r1 have no label."
B_break() { frr r1 'mpls ldp' 'address-family ipv4' 'no interface eth1'; }
B_fix() { frr r1 'mpls ldp' 'address-family ipv4' 'interface eth1'; }

C_why="r2 does not accept MPLS packets on eth1. Clue: LDP and labels are perfect, labeled packets reach r2 and disappear. Plain IP to r2 itself works."
C_break() { sysctl_on r2 net.mpls.conf.eth1.input=0; }
C_fix() { sysctl_on r2 net.mpls.conf.eth1.input=1; }

D_why="r3 does not announce 3.3.3.3/32 in OSPF. Clue: LDP uses this address for its own session, so labels fail because plain routing failed first."
D_break() { frr r3 'router ospf' 'no network 3.3.3.3/32 area 0'; }
D_fix() { frr r3 'router ospf' 'network 3.3.3.3/32 area 0'; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
