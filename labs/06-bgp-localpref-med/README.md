# Lab 06 — BGP Local Preference and MED

Compare two major BGP policy attributes. Local Preference is internal policy; MED is a hint from the neighboring AS.

## Topology

```text
up1(AS65100) --eBGP-- edge1(AS65000) ==iBGP== edge2(AS65000) --eBGP-- up2(AS65100)

up1 -> edge1: announces 203.0.113.0/24 with outbound MED 50
up2 -> edge2: announces 203.0.113.0/24 with outbound MED 200
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: MED 50 vs 200 for 203.0.113.0/24; LOCAL_PREF 200 on edge2 wins first, exit via up2; removing it lets MED 50 flip the exit to up1." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. up1 has the better MED (50 against 200). Which exit does edge1 use?
2. You remove the local preference policy on edge2. What happens on both edges?
3. Can up1 change your local preference?

<details>
<summary>Answers</summary>

1. up2. Local preference 200 is compared before MED.
2. Both use up1. Local preference is equal now, so MED decides, and the lower
   one wins.
3. No. It exists only inside your AS. MED is a hint from the neighbor, and you
   may ignore it.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Observe that Local Preference wins before MED in best-path selection.
- Remove the inbound Local Preference policy and compare MED 50 vs 200.
- Change attributes and use `show bgp ...` to explain every best-path decision.

## Useful checks

- `docker exec clab-pp06-edge1 vtysh -c "show bgp ipv4 unicast 203.0.113.0/24"`
- `docker exec clab-pp06-edge2 vtysh -c "show bgp ipv4 unicast 203.0.113.0/24"`

## Break it

The lab works when both edges send traffic for 203.0.113.0/24 out through up2,
and edge1 also has the backup path through up1.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 5 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
the order in which BGP compared the two paths.
