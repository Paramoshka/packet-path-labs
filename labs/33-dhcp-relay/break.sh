#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp33 FAULTS="A B C D E" MARK=client
healthy() {
    on client pkill udhcpc
    on client ip -4 addr flush dev eth1
    on client udhcpc -i eth1 -s /etc/lab/udhcpc.sh -f -q -n -t 3 -T 2 || return 1
    on client ip -4 addr show dev eth1 | grep -q 'inet 10\.33\.0\.1[0-5][0-9]/24' || return 1
    ping_ok client 10.33.1.2 || return 1
    on client dig +short +time=2 +tries=1 server.lab.test | grep -qx 10.33.1.2
}
stop_dns() { on "$1" pkill -TERM dnsmasq; on "$1" sleep 1; }
start_dns() { on "$1" dnsmasq "--conf-file=$2"; }
# server_with SED: run the server with a changed copy of its config
server_with() {
    on server sh -c "sed '$1' /etc/dnsmasq.conf > /tmp/dnsmasq.conf"
    stop_dns server; start_dns server /tmp/dnsmasq.conf
}

A_why="The relay program is not running. Clue: Discover arrives on eth1 of the relay and nothing leaves on eth2. A router does not forward broadcasts by itself."
A_break() { stop_dns relay; }
A_fix() { start_dns relay /etc/dnsmasq.conf; }

B_why="The server has no route back to 10.33.0.0/24. Clue: the server gets the request and has an Offer ready, but it does not reach the relay address 10.33.0.1."
B_break() { on server ip route del 10.33.0.0/24; }
B_fix() { on server ip route add 10.33.0.0/24 via 10.33.1.1; }

C_why="The server hands out 10.33.0.254 as the gateway, and nobody has that address. Clue: the lease looks fine, but the client cannot leave its network."
C_break() { server_with 's/option:router,10.33.0.1/option:router,10.33.0.254/'; }
C_fix() { stop_dns server; start_dns server /etc/dnsmasq.conf; }

D_why="Forwarding is off on the relay. Clue: DHCP works, because the relay program sends its own packets, but normal traffic of the client does not pass."
D_break() { sysctl_on relay net.ipv4.ip_forward=0; }
D_fix() { sysctl_on relay net.ipv4.ip_forward=1; }

E_why="The server has a pool for 10.34.0.0 instead of 10.33.0.0. Clue: requests arrive, no Offer is sent, and the server log says there is no address range for this relay."
E_break() { server_with 's/^dhcp-range=10.33.0.100,10.33.0.150/dhcp-range=10.34.0.100,10.34.0.150/'; }
E_fix() { stop_dns server; start_dns server /etc/dnsmasq.conf; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
