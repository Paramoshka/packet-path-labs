#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp35 FAULTS="A B C D E" MARK=h1
# Faults start from a finished tunnel (experiments 1-3); prepare builds it.
key() { value "$1" cat /tmp/wg-public; }
peer_gw1() { on gw1 wg set wg0 peer "$(key gw2)" endpoint 198.51.100.2:51820 allowed-ips "$1"; }
peer_gw2() { on gw2 wg set wg0 peer "$(key gw1)" endpoint 198.51.100.1:51820 allowed-ips "$1"; }
prepare() {
    peer_gw1 10.35.255.2/32,10.35.2.0/24
    peer_gw2 10.35.255.1/32,10.35.1.0/24
    on gw1 ip route replace 10.35.2.0/24 dev wg0
    on gw2 ip route replace 10.35.1.0/24 dev wg0
}
healthy() { ping_ok h1 10.35.2.10 && ping_ok h2 10.35.1.10; }

A_why="AllowedIPs on gw1 does not contain 10.35.2.0/24. Clue: the route points into wg0, but gw1 has no peer for this address, so nothing goes out on the WAN."
A_break() { peer_gw1 10.35.255.2/32; }
A_fix() { peer_gw1 10.35.255.2/32,10.35.2.0/24; }

B_why="gw2 has no route to 10.35.1.0/24 through wg0. Clue: requests come out of the tunnel and reach h2, but replies leave gw2 somewhere else. wg does not add routes for you."
B_break() { on gw2 ip route del 10.35.1.0/24 dev wg0; }
B_fix() { on gw2 ip route add 10.35.1.0/24 dev wg0; }

C_why="gw2 does not know gw1 as a peer. Clue: gw1 sends UDP/51820 again and again, gw2 receives it and stays silent. There is no handshake."
C_break() { on gw2 wg set wg0 peer "$(key gw1)" remove; }
C_fix() { peer_gw2 10.35.255.1/32,10.35.1.0/24; }

D_why="AllowedIPs on gw2 does not contain 10.35.1.0/24. Clue: the handshake works and encrypted packets arrive, but gw2 drops them after decryption, because this peer may not use that source address."
D_break() { peer_gw2 10.35.255.1/32; }
D_fix() { peer_gw2 10.35.255.1/32,10.35.1.0/24; }

E_why="Forwarding is off on gw2. Clue: the tunnel is perfect, gw1 can ping 10.35.255.2, but packets do not go from wg0 to h2."
E_break() { sysctl_on gw2 net.ipv4.ip_forward=0; }
E_fix() { sysctl_on gw2 net.ipv4.ip_forward=1; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
