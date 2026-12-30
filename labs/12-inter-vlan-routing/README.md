# Lab 12 — Inter-VLAN Routing

Build a router-on-a-stick: two access VLANs share one tagged trunk to a router with 802.1Q subinterfaces.

## Topology

```text
h10(VLAN10) -- sw1 == trunk 10,20 == r1
h20(VLAN20) --/
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: an ICMP frame is tagged VLAN 10 on the trunk, routed from eth1.10 to eth1.20 on r1, re-tagged VLAN 20, and delivered untagged to h20" src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. How many times does one ping request cross the trunk?
2. VLAN 20 is missing on the trunk. Can h10 still ping 10.20.20.1?
3. What is the destination MAC when h10 sends to h20?

<details>
<summary>Answers</summary>

1. Twice. It goes to r1 with tag 10 and comes back with tag 20.
2. Yes. That address belongs to r1, and r1 is reached through VLAN 10.
3. The MAC of r1. h20 is in another network.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Capture tagged frames on the trunk and untagged frames on access ports.
- Inspect `eth1.10` and `eth1.20` on the router.
- Break one VLAN on the trunk and troubleshoot the resulting failure.

## Useful checks

- `docker exec clab-pp12-r1 ip -d link show`
- `docker exec clab-pp12-h10 ping -c 2 10.20.20.20`

## Break it

The lab works when h10 pings 10.20.20.20.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 5 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
on which of the cables you looked, and what each capture ruled out.
