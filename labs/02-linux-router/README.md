# Lab 02 — Linux Router

Route packets between two subnets and watch L2 headers change while L3 source/destination stay constant.

## Topology

```text
pc1 -- 10.0.1.0/24 -- r1 -- 10.0.2.0/24 -- pc2
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: pc1 pings pc2 across router r1; each hop rewrites MACs and drops TTL by one while IPs stay fixed; with ip_forward off the packet dies at r1." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. pc1 sends a packet to 10.0.2.2. Whose MAC is the destination?
2. What does r1 change in the packet?
3. Forwarding is off on r1. Can pc1 still ping 10.0.1.1?

<details>
<summary>Answers</summary>

1. The MAC of r1 on eth1. The IP destination is pc2, but the next stop is the
   router.
2. Both MAC addresses, and TTL goes down by one. The IP addresses stay the same.
3. Yes. That packet is for r1 itself. Forwarding matters only for packets that
   pass through.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Disable `ip_forward`, remove routes, and rebuild connectivity one step at a time.
- Capture on both router interfaces and compare MAC addresses.
- Observe TTL decreasing by one at the router.

## Useful checks

- `docker exec clab-pp02-pc1 ip route get 10.0.2.2`
- `docker exec clab-pp02-pc1 ping -c 2 10.0.2.2`

## Break it

The lab works when pc1 pings 10.0.2.2 and pc2 pings 10.0.1.2.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 5 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
how to tell "the request did not arrive" from "the reply did not come back".
