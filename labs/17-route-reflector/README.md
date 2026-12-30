# Lab 17 — iBGP Route Reflector

Remove the iBGP full-mesh requirement by reflecting routes through one RR.

## Topology

```text
r1 \
     RR -- r2
    /
  r3
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: r1 sends an iBGP UPDATE for 1.1.1.1/32 to the route reflector, which reflects it to clients r2 and r3 with ORIGINATOR_ID and CLUSTER_LIST" src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. How many BGP sessions do these four routers need with the RR? How many in a
   full mesh?
2. What next hop does r1 see for 2.2.2.2/32?
3. You remove `route-reflector-client` for r1 only. What breaks?

<details>
<summary>Answers</summary>

1. Three with the RR, six in a full mesh.
2. 10.0.2.2, the address of r2. The RR passes the route on and does not change
   the next hop. So r1 needs a route to it.
3. Nothing here. The RR still passes routes between r1 and the clients. Two
   non-clients would no longer see each other.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Verify clients learn each other’s loopbacks without direct BGP sessions.
- Inspect ORIGINATOR_ID and CLUSTER_LIST attributes.
- Remove `route-reflector-client` and observe the iBGP split-horizon rule.

## Useful checks

- `docker exec clab-pp17-rr vtysh -c "show bgp ipv4 unicast summary"`
- `docker exec clab-pp17-r1 vtysh -c "show bgp ipv4 unicast"`

## Break it

The lab works when r1, r2 and r3 have the loopbacks of the other two in the
kernel routing table.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

There is no OSPF here. Static routes make the next hops reachable, because the
route reflector does not change them.

You are done when you have found every fault without `reveal` and can explain
the difference between "in the BGP table" and "in the routing table".
