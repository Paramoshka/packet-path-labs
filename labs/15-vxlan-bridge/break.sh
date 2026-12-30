#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp15 FAULTS="A B C D" MARK=h1a
healthy() {
    for _h in h1a h1b; do
        for _i in 21 22; do ping_ok $_h 10.10.10.$_i || return 1; done
    done
}
mac_h2a() { value h2a cat /sys/class/net/eth1/address; }

A_why="Port eth2 on vtep2 is not in the bridge. Clue: only h2b is unreachable, so the tunnel itself is fine."
A_break() { on vtep2 ip link set eth2 nomaster; }
A_fix() { on vtep2 ip link set eth2 master br100; }

B_why="vtep1 has a static FDB entry that puts the MAC of h2a on the local port eth2. Clue: ARP works because it is broadcast, unicast to h2a goes to h1b."
B_break() { on vtep1 bridge fdb replace "$(mac_h2a)" dev eth2 master static; }
B_fix() { on vtep1 bridge fdb del "$(mac_h2a)" dev eth2 master; }

C_why="Ports eth2 and vxlan100 on vtep1 are isolated from each other. Clue: h1b still reaches h1a, but nothing behind the tunnel."
C_break() { on vtep1 bridge link set dev eth2 isolated on; on vtep1 bridge link set dev vxlan100 isolated on; }
C_fix() { on vtep1 bridge link set dev eth2 isolated off; on vtep1 bridge link set dev vxlan100 isolated off; }

D_why="vtep2 lost its underlay address 192.0.2.2. Clue: vtep1 cannot ping vtep2. When every remote host fails, check the outer network first."
D_break() { on vtep2 ip addr del 192.0.2.2/30 dev eth3; on vtep2 ip addr add 192.0.2.6/30 dev eth3; }
D_fix() { on vtep2 ip addr del 192.0.2.6/30 dev eth3; on vtep2 ip addr add 192.0.2.2/30 dev eth3; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
