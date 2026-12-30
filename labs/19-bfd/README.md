# Lab 19 — BFD

Use Bidirectional Forwarding Detection to detect forwarding failure much faster than normal routing-protocol timers.

## Topology

```text
r1 AS65001 ===== BFD + eBGP ===== r2 AS65002
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: BFD probes every 100 ms; when the link fails, BFD declares Down in about 300 ms and eBGP tears down without waiting for the 180 s hold timer" src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. How fast does BFD notice a failure here? And BGP without it?
2. You switch off eth1 on r1. Does BGP on r1 need BFD to notice?
3. The AS number is wrong on one side. Does BFD go down because of that?

<details>
<summary>Answers</summary>

1. About 300 ms: three missed packets, 100 ms apart. BGP waits for its hold
   timer, 180 seconds by default.
2. No. The interface is down, so BGP on this side reacts at once. BFD helps when
   the link looks up but packets do not pass.
3. No, not by itself. BFD checks that packets pass, not that BGP is configured
   correctly.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Inspect BFD session state and negotiated timers.
- Shut one interface and measure BGP teardown time.
- Disable BFD and compare convergence.

## Useful checks

- `docker exec clab-pp19-r1 vtysh -c "show bfd peers"`
- `docker exec clab-pp19-r1 vtysh -c "show bgp summary"`

## Break it

The lab works when on r1 the BFD session is up and BGP with 10.0.12.2 is
Established.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
what a BFD session proves and what it does not.
