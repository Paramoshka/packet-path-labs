# Lab 29 — EVPN over a Leaf-Spine Underlay

Combine a redundant eBGP underlay with VXLAN VTEPs and an EVPN overlay. The starter keeps the EVPN session leaf-to-leaf so the control plane is easy to inspect; convert it to spine route reflectors as the main extension.

## Topology

```text
          spine1      spine2
           /  \      /  \
         leaf1 ===== leaf2
          |   EVPN    |
         h1          h2
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animated packet path: eBGP underlay advertises VTEP loopbacks, EVPN type-3/2 routes cross spines, then VXLAN VNI 100 echo h1-h2 via both spines." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. Do the spines know the MAC of h1?
2. Which IP addresses are on the outside of a VXLAN packet?
3. spine1 fails. Does the EVPN session go down?

<details>
<summary>Answers</summary>

1. No. They only see packets between the two leaf loopbacks.
2. 10.255.0.1 and 10.255.0.2, the loopbacks of the leaves.
3. It should survive. The loopbacks are still reachable through spine2.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Verify leaf loopbacks are reachable through the eBGP underlay.
- Inspect the EVPN session and VNI 100 MAC routes.
- Extension: move EVPN control-plane peering to spine route reflectors.

## Useful checks

- `docker exec clab-pp29-leaf1 vtysh -c "show bgp ipv4 unicast summary"`
- `docker exec clab-pp29-leaf1 vtysh -c "show bgp l2vpn evpn"`
- `docker exec clab-pp29-leaf1 vtysh -c "show evpn vni"`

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
which layer was broken: underlay, EVPN session, or bridge.
