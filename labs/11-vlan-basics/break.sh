#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp11 FAULTS="A B C D" MARK=h1
healthy() { ping_ok h1 10.10.10.12; }

A_why="The switch port of h2 is in VLAN 20. Clue: ARP from h1 enters the switch and never leaves on eth2."
A_break() { on sw1 bridge vlan del dev eth2 vid 10; on sw1 bridge vlan add dev eth2 vid 20 pvid untagged; }
A_fix() { on sw1 bridge vlan del dev eth2 vid 20; on sw1 bridge vlan add dev eth2 vid 10 pvid untagged; }

B_why="Port eth2 sends VLAN 10 with a tag. Clue: frames reach h2 with an 802.1Q header, and h2 does not expect one."
B_break() { on sw1 bridge vlan add dev eth2 vid 10 pvid; }
B_fix() { on sw1 bridge vlan add dev eth2 vid 10 pvid untagged; }

C_why="Port eth1 has no PVID, so the switch does not know the VLAN of untagged frames and drops them. Clue: 'bridge vlan show' has no PVID on eth1."
C_break() { on sw1 bridge vlan add dev eth1 vid 10 untagged; }
C_fix() { on sw1 bridge vlan add dev eth1 vid 10 pvid untagged; }

D_why="Port eth2 is not in the bridge any more. Clue: it is up, but 'bridge link' does not list it."
D_break() { on sw1 ip link set eth2 nomaster; }
D_fix() {
    on sw1 ip link set eth2 master br0
    on sw1 bridge vlan del dev eth2 vid 1
    on sw1 bridge vlan add dev eth2 vid 10 pvid untagged
}

. "$(dirname "$0")/../../scripts/fault-lib.sh"
