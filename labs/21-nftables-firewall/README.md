# Lab 21 — nftables Firewall

Build a stateful forwarding firewall: ICMP is allowed, everything else is dropped unless it belongs to an established flow.

## Topology

```text
h1 -- fw[nftables] -- h2
```

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: ICMP passes the nftables firewall; a TCP SYN to 8080 hits policy drop; with the permit deleted, ct state established keeps the live flow passing." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. In the baseline you connect from h1 to port 8080. Do you get "refused" or a
   timeout?
2. You permit TCP/8080 from h1 to h2 only. Why do the replies get through?
3. You delete the permit while a connection is open. Does the connection stop?

<details>
<summary>Answers</summary>

1. A timeout. The firewall drops the SYN silently. "Refused" would mean the
   packet reached h2.
2. Because of the `ct state established` rule.
3. No. It is already established. Only new connections fail.

</details>

## Run

```bash
sudo containerlab deploy -t lab.clab.yml
sudo containerlab destroy -t lab.clab.yml
```

## Explore

- Inspect counters while pinging.
- Start a TCP listener and see the default drop policy.
- Add a TCP allow rule and compare state tracking on replies.

## Useful checks

- `docker exec clab-pp21-fw nft list ruleset`
- `docker exec clab-pp21-h1 ping -c 2 10.0.2.2`

## Connection tracking and rule order

1. Start a listener on h2 port 8080. Capture on both firewall interfaces while
   h1 connects: distinguish a dropped SYN from a refused connection (RST).
2. Insert a narrow TCP/8080 permit in the forward chain and establish a flow.
   On fw inspect `conntrack -L -p tcp` and `nft -a list ruleset`.
3. Delete the permit using its rule handle. Compare the existing connection
   with a new connection: the existing flow can still match `ct state established`.
4. Delete only that flow's conntrack entry, identifying protocol, source,
   destination and ports. Observe the next packets. Do not flush the entire
   host conntrack table: all commands here belong inside the fw container.
5. Add counters to the relevant rules and use a narrowly matched `meta nftrace
   set 1` rule plus `nft monitor trace` to explain the verdict for one connection.

Success: explain why changing an allow rule does not necessarily terminate
an existing connection, and prove which rule handles each direction.
Destroy/deploy resets rules and flow state.
Reference: [nftables tracing](https://wiki.nftables.org/wiki-nftables/index.php/Ruleset_debug/tracing).

## Break it

The lab works when h1 pings h2, h1 gets HTTP from 10.0.2.2:8080, and a new
connection from h2 to h1 is dropped (timeout, not "refused").

`break.sh` first starts a web server on h2 and loads a firewall that permits it.
The lab starts without both.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 5 faults. They do not repeat within one deployment until you have
seen them all. Say what you expect to see before each test.

You are done when you have found every fault without `reveal` and can explain
which rule handled each direction, with counters or a trace.
