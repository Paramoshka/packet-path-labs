#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp04 FAULTS="A B C D E" MARK=r1
healthy() { reach r1 3.3.3.3 -I 1.1.1.1; }

A_why="r1 expects AS 65020 on the other side, but r2 is AS 65002. Clue: TCP connects, then a NOTIFICATION 'Bad Peer AS' closes the session."
A_break() { frr r1 'router bgp 65001' 'neighbor 10.0.12.2 remote-as 65020'; }
A_fix() { frr r1 'router bgp 65001' 'neighbor 10.0.12.2 remote-as 65002'; }

B_why="r3 no longer announces 3.3.3.3/32. Clue: both sessions are Established, but the prefix is already missing on r2."
B_break() { frr r3 'router bgp 65003' 'address-family ipv4 unicast' 'no network 3.3.3.3/32'; }
B_fix() { frr r3 'router bgp 65003' 'address-family ipv4 unicast' 'network 3.3.3.3/32'; }

C_why="r2 requires a policy on eBGP sessions again and has none, so it drops all routes. Clue: Established, but the summary on r2 says (Policy)."
C_break() { frr r2 'router bgp 65002' 'bgp ebgp-requires-policy'; on r2 vtysh -c 'clear bgp *'; }
C_fix() { frr r2 'router bgp 65002' 'no bgp ebgp-requires-policy'; on r2 vtysh -c 'clear bgp *'; }

D_why="r1 no longer announces 1.1.1.1/32. Clue: r1 has a route to 3.3.3.3 and requests arrive there, but r3 has no route back."
D_break() { frr r1 'router bgp 65001' 'address-family ipv4 unicast' 'no network 1.1.1.1/32'; }
D_fix() { frr r1 'router bgp 65001' 'address-family ipv4 unicast' 'network 1.1.1.1/32'; }

E_why="r2 shut the session to r3 by hand. Clue: the summary on r2 says Idle (Admin)."
E_break() { frr r2 'router bgp 65002' 'neighbor 10.0.23.2 shutdown'; }
E_fix() { frr r2 'router bgp 65002' 'no neighbor 10.0.23.2 shutdown'; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
