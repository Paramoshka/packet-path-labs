# Lab 01 — L2, ARP and ICMP

Observe the complete local-LAN packet path: ARP resolution first, then ICMP over Ethernet.

## Topology

```text
pc1 10.0.0.1/24 -------- 10.0.0.2/24 pc2
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: broadcast ARP request, unicast ARP reply, then ICMP echo request and reply between pc1 and pc2" src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. You flush the neighbor cache on pc1 and ping pc2. What is the first packet on
   the wire?
2. You ping again right away. Is there a new ARP request first?
3. You ping 10.0.0.9, which does not exist. Who produces the "Host Unreachable"
   message?

<details>
<summary>Answers</summary>

1. An ARP request to the broadcast MAC. pc1 knows the IP address but not the
   MAC.
2. No. The answer is still in the neighbor cache.
3. pc1 itself. Only its unanswered ARP requests are on the wire.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Flush the neighbor cache and capture `arp or icmp` on `eth1`.
- Match the ARP-learned MAC address with `ip link`.
- Compare management `eth0` with lab `eth1`.

## Useful checks

- `docker exec clab-pp01-pc1 ip neigh`
- `docker exec clab-pp01-pc1 ping -c 2 10.0.0.2`

## Break it

The lab works when pc1 and pc2 ping each other.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
why a missing ARP reply and a switched-off link look different on pc1.
