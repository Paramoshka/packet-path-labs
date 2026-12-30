# Lab 09 — OSPF Failure and Convergence

Break a redundant topology and watch OSPF remove the failed adjacency, flood new LSAs and install the alternate path.

## Topology

```text
r1 ---- r2
|        |
r4 ---- r3
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: the r1-r2 link fails; updated LSAs flood the ring, SPF reruns, and traffic to 3.3.3.3 converges onto the backup path r1-r4-r3." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. How many paths does r1 have to 3.3.3.3?
2. You cut r1-r2. How does r1 reach 2.2.2.2 now?
3. What takes longer to notice: a cut cable or a neighbor that silently stops
   answering?

<details>
<summary>Answers</summary>

1. Two equal ones, through r2 and through r4.
2. Through r4 and r3, the long way round.
3. The silent one. OSPF waits for the dead timer, 40 seconds by default.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Continuously ping across the square and shut one link.
- Capture OSPF on the surviving links during reconvergence.
- Measure failure detection and route installation time.

## Useful checks

- `docker exec clab-pp09-r1 vtysh -c "show ip ospf neighbor"`
- `docker exec clab-pp09-r1 vtysh -c "show ip route ospf"`

## Break it

The lab works when every router has two Full neighbors, and r1 reaches 3.3.3.3.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
why ping alone would have missed some of these faults.
