# Lab 14 — VXLAN Basics

Stretch one L2 segment over an L3 underlay using two Linux VTEPs and VXLAN VNI 100.

## Topology

```text
h1 -- vtep1 ===== UDP/4789 ===== vtep2 -- h2
      192.0.2.1            192.0.2.2
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: an ICMP frame is encapsulated into UDP/4789 with VNI 100 at vtep1, decapsulated at vtep2, and the reply returns the same way" src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. Does h1 know that there is a tunnel?
2. How many bytes does VXLAN add to a packet?
3. The two sides use different VNIs. Do packets still arrive at the other VTEP?

<details>
<summary>Answers</summary>

1. No. It sees h2 as a neighbor on the same network and learns its real MAC.
2. 50 with IPv4: 20 IP, 8 UDP, 8 VXLAN and 14 for the inner Ethernet header. So
   1450 bytes fit into 1500.
3. Yes. They arrive and are dropped there, because no interface has this VNI.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Capture outer UDP/4789 and inner Ethernet/ARP/ICMP.
- Inspect VXLAN device details with `ip -d link`.
- Change VNI on one side and explain the failure.

## Useful checks

- `docker exec clab-pp14-vtep1 ip -d link show vxlan100`
- `docker exec clab-pp14-h1 ping -c 2 10.10.10.2`

## Break it

The lab works when h1 pings 10.10.10.2, also with 1400 bytes and DF (`ping -M do
-s 1400`).

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 5 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
how you decided whether the fault is inside or outside the tunnel.
