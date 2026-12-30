# Lab 16 — BGP EVPN + VXLAN

Replace static VXLAN flood-and-learn control with BGP EVPN MAC/IP route exchange.

## Topology

```text
h1 -- leaf1 ===== BGP EVPN / VXLAN ===== leaf2 -- h2
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: EVPN type-3 and type-2 routes exchange VNI 100 and MAC/IP over iBGP, then ICMP crosses between leaf1 and leaf2 encapsulated in VXLAN" src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. Nobody has sent a ping yet. Does leaf1 already know leaf2 as a tunnel end?
2. How does leaf1 learn the MAC of h2?
3. The BGP session is lost. Does the traffic survive?

<details>
<summary>Answers</summary>

1. Yes. The EVPN type-3 route says it.
2. From a BGP type-2 route, not from traffic. That is what `nolearning` is for.
3. Not for long. When BGP drops the session, leaf1 removes the addresses it
   learned from it.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Inspect EVPN route types and VNI state.
- Compare bridge FDB entries before and after traffic.
- Capture BGP control-plane traffic and VXLAN data-plane traffic separately.

## Useful checks

- `docker exec clab-pp16-leaf1 vtysh -c "show bgp l2vpn evpn"`
- `docker exec clab-pp16-leaf1 vtysh -c "show evpn vni"`

## Break it

The lab works when h1 pings 10.10.10.22.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
what you checked in which order: underlay, BGP, VNI, bridge.
