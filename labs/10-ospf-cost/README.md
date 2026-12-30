# Lab 10 — OSPF Cost

Influence SPF by changing interface cost instead of changing physical topology.

## Topology

```text
      r2
 10 /  \
r1        r4
 50 \  /
      r3
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: r1 reaches 4.4.4.4/32 via cost 10 through r2; raising eth1 cost to 60 floods a new LSA and flips the path to cost 50 via r3, then back." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. Which way does r1 go to 4.4.4.4, and why?
2. Does the cost on r1 change the way back from r4?
3. You set eth1 on r1 to 50. What happens?

<details>
<summary>Answers</summary>

1. Through r2. The first link costs 10 instead of 50, and the rest of both paths
   costs the same.
2. Not by itself. Each router adds the costs of outgoing interfaces, so the two
   directions can differ.
3. Both paths cost the same, so r1 uses both.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Confirm R1 prefers the low-cost upper path.
- Change the costs live and watch the route move.
- Make costs equal and observe ECMP.

## Useful checks

- `docker exec clab-pp10-r1 vtysh -c "show ip ospf interface"`
- `docker exec clab-pp10-r1 vtysh -c "show ip route 4.4.4.4/32"`

## Break it

The lab works when r1 reaches 4.4.4.4 only through r2.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
which costs you added up to predict the path.
