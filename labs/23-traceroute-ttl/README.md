# Lab 23 — ICMP TTL and Traceroute

Demystify traceroute by forcing packets to expire one hop at a time and observing ICMP Time Exceeded replies.

## Topology

```text
h1 -- r1 -- r2 -- h2
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: probes with TTL 1, 2 and 3 expire at r1, r2 and reach h2; ICMP time-exceeded replies reveal each traceroute hop, then an echo reply ends the walk." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. h1 sends a packet with TTL 1. Who answers, and from which address?
2. Hop 2 shows stars and hop 3 answers. Is the path broken?
3. r2 forwards packets but has no route back to h1. What does traceroute show?

<details>
<summary>Answers</summary>

1. r1, from 10.0.1.1, the interface where the packet came in.
2. No. r2 forwards, it just does not answer you.
3. Hop 1 answers, then only stars. The packets do arrive, the answers do not
   come back.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Run traceroute and capture ICMP on each router.
- Send pings with TTL 1, 2 and 3.
- Explain exactly which device generates each Time Exceeded message.

## Useful checks

- `docker exec clab-pp23-h1 traceroute -n 10.0.2.2`
- `docker exec clab-pp23-h1 ping -t 1 -c 1 10.0.2.2`

## Break it

The lab works when h1 pings 10.0.2.2, hop 1 is 10.0.1.1 and hop 2 is 10.0.12.2.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
why stars in a traceroute can be harmless, and when they are not.
