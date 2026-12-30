# Lab 31 — TCP under loss and latency

Measure throughput and retransmissions instead of treating reachability as performance.
Prerequisites: labs 22 and 30.

## Topology

`h1 10.31.1.2 — r1 (.1 on each subnet) — h2 10.31.2.2`

h2 runs an iperf3 server. The baseline has no artificial impairment.

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: iperf3 data and ACKs cross r1; netem 50ms 1% loss on eth2 drops segment 4, dup ACKs trigger fast retransmit with cwnd halved, then recovery." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. You add 50 ms delay on eth2 of r1 only. How much does the ping time grow?
2. 1% of packets are lost. Do ten pings show it?
3. Is the same loss worse at 1 ms or at 100 ms round trip?

<details>
<summary>Answers</summary>

1. By about 50 ms, not 100. Only one direction is slower.
2. Usually not. TCP suffers long before ping looks bad.
3. At 100 ms. After each loss TCP slows down, and it speeds up again once per
   round trip.

</details>

## Experiments

1. Run `docker exec clab-pp31-h1 iperf3 -c 10.31.2.2 -t 10` and record throughput
   and retransmissions. Measure baseline RTT with ping.
2. On r1 run `tc qdisc replace dev eth2 root netem delay 50ms`.
   Repeat. This affects only packets leaving eth2: the added round-trip delay
   is approximately 50 ms, not 100 ms. Add the same on eth1 for both directions.
3. Replace eth2's qdisc with `tc qdisc replace dev eth2 root netem delay 50ms loss 1%`.
   Capture on r1 eth2 and compare TCP retransmissions, ACKs and transfer duration.
   Measurements vary; do not use an exact Mbps value as a pass criterion.
4. During a longer transfer inspect `ss -ti` on h1 for RTT, congestion window
   and retransmission information. Compare one flow with `iperf3 -P 4`.
5. On r1 delete the eth2 root qdisc (`tc qdisc del dev eth2 root`) and also
   eth1's if you added it. Verify latency and throughput return toward baseline.

## Acceptance

Provide a table of baseline / delay / delay+loss / restored results with RTT,
throughput and retransmissions. Explain why loss harms TCP even when ping replies.
Do not claim that four flows make the physical link four times faster.

Reference: [netem](https://www.man7.org/linux/man-pages/man8/tc-netem.8.html).

## Break it

The lab works when 50 quick pings to h2 without loss and below 10 ms, and iperf3
gets more than 50 Mbit/s.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

## Lifecycle

From this directory:

```sh
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

Run host-side `docker exec` commands as a user with Docker access. Commands
inside a node affect that container, not the host. New Linux nodes install
packages at deployment time; Internet access to Alpine repositories is required.
Runtime edits disappear on destroy/deploy. Save intentional changes in the
mounted source configs or topology and verify them with a fresh deployment.
