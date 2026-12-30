#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp34 FAULTS="A B C D" MARK=client
# Faults start from the finished state of experiment 2: two tables, two rules.
rule() { on client ip rule add priority "$1" from "$2" lookup "$1"; }
prepare() {
    on client ip route replace 10.34.1.0/24 dev eth1 table 101
    on client ip route replace 198.18.0.1/32 via 10.34.1.1 dev eth1 table 101
    on client ip route replace 10.34.2.0/24 dev eth2 table 102
    on client ip route replace 198.18.0.1/32 via 10.34.2.1 dev eth2 table 102
    on client ip rule del priority 101; rule 101 10.34.1.2/32
    on client ip rule del priority 102; rule 102 10.34.2.2/32
    on server ip route replace 10.34.1.0/24 via 10.34.3.1 dev eth1
    sysctl_on client net.ipv4.conf.eth2.rp_filter=0
}
exit_of() { on client ip route get 198.18.0.1 from "$1" | grep -q "dev $2"; }
healthy() {
    exit_of 10.34.1.2 eth1 && exit_of 10.34.2.2 eth2 &&
    ping_ok client -I 10.34.1.2 198.18.0.1 && ping_ok client -I 10.34.2.2 198.18.0.1
}

A_why="The rule for source 10.34.2.2 is gone. Clue: ping works, but it leaves through isp1. A working ping does not prove the right path."
A_break() { on client ip rule del priority 102; }
A_fix() { rule 102 10.34.2.2/32; }

B_why="Table 102 points to isp1. Clue: the rule is right and picks table 102, the route inside the table is wrong."
B_break() { on client ip route replace 198.18.0.1/32 via 10.34.1.1 dev eth1 table 102; }
B_fix() { on client ip route replace 198.18.0.1/32 via 10.34.2.1 dev eth2 table 102; }

C_why="The server answers 10.34.1.2 through isp2, and the client has strict rp_filter on eth2. Clue: replies are visible in the capture on eth2, but ping never gets them."
C_break() { on server ip route replace 10.34.1.0/24 via 10.34.4.1 dev eth2; sysctl_on client net.ipv4.conf.eth2.rp_filter=1; }
C_fix() { on server ip route replace 10.34.1.0/24 via 10.34.3.1 dev eth1; sysctl_on client net.ipv4.conf.eth2.rp_filter=0; }

D_why="A rule with priority 100 sends everything to the main table first. Clue: rules 101 and 102 are correct but never reached, because lower numbers go first."
D_break() { on client ip rule add priority 100 from all lookup main; }
D_fix() { on client ip rule del priority 100; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
