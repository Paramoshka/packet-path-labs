# Lab 39 — Troubleshooting exam

Diagnose a failing service without being told the faulty layer.
Prerequisites: labs 02, 20–23, 30 and 32.

## Topology and working baseline

Client `10.39.1.10` connects through r1 to server `10.39.2.10:8080` and DNS
`10.39.3.53`. r1 uses `.1` in each subnet. DNS serves `app.lab.test`.

Before injecting a fault, on client verify:

```sh
dig @10.39.3.53 app.lab.test
curl --max-time 5 --resolve app.lab.test:8080:10.39.2.10 http://app.lab.test:8080/
```

Expected: A record `10.39.2.10` and body `packet-path-labs`. `--resolve` deliberately
bypasses DNS to test the transport/application independently. For an end-to-end
DNS test, set client's `/etc/resolv.conf` to `nameserver 10.39.3.53` and use curl
without `--resolve` (inside the container only).

## Packet path

<details>
<summary>Animation. It gives answers away: make your predictions first.</summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="packet-path.dark.svg">
  <img alt="Animation: exam scenario C — ping works but r1's FORWARD rule drops the TCP/8080 SYN; evidence isolates the rule, deleting it restores SYN/ACK and 200 OK." src="packet-path.light.svg">
</picture>

</details>

## Predict first

Write down your answers before you run anything, then check them in the lab.

1. Ping to the server works, HTTP does not. What have you proved so far?
2. HTTP works by address and fails by name. Where do you look?
3. What is the difference between "refused" and a timeout?

<details>
<summary>Answers</summary>

1. Addresses, routes in both directions and the links are fine for ICMP. TCP,
   the port and the program are still open questions.
2. At DNS. The network path to the server is already proved.
3. "Refused" means a RST came back, so the machine was reached. A timeout means
   silence: something was lost, dropped or frozen.

</details>

## Exam

Run this on the host, from this directory. Do not read the script, the animation
or the instructor notes before you have an answer.

```sh
sh break.sh          # break something at random, without telling you what
sh break.sh check    # does it work again?
sh break.sh reveal   # spoiler: the cause and one way to fix it
```

There are 5 faults. They do not repeat within one deployment until you have seen
them all. The next one starts only after the previous one is fixed. For each:

1. State the symptom and at least two possible causes before changing anything.
2. Collect route/neighbor/socket/DNS evidence and captures at adjacent hops.
3. Identify the first point where observed behavior differs from expectation.
4. Apply the smallest repair; demonstrate DNS, direct HTTP and named HTTP.
5. Explain why another plausible diagnosis was wrong.

Each curl must have a timeout. Avoid broad firewall flushes or indiscriminate
route replacement; those can hide the cause rather than diagnose it.

## Acceptance

For each scenario record: symptom → hypothesis → distinguishing test → root
cause → repair → verification. Solve all five independently. Tutor guidance and
expected repairs are in [INSTRUCTOR.md](INSTRUCTOR.md); consult after attempting.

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
