#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp39 FAULTS="A B C D E" MARK=client
healthy() {
    on client dig @10.39.3.53 app.lab.test +short +time=2 +tries=1 | grep -qx 10.39.2.10 || return 1
    on client curl -s --max-time 3 http://10.39.2.10:8080/ | grep -q packet-path-labs
}

A_why="client lost its route to the server network. Clue: 'ip route get 10.39.2.10' points to the management interface and no SYN appears on the lab link."
A_break() { on client ip route del 10.39.2.0/24 via 10.39.1.1; }
A_fix() { on client ip route add 10.39.2.0/24 via 10.39.1.1; }

B_why="The server has no route back to the client. Clue: the request arrives at the server and the reply leaves through the wrong interface."
B_break() { on server ip route del 10.39.1.0/24 via 10.39.2.1; }
B_fix() { on server ip route add 10.39.1.0/24 via 10.39.2.1; }

C_why="r1 drops TCP/8080 from the client to the server. Clue: ping and DNS work. SYN enters r1, does not leave it, and a rule counter grows."
C_break() { on r1 iptables -I FORWARD -i eth1 -o eth2 -p tcp --dport 8080 -j DROP; }
C_fix() { on r1 iptables -D FORWARD -i eth1 -o eth2 -p tcp --dport 8080 -j DROP; }

D_why="The DNS server is not running. Clue: HTTP by address works, names do not, and nothing listens on port 53."
D_break() { on dns pkill -TERM dnsmasq; }
D_fix() { on dns dnsmasq --conf-file=/etc/dnsmasq.conf; }

E_why="The web server is not running. Clue: DNS works, and the server answers SYN with RST."
E_break() { on server pkill -TERM -f 'python3 -m http.server'; }
E_fix() { bg server 'exec python3 -m http.server 8080 --directory /www'; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
