# Lab 11 — VLAN Basics

Use a Linux bridge with VLAN filtering to model access ports and inspect the forwarding database.

## Topology

```text
h1 -- access VLAN10 -- sw1 -- access VLAN10 -- h2
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: ARP and ICMP flow between h1 and h2 in VLAN 10; after h2's port moves to VLAN 20, h1's ARP gets no reply" src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. Does the frame have a VLAN tag on the cable between h1 and the switch?
2. You move h2 to VLAN 20 and keep its IP address. Does ping work?
3. Whose MAC does h1 learn for 10.10.10.12?

<details>
<summary>Answers</summary>

1. No. This is an access port. The VLAN exists only inside the switch.
2. No. The ARP request stays in VLAN 10 and never reaches h2.
3. The MAC of h2. A switch does not put its own address into frames.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Inspect bridge VLAN membership and FDB learning.
- Move h2 to VLAN20 and observe loss of connectivity.
- Add a tagged trunk in the next lab.

## Useful checks

- `docker exec clab-pp11-sw1 bridge vlan show`
- `docker exec clab-pp11-sw1 bridge fdb show`

## Break it

The lab works when h1 pings 10.10.10.12.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
the difference between PVID, tagged and untagged in your own words.
