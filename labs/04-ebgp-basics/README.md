# Lab 04 — eBGP Basics

Use three autonomous systems to study BGP policy and path propagation.

## Topology

```text
AS65001 r1 ---- AS65002 r2 ---- AS65003 r3
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: eBGP sessions over TCP/179 across AS 65001-65003; UPDATEs grow the AS_PATH at each hop, then ICMP follows the BGP route." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. What AS path does r1 see for 3.3.3.3/32?
2. r1 has a BGP route to 3.3.3.3. Does a plain `ping 3.3.3.3` work?
3. The session is Established. Does that mean routes are exchanged?

<details>
<summary>Answers</summary>

1. `65002 65003`. Each AS adds itself on the way out.
2. No. The packet leaves with source 10.0.12.1, and r3 has no route to that
   network. With `-I 1.1.1.1` it works, because r3 knows that prefix.
3. No. It only means the routers talk. Policy or a missing `network` line can
   still leave the table empty.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

The router configurations disable `bgp ebgp-requires-policy`. With FRR's
`traditional` defaults, eBGP sessions without explicit import and export
policies reach `Established`, but discard route advertisements and show
`(Policy)` in the summary. Explicit filtering is introduced in Lab 05.

## Explore

- Inspect BGP session establishment over TCP/179.
- Follow AS_PATH as a prefix crosses autonomous systems.
- Compare the BGP RIB with the Linux FIB.

To capture the session between `r2` and `r3`, run this on the host:

```bash
sudo ip netns exec clab-pp04-r2 \
  tshark -i eth2 -f "tcp port 179" -O bgp
```

In another terminal, reset that session:

```bash
docker exec clab-pp04-r2 vtysh -c "clear ip bgp 10.0.23.2"
```

Look for the NOTIFICATION that closes the old session, the TCP handshake,
BGP OPEN and KEEPALIVE messages, and the UPDATE exchange. Both peers may open
TCP connections simultaneously; BGP collision detection then closes one of
them. On `r2`, `eth1` captures the `r1`--`r2` link and `eth2` captures the
`r2`--`r3` link.

## Useful checks

- `docker exec clab-pp04-r1 vtysh -c "show bgp ipv4 unicast summary"`
- `docker exec clab-pp04-r1 vtysh -c "show bgp ipv4 unicast"`
- `docker exec clab-pp04-r1 vtysh -c "show ip route bgp"`
- `docker exec clab-pp04-r1 ip route`

## Break it

The lab works when `ping -I 1.1.1.1 3.3.3.3` works on r1, and the route goes
through the lab.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 5 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

`1.1.1.1` is also a real address on the Internet. If a lab route disappears,
ping may still get an answer through `eth0`. Check with `ip route get`.

You are done when you have found every fault without `reveal` and can explain
at least three reasons why a session is Established and a route is still
missing.
