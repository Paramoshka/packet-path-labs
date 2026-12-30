#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp21 FAULTS="A B C D E" MARK=h1
# The baseline firewall allows only ping. Faults start from a firewall that also
# publishes HTTP on h2:8080 to 10.0.1.0/24.
WEB='ip saddr 10.0.1.0/24 ip daddr 10.0.2.2 tcp dport 8080 accept'
EST='ct state established,related accept'
PING='ip protocol icmp accept'
# firewall POLICY RULE...: replace the whole filter table in one step
firewall() {
    _rules="table inet filter
delete table inet filter
table inet filter {
  chain forward {
    type filter hook forward priority 0; policy $1;"
    shift
    for _x do _rules="$_rules
    $_x"; done
    on fw sh -c "echo '$_rules
  }
}' | nft -f -"
}
good_firewall() { firewall drop "$EST" "$PING" "$WEB"; }
prepare() {
    on h2 sh -c 'command -v python3 || apk add --no-cache python3'
    on h2 sh -c 'mkdir -p /www && echo packet-path-labs > /www/index.html'
    on h2 sh -c 'ss -ltn | grep -q :8080' || bg h2 'exec python3 -m http.server 8080 --directory /www'
    on fw sh -c 'nft delete table inet edge 2>/dev/null; true'
    good_firewall
}
healthy() {
    ping_ok h1 10.0.2.2 || return 1
    on h1 curl -s --max-time 3 http://10.0.2.2:8080/ | grep -q packet-path-labs || return 1
    # A new connection from h2 to h1 must be dropped: curl exit code 28 is a timeout.
    on h2 curl -s --max-time 2 http://10.0.1.2:8080/
    [ $? -eq 28 ]
}

A_why="The permit rule checks the source port (sport 8080) instead of the destination port. Clue: the rule looks right at first sight, but its counter would stay at zero."
A_break() { firewall drop "$EST" "$PING" 'ip saddr 10.0.1.0/24 ip daddr 10.0.2.2 tcp sport 8080 accept'; }
A_fix() { good_firewall; }

B_why="A drop for port 8080 stands above the permit. Clue: both rules are in the list, and the first match wins."
B_break() { firewall drop "$EST" "$PING" 'tcp dport 8080 drop' "$WEB"; }
B_fix() { good_firewall; }

C_why="The 'ct state established' rule is gone. Clue: SYN reaches h2 and SYN/ACK comes back to the firewall, then dies there. Only the reply direction is blocked."
C_break() { firewall drop "$PING" "$WEB"; }
C_fix() { good_firewall; }

D_why="The chain policy is accept instead of drop. Clue: everything works, even too much: h2 can open connections to h1. A refused connection means the packet got through."
D_break() { firewall accept "$EST" "$PING" "$WEB"; }
D_fix() { good_firewall; }

E_why="A second table named edge drops port 8080 before the filter table runs. Clue: the filter table is perfect, but an accept in one chain does not cancel a drop in another. List the whole ruleset."
E_break() { on fw sh -c "echo 'table inet edge {
  chain early {
    type filter hook forward priority -10; policy accept;
    ip daddr 10.0.2.2 tcp dport 8080 drop
  }
}' | nft -f -"; }
E_fix() { on fw nft delete table inet edge; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
