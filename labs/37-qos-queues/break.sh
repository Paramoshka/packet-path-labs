#!/bin/sh
# SPOILERS BELOW. Run this file, do not read it: `sh break.sh`.
LAB=pp37 FAULTS="A B C D" MARK=h1
# Faults start from experiment 3: a 10 Mbit/s class with fq_codel on r1 eth2.
# shaper DEFAULT RATE QUEUE...: rebuild it from scratch
shaper() {
    _def=$1 _rate=$2; shift 2
    on r1 tc qdisc del dev eth2 root
    on r1 tc qdisc add dev eth2 root handle 1: htb default "$_def"
    on r1 tc class add dev eth2 parent 1: classid 1:10 htb rate "$_rate" ceil "$_rate"
    on r1 tc qdisc add dev eth2 parent 1:10 handle 10: "$@"
}
prepare() { shaper 10 10mbit fq_codel; }
# Under load: 5-12 Mbit/s of goodput and ping below 50 ms.
healthy() {
    _o=$(on h1 sh -c 'iperf3 -c 10.37.2.2 -t 6 -f k & sleep 2; ping -q -c 10 -i 0.3 -W 2 10.37.2.2; wait')
    echo "$_o" | awk -F/ '/^(rtt|round-trip)/ { ok = ($5 < 50) } END { exit !ok }' || return 1
    echo "$_o" | awk '/receiver/ { for (i = 2; i <= NF; i++) if ($i == "Kbits/sec") ok = ($(i-1) > 5000 && $(i-1) < 12000) } END { exit !ok }'
}

A_why="The queue is a long FIFO instead of fq_codel. Clue: the speed is right, but ping under load waits behind the whole transfer."
A_break() { shaper 10 10mbit pfifo limit 1000; }
A_fix() { prepare; }

B_why="The class is limited to 1 Mbit/s instead of 10. Clue: the queue type is right, the transfer is ten times too slow."
B_break() { shaper 10 1mbit fq_codel; }
B_fix() { prepare; }

C_why="The shaper is gone from eth2. Clue: ping is great and the transfer is far too fast. Nothing holds the 10 Mbit/s limit."
C_break() { on r1 tc qdisc del dev eth2 root; }
C_fix() { prepare; }

D_why="HTB sends unmarked traffic to class 20, which does not exist, so it is not limited. Clue: class 1:10 looks right, but its counters do not grow."
D_break() { shaper 20 10mbit fq_codel; }
D_fix() { prepare; }

. "$(dirname "$0")/../../scripts/fault-lib.sh"
