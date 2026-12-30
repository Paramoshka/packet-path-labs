#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp20 FAULTS="A B C D E" MARK=inside
healthy() { ping_ok inside 198.51.100.2; }
nat_rule() { on nat iptables -t nat "$1" POSTROUTING -o "$2" -s "$3" -j MASQUERADE; }

A_why="The MASQUERADE rule is tied to eth1 instead of eth2. Clue: packets reach outside with the private source 10.0.0.10, so the reply has nowhere to go."
A_break() { nat_rule -D eth2 10.0.0.0/24; nat_rule -A eth1 10.0.0.0/24; }
A_fix() { nat_rule -D eth1 10.0.0.0/24; nat_rule -A eth2 10.0.0.0/24; }

B_why="The nat router drops everything coming back from outside. Clue: the reply arrives on eth2 and never leaves on eth1, and a DROP counter grows."
B_break() { on nat iptables -I FORWARD 1 -i eth2 -o eth1 -j DROP; }
B_fix() { on nat iptables -D FORWARD -i eth2 -o eth1 -j DROP; }

C_why="The MASQUERADE rule matches 10.0.1.0/24, but the inside network is 10.0.0.0/24. Clue: the rule is there and its counter stays at zero."
C_break() { nat_rule -D eth2 10.0.0.0/24; nat_rule -A eth2 10.0.1.0/24; }
C_fix() { nat_rule -D eth2 10.0.1.0/24; nat_rule -A eth2 10.0.0.0/24; }

D_why="Forwarding is off on the nat router. Clue: packets come in on eth1 and nothing leaves on eth2."
D_break() { sysctl_on nat net.ipv4.ip_forward=0; }
D_fix() { sysctl_on nat net.ipv4.ip_forward=1; }

E_why="A new rule translates to 198.51.100.9, an address nobody has. Clue: outside asks by ARP who has .9 and gets no answer."
E_break() { on nat iptables -t nat -I POSTROUTING 1 -o eth2 -s 10.0.0.0/24 -j SNAT --to-source 198.51.100.9; }
E_fix() { on nat iptables -t nat -D POSTROUTING -o eth2 -s 10.0.0.0/24 -j SNAT --to-source 198.51.100.9; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
