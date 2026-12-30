# Lab 07 — BGP Communities

Tag routes with BGP communities and apply policy to the tags instead of hard-coding every prefix.

## Topology

```text
r1 AS65001 ---- r2 AS65002 ---- r3 AS65003
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: r1 tags prefixes 65001:100 and 65001:200; r2's EXPORT-BLUE sends only the blue tag to r3, so only 10.10.10.0/24 is reachable from r3." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. Which prefixes reach r3?
2. r1 adds a new prefix with the same tag. What do you change on r2?
3. Does a community change the route by itself?

<details>
<summary>Answers</summary>

1. Only 10.10.10.0/24, the one with tag `65001:100`.
2. Nothing. r2 looks at the tag, not at the prefix. That is the point of
   communities.
3. No. It is a label. Something happens only when a router has a policy that
   reads it.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- R1 tags two prefixes with different communities.
- R2 exports only the `65001:100` community toward R3.
- Change the community-list and watch policy scale independently of prefix count.

## Useful checks

- `docker exec clab-pp07-r2 vtysh -c "show bgp ipv4 unicast community"`
- `docker exec clab-pp07-r3 vtysh -c "show bgp ipv4 unicast"`

## Break it

The lab works when r3 has 10.10.10.0/24 and does not have 10.20.20.0/24.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
which router sets the tag, which one reads it, and how you checked both.
