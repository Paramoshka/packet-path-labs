#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp32 FAULTS="A B C D" MARK=client
ask() { on client dig @10.32.0.1 app.lab.test A +short +time=2 +tries=1 "$@" | grep -qx 192.0.2.80; }
healthy() { ask && ask +tcp; }
start_auth() { on auth named -u root -c "$1"; }
stop_auth() { on auth pkill -TERM named; on auth sleep 1; }

A_why="named is not running on auth. Clue: the resolver answers, but with SERVFAIL. auth itself answers ping and refuses port 53. The failure appears only when the cache expires."
A_break() { stop_auth; }
A_fix() { start_auth /etc/lab/named.conf; }

B_why="The resolver drops DNS over TCP. Clue: a normal dig works and dig +tcp times out. DNS needs both UDP and TCP on port 53."
B_break() { on resolver iptables -I INPUT -i eth1 -p tcp --dport 53 -j DROP; }
B_fix() { on resolver iptables -D INPUT -i eth1 -p tcp --dport 53 -j DROP; }

C_why="The resolver drops everything it sends to auth. Clue: SERVFAIL again, but this time auth is healthy and simply receives no questions."
C_break() { on resolver iptables -I OUTPUT -o eth2 -d 10.32.1.2 -j DROP; }
C_fix() { on resolver iptables -D OUTPUT -o eth2 -d 10.32.1.2 -j DROP; }

D_why="auth serves a zone with a wrong address, 192.0.2.81. Clue: no errors anywhere, DNS works and gives the wrong answer. Ask auth directly to see where the answer comes from."
D_break() {
    on auth sh -c 'sed s/192.0.2.80/192.0.2.81/ /etc/lab/lab.test.zone > /tmp/lab.test.zone'
    on auth sh -c 'sed s,/etc/lab/lab.test.zone,/tmp/lab.test.zone, /etc/lab/named.conf > /tmp/named.conf'
    stop_auth; start_auth /tmp/named.conf
}
D_fix() { stop_auth; start_auth /etc/lab/named.conf; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
