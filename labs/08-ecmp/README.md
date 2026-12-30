# Lab 08 — ECMP

Create equal-cost paths and inspect multiple next hops in both FRR and the Linux kernel.

## Topology

```text
      r2
     /  \
r1        r4
     \  /
      r3
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: OSPF gives r1 two equal-cost paths to 4.4.4.4/32; flow 1 hashes via r2, flow 2 via r3, keeping both links active." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. You run one ping from r1 to 4.4.4.4. Does it use both links?
2. You raise the cost of one link on r1 by 1. What happens?
3. r3 fails. Does r1 lose 4.4.4.4?

<details>
<summary>Answers</summary>

1. No. All packets with the same addresses take the same path. Different flows
   can take different paths.
2. Only one path stays. The costs must be exactly equal.
3. No. Traffic continues through r2 as soon as r1 notices.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Verify two equal-cost next hops from R1 to R4.
- Inspect `ip nexthop` / `nhid` objects.
- Generate multiple flows and observe hash-based path selection.

## Useful checks

- `docker exec clab-pp08-r1 vtysh -c "show ip route 4.4.4.4/32"`
- `docker exec clab-pp08-r1 ip route show 4.4.4.4`

## Break it

The lab works when r1 has two next hops for 4.4.4.4, and both of them really
deliver packets.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
why some connections can fail while others work.
