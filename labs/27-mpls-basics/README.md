# Lab 27 — MPLS Basics with LDP

Add an MPLS label-forwarding plane on top of an OSPF underlay and inspect LDP label bindings.

## Topology

```text
r1 ==== MPLS/LDP ==== r2 ==== MPLS/LDP ==== r3
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animated packet path: OSPF converges, LDP distributes labels, r1 pushes label 100, r2 pops it (PHP), and IPv4 echo reaches r3; reply mirrors it." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. r1 pings 3.3.3.3. Is there a label on the link between r2 and r3?
2. You switch off LDP. Does ping still work?
3. Who chooses the path, LDP or OSPF?

<details>
<summary>Answers</summary>

1. No. r2 removes it, because r3 is the last router and does not need it.
2. Yes, as plain IP. OSPF still provides the routes.
3. OSPF. LDP only gives labels to routes that already exist.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Ensure the host kernel has MPLS modules available.
- Inspect LDP neighbors and label bindings.
- Capture ethertype 0x8847 after labels are installed.

## Useful checks

- `docker exec clab-pp27-r2 vtysh -c "show mpls ldp neighbor"`
- `docker exec clab-pp27-r2 ip -f mpls route`

Note: this lab depends on MPLS support in the host kernel.

## Break it

The lab works when r1 pings 3.3.3.3, and the routes r1 to 3.3.3.3 and r3 to
1.1.1.1 both have an MPLS label.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
how you told a labeling problem from a routing problem.
