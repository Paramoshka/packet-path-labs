# Lab 34 — Source policy routing and asymmetry

Choose an egress by source address and diagnose reverse-path filtering.
Prerequisites: labs 02 and 13.

## Topology

Client has `10.34.1.2/24` toward isp1 (`.1`) and `10.34.2.2/24` toward isp2 (`.1`).
Both ISPs connect to one server: isp1 uses `10.34.3.1/30` toward server
`10.34.3.2`, isp2 uses `10.34.4.1/30` toward server `10.34.4.2`. The server
owns `198.18.0.1/32` on loopback, reachable through either provider.
The main table initially sends that destination through isp1. No host default
route is modified. Reverse-path filtering starts disabled in these containers.

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: source rules route pings from 10.34.1.2 via isp1 and 10.34.2.2 via isp2; an asymmetric reply via isp2 fails strict rp_filter but passes loose mode." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. Before you add any rules: through which interface does `ping -I 10.34.2.2
   198.18.0.1` leave?
2. Strict rp_filter drops a reply on eth2. Do you still see it in tcpdump?
3. Two rules match the same packet. Which one is used?

<details>
<summary>Answers</summary>

1. Through eth1. A normal route looks only at the destination.
2. Yes. tcpdump sees the packet before the check drops it.
3. The one with the lower priority number, if its table has a route.

</details>

## Experiments

1. On client inspect `ip rule` and `ip route get 198.18.0.1`.
   Capture on both eth1/eth2 while pinging the destination.
2. Add table 101's connected route for `10.34.1.0/24 dev eth1` and a route for
   `198.18.0.1/32 via 10.34.1.1`. Do the equivalent in table 102 via eth2.
   Add rules with distinct priorities 101/102, selecting these tables for
   sources `10.34.1.2/32` and `10.34.2.2/32` respectively.
3. Compare `ip route get 198.18.0.1 from 10.34.1.2` and the `.2.2` source.
   Use `ping -I 10.34.1.2` and `ping -I 10.34.2.2` to prove both paths.
4. Remove the two source rules to return to the main-table baseline. On server
   replace the route to `10.34.1.0/24` with a route via `10.34.4.1 dev eth2`.
   Replies now travel server → isp2 → client eth2, while requests use client eth1.
5. On client set `net.ipv4.conf.eth2.rp_filter=1` with `sysctl -w`. Capture
   replies arriving on eth2 even though ping fails. Set it to 2 and repeat.
   Inspect both `conf.all.rp_filter` and the interface setting: Linux uses their max.

## Acceptance

Prove source-based choice with route lookup and capture. Explain why strict
reverse-path validation rejects the asymmetric reply and how loose validation
changes that check. Restore with destroy/deploy.

Reference: [Linux IP sysctls](https://docs.kernel.org/networking/ip-sysctl.html).

## Break it

The lab works when 10.34.1.2 reaches 198.18.0.1 through eth1, and 10.34.2.2
reaches it through eth2.

`break.sh` first builds the finished state of experiment 2.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 4 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

## Lifecycle

From this directory:

```sh
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

Run host-side `docker exec` commands as a user with Docker access. Commands
inside a node affect that container, not the host. New Linux nodes install
packages at deployment time; Internet access to Alpine repositories is required.
Runtime edits disappear on destroy/deploy. Save intentional changes in the
mounted source configs or topology and verify them with a fresh deployment.
