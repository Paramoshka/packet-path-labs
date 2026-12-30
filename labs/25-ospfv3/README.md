# Lab 25 — OSPFv3

Run OSPFv3 for IPv6 and compare its interface-centric configuration and link-local neighbor behavior with OSPFv2.

## Topology

```text
r1 ==== IPv6 ==== r2 ==== IPv6 ==== r3
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animated packet path: OSPFv3 hellos and prefix LSAs flow r1-r2-r3, SPF installs routes, then an ICMPv6 echo and reply cross the area-0 path." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. Which address does r1 show for its neighbor r2?
2. What is the next hop in the route to 2001:db8:3::3?
3. Would OSPFv3 work if the r1-r2 link had no 2001:db8 addresses?

<details>
<summary>Answers</summary>

1. An fe80:: address. OSPFv3 neighbors talk over link-local addresses.
2. Also an fe80:: address, plus the interface.
3. Yes. The neighbors do not need them.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Inspect OSPFv3 neighbors and routes.
- Capture protocol 89 and note link-local source addresses.
- Compare the LSDB with Lab 03.

## Useful checks

- `docker exec clab-pp25-r1 vtysh -c "show ipv6 ospf6 neighbor"`
- `docker exec clab-pp25-r1 vtysh -c "show ipv6 route ospf6"`

## Break it

The lab works when r1 pings 2001:db8:3::3, and the route goes through the lab.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
what is the same as in lab 03 and what is not.
