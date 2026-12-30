#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp16 FAULTS="A B C D" MARK=h1
healthy() { ping_ok h1 10.10.10.22; }

A_why="leaf1 no longer announces its VNIs. Clue: the BGP session is up, but leaf2 receives no EVPN routes from leaf1."
A_break() { frr leaf1 'router bgp 65000' 'address-family l2vpn evpn' 'no advertise-all-vni'; }
A_fix() { frr leaf1 'router bgp 65000' 'address-family l2vpn evpn' 'advertise-all-vni'; }

B_why="leaf2 lost the route to the loopback of leaf1. Clue: the directly connected addresses ping, the loopbacks do not, and the tunnel runs between loopbacks."
B_break() { on leaf2 ip route del 10.255.0.1/32; }
B_fix() { on leaf2 ip route add 10.255.0.1/32 via 10.0.12.1; }

C_why="vxlan100 on leaf2 is not in the bridge. Clue: BGP is fine, but 'show evpn vni' on leaf2 has no working VNI 100."
C_break() { on leaf2 ip link set vxlan100 nomaster; }
C_fix() { on leaf2 ip link set vxlan100 master br100; }

D_why="leaf1 does not use the EVPN address family with leaf2. Clue: leaf1 has no EVPN neighbors in 'show bgp l2vpn evpn summary'."
D_break() { frr leaf1 'router bgp 65000' 'address-family l2vpn evpn' 'no neighbor 10.255.0.2 activate'; }
D_fix() { frr leaf1 'router bgp 65000' 'address-family l2vpn evpn' 'neighbor 10.255.0.2 activate'; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
