#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp30 FAULTS="A B C D E" MARK=client
healthy() { on client curl -s --max-time 3 http://10.30.0.2:8080/ | grep -q packet-path-labs; }
WEB='exec python3 -m http.server 8080 --directory /www'
start_web() { bg server "$WEB"; }
stop_web() { on server pkill -TERM -f 'python3 -m http.server'; }

A_why="The server drops incoming packets to port 8080. Clue: SYN arrives, no answer at all, and 'ss' on the server shows no half-open connection."
A_break() { on server iptables -I INPUT -i eth1 -p tcp --dport 8080 -j DROP; }
A_fix() { on server iptables -D INPUT -i eth1 -p tcp --dport 8080 -j DROP; }

B_why="The web server is not running. Clue: RST comes back at once, and nothing listens on 8080."
B_break() { stop_web; }
B_fix() { start_web; }

C_why="The web server listens only on 127.0.0.1. Clue: the client gets RST as if nothing was running, but curl on the server itself works. Look at the address in 'ss -ltn'."
C_break() { stop_web; on server sleep 1; bg server "$WEB --bind 127.0.0.1"; }
C_fix() { stop_web; on server sleep 1; start_web; }

D_why="The server drops its own SYN/ACK. Clue: the client sees the same silence as with a blocked port, but the server has a connection in SYN-RECV."
D_break() { on server iptables -I OUTPUT -o eth1 -p tcp --sport 8080 --tcp-flags SYN,ACK SYN,ACK -j DROP; }
D_fix() { on server iptables -D OUTPUT -o eth1 -p tcp --sport 8080 --tcp-flags SYN,ACK SYN,ACK -j DROP; }

E_why="The web server process is frozen. Clue: the TCP handshake succeeds because the kernel does it, but no HTTP answer comes. The network is fine, the program is not."
E_break() { on server pkill -STOP -f 'python3 -m http.server'; }
E_fix() { on server pkill -CONT -f 'python3 -m http.server'; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
