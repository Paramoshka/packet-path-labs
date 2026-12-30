# Lab 18 — iBGP + eBGP Together

Use OSPF as the internal reachability layer, iBGP between edge loopbacks, and eBGP toward two external ASes.

## Topology

```text
ISP1 -- edge1 -- core -- edge2 -- ISP2
          \____ iBGP ____/
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: OSPF brings up loopbacks, isp1's eBGP prefix reaches edge1, and edge1 re-advertises it to edge2 over iBGP with next-hop-self (1.1.1.1)" src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. What next hop does edge2 see for 203.0.113.0/24?
2. edge2 sends a packet to 203.0.113.1. Does it reach isp1?
3. Why does iBGP use loopbacks?

<details>
<summary>Answers</summary>

1. 1.1.1.1. edge1 puts itself there because of `next-hop-self`, and OSPF knows
   the way to it.
2. No. It goes through core, and core has no BGP and no route to this prefix.
   All routers on the path need the route, or you need a tunnel or MPLS.
3. A loopback does not go down with one link. The session lives as long as any
   path exists.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- See why iBGP peers are commonly built over loopbacks.
- Compare IGP next-hop reachability with BGP route selection.
- Remove `next-hop-self` and troubleshoot unreachable BGP next hops.

## Useful checks

- `docker exec clab-pp18-edge1 vtysh -c "show ip route ospf"`
- `docker exec clab-pp18-edge1 vtysh -c "show bgp ipv4 unicast"`

## Break it

The lab works when edge2 has a route to 203.0.113.0/24 and edge1 has a route to
100.64.0.0/24.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
why iBGP needs OSPF here.
