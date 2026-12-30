# Lab 35 — WireGuard site-to-site VPN

Connect two private LANs through an encrypted routed tunnel.
Prerequisites: labs 02, 20 and 22. Host kernel must support WireGuard; if interface
creation reports unsupported, load/install support on the lab host first.

## Topology and baseline

`h1 10.35.1.10 — gw1 — 198.51.100.0/30 — gw2 — h2 10.35.2.10`

Each gateway has wg0 with a fresh runtime key and tunnel address
`10.35.255.1/30` or `.2/30`. Peers are deliberately not configured yet:
WAN ping should work, cross-site ping should fail. Private keys stay in the
container; never commit them. Destroy/deploy generates new keys.

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: h1's ICMP ping is encrypted at gw1 into WireGuard UDP/51820, crosses the WAN, decrypted at gw2 to h2; the reply returns through the tunnel." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. The peers are configured, but you added no routes. Does h1 reach h2?
2. What do you see on the WAN link during a ping?
3. What is AllowedIPs for?

<details>
<summary>Answers</summary>

1. No. `wg set` does not add routes, so gw1 does not send the packets into wg0.
2. Only UDP port 51820 between the gateways. The inner addresses are not
   visible.
3. Two things. When sending, it picks the peer for a destination. When
   receiving, it limits which source addresses this peer may use.

</details>

## Experiments

1. Read only `/tmp/wg-public` on each gateway and exchange the public keys.
2. On gw1 configure the peer:
   `wg set wg0 peer <GW2_PUBLIC_KEY> endpoint 198.51.100.2:51820 allowed-ips 10.35.255.2/32,10.35.2.0/24`.
   On gw2 use gw1's key, endpoint `198.51.100.1:51820`, and allowed prefixes
   `10.35.255.1/32,10.35.1.0/24`.
3. On gw1 add `ip route add 10.35.2.0/24 dev wg0`; on gw2 add the reverse
   `10.35.1.0/24` route through wg0. `wg set` itself does not install routes.
4. Ping `10.35.2.10` from h1. Check `wg show` for handshake and byte counters.
   Capture gw1 eth2 and wg0: outer UDP/51820 versus inner private IP packets.
5. Remove the remote LAN from one peer's AllowedIPs while keeping the route.
   Predict and verify failure. Restore it. Explain peer selection and validation
   of decrypted source addresses, not just the routing table.
6. Try DF pings of different sizes across sites; relate tunnel MTU to overhead.

## Acceptance

Both LANs communicate without NAT. A capture on WAN shows encrypted transport;
a capture on wg0 shows inner packets. Explain why a handshake alone does not
prove correct routes or AllowedIPs.

Reference: [WireGuard routing](https://www.wireguard.com/netns/).

## Break it

The lab works when h1 pings 10.35.2.10 and h2 pings 10.35.1.10.

`break.sh` first finishes the tunnel (experiments 1-3).

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 5 faults. They do not repeat within one deployment until you have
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
