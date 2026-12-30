#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp23 FAULTS="A B C D" MARK=h1
hop() { on h1 ping -c 2 -W 1 -t "$1" 10.0.2.2 2>&1 | grep -q "From $2"; }
healthy() { ping_ok h1 10.0.2.2 && hop 1 10.0.1.1 && hop 2 10.0.12.2; }

A_why="r2 has no route back to 10.0.1.0/24. Clue: hop 1 answers, everything after it is silent, although packets do reach h2."
A_break() { on r2 ip route del 10.0.1.0/24; }
A_fix() { on r2 ip route add 10.0.1.0/24 via 10.0.12.1; }

B_why="r2 is not allowed to send its own packets to h1, but it forwards normally. Clue: hop 2 shows stars and hop 3 answers. Stars in the middle do not mean the path is broken."
B_break() { on r2 ip rule add priority 50 iif lo to 10.0.1.2 blackhole; }
B_fix() { on r2 ip rule del priority 50; }

C_why="r2 sends packets for 10.0.2.2 back to r1, so they go round in a loop. Clue: traceroute shows r1 and r2 again and again."
C_break() { on r2 ip route add 10.0.2.2/32 via 10.0.12.1; }
C_fix() { on r2 ip route del 10.0.2.2/32; }

D_why="h2 has no route back to 10.0.1.0/24. Clue: both routers answer and only the last hop is silent."
D_break() { on h2 ip route del 10.0.1.0/24; }
D_fix() { on h2 ip route add 10.0.1.0/24 via 10.0.2.1; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
