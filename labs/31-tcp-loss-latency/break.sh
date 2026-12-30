#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp31 FAULTS="A B C D" MARK=h1
healthy() {
    _p=$(on h1 ping -q -c 50 -i 0.01 -W 1 10.31.2.2) || return 1
    echo "$_p" | grep -q ' 0% packet loss' || return 1
    echo "$_p" | awk -F/ '/^(rtt|round-trip)/ { ok = ($5 < 10) } END { exit !ok }' || return 1
    on h1 iperf3 -c 10.31.2.2 -t 2 -f k |
        awk '/receiver/ { for (i = 2; i <= NF; i++) if ($i == "Kbits/sec") ok = ($(i-1) > 50000) } END { exit !ok }'
}
clean() { on r1 tc qdisc del dev "$1" root; }

A_why="r1 delays everything leaving eth2 by 80 ms. Clue: no loss, but every ping is 80 ms slower and TCP needs longer to speed up."
A_break() { on r1 tc qdisc replace dev eth2 root netem delay 80ms; }
A_fix() { clean eth2; }

B_why="r1 loses 20% of the packets leaving eth1, which is the direction back to h1. Clue: requests all arrive at h2, some replies do not come back."
B_break() { on r1 tc qdisc replace dev eth1 root netem loss 20%; }
B_fix() { clean eth1; }

C_why="r1 limits eth2 to 1 Mbit/s. Clue: ping looks perfect because it is tiny, only a real transfer shows the limit."
C_break() { on r1 tc qdisc replace dev eth2 root tbf rate 1mbit burst 10kb latency 50ms; }
C_fix() { clean eth2; }

D_why="The iperf3 server on h2 is not running. Clue: ping is perfect and the connection is refused. This is the service, not the network."
D_break() { on h2 pkill -TERM iperf3; }
D_fix() { on h2 iperf3 -s -D; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
