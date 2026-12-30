# Lab 13 — VRF

Place two identical address spaces in separate Linux VRFs and see how independent routing tables remove the conflict.

## Topology

```text
blue 10.0.0.0/24 -- r1[VRF blue | VRF red] -- 10.0.0.0/24 red
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: r1 pings 10.0.0.2 from vrf-blue (table 100) and vrf-red (table 200), reaching two different hosts with the same IP; the tables stay isolated" src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. r1 has 10.0.0.1/24 on two interfaces. Is that a conflict?
2. On r1 you run a plain `ping 10.0.0.2` without a VRF. What happens?
3. Can blue reach red through r1?

<details>
<summary>Answers</summary>

1. No. Each interface belongs to its own VRF with its own table.
2. It uses the main table, which does not know this network. The packet goes to
   `eth0` or nowhere.
3. No. There is no route between the VRFs. For blue, 10.0.0.2 is its own address
   anyway.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Inspect routing table 100 and 200.
- Use `ip vrf exec` to generate traffic from a selected VRF.
- Try route leaking between the VRFs as an extension.

## Useful checks

- `docker exec clab-pp13-r1 ip vrf show`
- `docker exec clab-pp13-r1 ip route show table 100`
- `docker exec clab-pp13-r1 ip route show table 200`

## Break it

The lab works when on r1 `ping -I vrf-blue 10.0.0.2` and `ping -I vrf-red
10.0.0.2` both get an answer.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 3 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
how you proved which VRF was broken.
