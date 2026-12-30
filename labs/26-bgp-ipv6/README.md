# Lab 26 — BGP for IPv6

Use the IPv6 unicast address family and follow AS_PATH and next-hop behavior with IPv6 NLRI.

## Topology

```text
AS65001 r1 ==== AS65002 r2 ==== AS65003 r3
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animated packet path: eBGP OPENs over IPv6, MP-BGP UPDATEs carry 2001:db8:3::3/128 from AS 65003 to AS 65001, then ICMPv6 echo follows the route." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. What AS path does r1 see for 2001:db8:3::3/128?
2. The session runs over IPv6. Does it carry IPv6 routes automatically?
3. Does a plain ping from r1 to 2001:db8:3::3 work?

<details>
<summary>Answers</summary>

1. `65002 65003`, the same logic as in lab 04.
2. No. The neighbor must be activated in the IPv6 address family.
3. No. The source is 2001:db8:12::1, and r3 has no route to that network.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Inspect the IPv6 BGP table on R1.
- Capture TCP/179 over IPv6.
- Compare commands and attributes with Lab 04.

## Useful checks

- `docker exec clab-pp26-r1 vtysh -c "show bgp ipv6 unicast summary"`
- `docker exec clab-pp26-r1 vtysh -c "show bgp ipv6 unicast"`

## Break it

The lab works when `ping -6 -I 2001:db8:1::1 2001:db8:3::3` works on r1, and the
route goes through the lab.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
the difference between "the session runs over IPv6" and "the session carries
IPv6 routes".
