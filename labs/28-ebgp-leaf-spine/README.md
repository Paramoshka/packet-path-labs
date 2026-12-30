# Lab 28 — eBGP Leaf-Spine Underlay

Build a Clos-style IP fabric with two spines and four leaves using eBGP and redundant equal-cost paths.

## Topology

```text
        spine1     spine2
       / / | \   / | \ \
     leaf1 leaf2 leaf3 leaf4
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: leaf1 advertises its prefix to both spines, leaf3 learns two equal-cost paths, and two flows hash onto spine1 and spine2" src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. How many paths does leaf1 have to 10.3.0.0/24, and with what AS path?
2. spine1 fails. What do users notice?
3. Can traffic go leaf1, spine1, leaf2, spine2, leaf3?

<details>
<summary>Answers</summary>

1. Two, one through each spine. Both have `65000 65103`.
2. Almost nothing, just less bandwidth. Traffic goes through spine2.
3. No. Both spines are AS 65000, so spine2 refuses a route that already contains
   65000.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Inspect each leaf’s two eBGP sessions.
- Verify reachability between leaf-advertised /24 prefixes.
- Enable/inspect multipath and fail one spine link.

## Useful checks

- `docker exec clab-pp28-leaf1 vtysh -c "show bgp ipv4 unicast summary"`
- `docker exec clab-pp28-leaf1 vtysh -c "show bgp ipv4 unicast"`

## Break it

The lab works when leaf1 has two next hops for 10.3.0.0/24, and leaf3 has two
for 10.1.0.0/24.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
why a fabric with one lost path still looks healthy to users.
