# Lab 03 — FRR and OSPF

Build OSPF adjacencies, inspect the LSDB, and see routes installed from FRR into the Linux FIB.

## Topology

```text
r1 ---- r2 ---- r3
1.1.1.1  2.2.2.2  3.3.3.3
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: OSPF hellos and LSDB exchange between r1, r2, r3, then an ICMP ping to 3.3.3.3 following the SPF route via r2 and back." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. Are r1 and r3 OSPF neighbors?
2. The r1-r2 link goes down. Compare that with r2 freezing while the link stays
   up. Which one does r1 notice faster?
3. You turn off forwarding on r2. Do the OSPF neighbors go down?

<details>
<summary>Answers</summary>

1. No, they share no link. r1 still knows the routes of r3, because r2 passes
   the information on.
2. The link failure, at once. For a frozen r2 it waits for the dead timer, 40
   seconds by default.
3. No. OSPF packets are for r2 itself. Routes stay, traffic stops.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Inspect neighbor state transitions and protocol 89 traffic.
- Bounce a link and capture DD, LS-Request, LS-Update and LS-Ack.
- Compare `show ip route ospf` with Linux `ip route`.

## Useful checks

- `docker exec clab-pp03-r1 vtysh -c "show ip ospf neighbor"`
- `docker exec clab-pp03-r1 vtysh -c "show ip route ospf"`

## Break it

The lab works when r1 pings 3.3.3.3, and the route to it goes through the lab,
not through `eth0`.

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
why a correct routing table does not prove that packets arrive.
