#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp14 FAULTS="A B C D E" MARK=h1
healthy() { ping_ok h1 10.10.10.2 && ping_ok h1 -M do -s 1400 10.10.10.2; }
# vxlan NODE VNI LOCAL REMOTE PORT: rebuild the tunnel interface
vxlan() {
    on "$1" ip link del vxlan100
    on "$1" ip link add vxlan100 type vxlan id "$2" local "$3" remote "$4" dstport "$5" dev eth2
    on "$1" ip link set vxlan100 master br100
    on "$1" ip link set vxlan100 up
}

A_why="vtep2 uses VNI 200, vtep1 uses 100. Clue: UDP/4789 arrives at vtep2 and is dropped there. The VNI is visible in the capture."
A_break() { vxlan vtep2 200 192.0.2.2 192.0.2.1 4789; }
A_fix() { vxlan vtep2 100 192.0.2.2 192.0.2.1 4789; }

B_why="vtep1 sends the tunnel to 192.0.2.5 instead of 192.0.2.2. Clue: the VTEPs ping each other, but no UDP/4789 reaches vtep2 from vtep1."
B_break() { vxlan vtep1 100 192.0.2.1 192.0.2.5 4789; }
B_fix() { vxlan vtep1 100 192.0.2.1 192.0.2.2 4789; }

C_why="vtep2 uses UDP port 8472, vtep1 uses 4789. Clue: both sides send, each to a port nobody listens on."
C_break() { vxlan vtep2 100 192.0.2.2 192.0.2.1 8472; }
C_fix() { vxlan vtep2 100 192.0.2.2 192.0.2.1 4789; }

D_why="eth1 on vtep1 is not in the bridge. Clue: ARP from h1 enters vtep1, but nothing goes into the tunnel."
D_break() { on vtep1 ip link set eth1 nomaster; }
D_fix() { on vtep1 ip link set eth1 master br100; }

E_why="vxlan100 on vtep1 has MTU 1000. Clue: a normal ping works, a 1400-byte ping disappears and nobody reports an error, because a bridge does not send ICMP."
E_break() { on vtep1 ip link set vxlan100 mtu 1000; }
E_fix() { on vtep1 ip link set vxlan100 mtu 1450; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
