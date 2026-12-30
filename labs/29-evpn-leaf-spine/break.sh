#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp29 FAULTS="A B C D" MARK=h1
healthy() { ping_ok h1 10.10.10.22; }

A_why="leaf2 does not announce its loopback 10.255.0.2 to the spines. Clue: the underlay sessions are up, but leaf1 has no route to the other tunnel end."
A_break() { frr leaf2 'router bgp 65102' 'address-family ipv4 unicast' 'no network 10.255.0.2/32'; }
A_fix() { frr leaf2 'router bgp 65102' 'address-family ipv4 unicast' 'network 10.255.0.2/32'; }

B_why="leaf1 no longer announces its VNIs. Clue: the EVPN session is up, but leaf2 gets no routes from leaf1."
B_break() { frr leaf1 'router bgp 65101' 'address-family l2vpn evpn' 'no advertise-all-vni'; }
B_fix() { frr leaf1 'router bgp 65101' 'address-family l2vpn evpn' 'advertise-all-vni'; }

C_why="leaf2 dropped ebgp-multihop for the EVPN session. Clue: the loopbacks ping, but eBGP by default allows only a directly connected neighbor."
C_break() { frr leaf2 'router bgp 65102' 'no neighbor 10.255.0.1 ebgp-multihop'; on leaf2 vtysh -c 'clear bgp 10.255.0.1'; }
C_fix() { frr leaf2 'router bgp 65102' 'neighbor 10.255.0.1 ebgp-multihop 5'; on leaf2 vtysh -c 'clear bgp 10.255.0.1'; }

D_why="vxlan100 on leaf1 is not in the bridge. Clue: underlay and BGP are fine, frames from h1 never enter the tunnel."
D_break() { on leaf1 ip link set vxlan100 nomaster; }
D_fix() { on leaf1 ip link set vxlan100 master br100; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
