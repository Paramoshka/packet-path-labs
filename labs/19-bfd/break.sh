#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp19 FAULTS="A B C D" MARK=r1
healthy() {
    on r1 vtysh -c 'show bfd peers' | grep -qi 'status: up' &&
    on r1 vtysh -c 'show bgp neighbors 10.0.12.2' | grep -q 'BGP state = Established'
}

A_why="r2 no longer uses BFD with r1. Clue: BGP may stay up, but r1 sends BFD packets and hears nothing back."
A_break() { frr r2 'router bgp 65002' 'no neighbor 10.0.12.1 bfd'; }
A_fix() { frr r2 'router bgp 65002' 'neighbor 10.0.12.1 bfd profile fast'; }

B_why="The BFD profile on r2 is shut down. Clue: r2 says so itself in 'show bfd peers', this is not a link failure."
B_break() { frr r2 'bfd' 'profile fast' 'shutdown'; }
B_fix() { frr r2 'bfd' 'profile fast' 'no shutdown'; }

C_why="r1 expects AS 65020, but r2 is AS 65002. Clue: the link and ping are fine. BFD checks the path, not the BGP settings."
C_break() { frr r1 'router bgp 65001' 'neighbor 10.0.12.2 remote-as 65020'; }
C_fix() { frr r1 'router bgp 65001' 'neighbor 10.0.12.2 remote-as 65002'; }

D_why="eth1 on r1 is down. Clue: BFD and BGP failed together, so look at what they share."
D_break() { on r1 ip link set eth1 down; }
D_fix() { on r1 ip link set eth1 up; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
