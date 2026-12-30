#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp12 FAULTS="A B C D E" MARK=h10
healthy() { ping_ok h10 10.20.20.20; }

A_why="VLAN 20 is missing on the trunk port. Clue: h10 reaches both router addresses, but nothing tagged 20 arrives at the switch side of h20."
A_break() { on sw1 bridge vlan del dev eth3 vid 20; }
A_fix() { on sw1 bridge vlan add dev eth3 vid 20; }

B_why="Forwarding is off on r1. Clue: packets come in on eth1.10 and never leave on eth1.20."
B_break() { sysctl_on r1 net.ipv4.ip_forward=0; }
B_fix() { sysctl_on r1 net.ipv4.ip_forward=1; }

C_why="h20 has no route back to 10.10.10.0/24. Clue: requests reach h20, replies do not come out of eth1."
C_break() { on h20 ip route del 10.10.10.0/24; }
C_fix() { on h20 ip route add 10.10.10.0/24 via 10.20.20.1; }

D_why="The interface eth1.20 on r1 really uses VLAN 30. Clue: the name is only a name, 'ip -d link' shows the real VLAN number."
D_break() {
    on r1 ip link del eth1.20
    on r1 ip link add link eth1 name eth1.20 type vlan id 30
    on r1 ip addr add 10.20.20.1/24 dev eth1.20
    on r1 ip link set eth1.20 up
}
D_fix() {
    on r1 ip link del eth1.20
    on r1 ip link add link eth1 name eth1.20 type vlan id 20
    on r1 ip addr add 10.20.20.1/24 dev eth1.20
    on r1 ip link set eth1.20 up
}

E_why="The trunk sends VLAN 10 without a tag. Clue: frames from h10 arrive at r1 on eth1, not on eth1.10."
E_break() { on sw1 bridge vlan add dev eth3 vid 10 untagged; }
E_fix() { on sw1 bridge vlan add dev eth3 vid 10; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
