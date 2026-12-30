# Lab 15 — VXLAN Bridge and FDB

Add multiple endpoints behind each VTEP and study MAC learning in the bridge FDB and VXLAN data plane.

## Topology

```text
h1a,h1b -- vtep1 ===== VXLAN ===== vtep2 -- h2a,h2b
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: unknown unicast floods local ports and the VNI 100 tunnel; once FDB entries are learned, frames are unicast between vtep1 and vtep2" src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. vtep1 does not know the destination MAC. Where does it send the frame?
2. Where does vtep1 show the MAC of h2a?
3. You flush the FDB. Does ping stop?

<details>
<summary>Answers</summary>

1. To every other local port and into the tunnel.
2. On `vxlan100`, with 192.0.2.2 as the remote end.
3. No. Frames are flooded once and the addresses are learned again.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Generate traffic between several MAC pairs.
- Inspect local and remote MAC entries with `bridge fdb show`.
- Flush the FDB and observe flood-and-learn behavior.

## Useful checks

- `docker exec clab-pp15-vtep1 bridge fdb show`
- `docker exec clab-pp15-vtep2 bridge fdb show`

## Break it

The lab works when h1a and h1b both ping 10.10.10.21 and 10.10.10.22.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
how the list of working and failing pairs told you where to look.
