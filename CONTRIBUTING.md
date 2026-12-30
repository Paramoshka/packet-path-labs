# Contributing / personal workflow

A useful pattern for extending a lab with Codex:

1. Deploy the existing baseline.
2. Capture the current control/data plane state.
3. Change one thing only.
4. Write the expected result before testing.
5. Save useful commands or captures in the lab README.

Keep lab directories self-contained whenever practical.

For new labs, include topology, prerequisites, a working baseline (or an explicit
intentional failure), expected observations, bounded diagnostic commands and
reset/persistence instructions. Keep data traffic off Docker's management eth0.

Every lab also has a "Predict first" section with hidden answers, and a `break.sh`
with at least three hidden faults. `break.sh` defines `healthy` (exactly what the
README promises) and, per fault, `X_why`, `X_break` and `X_fix`; the rest lives in
`scripts/fault-lib.sh`. Prefer faults that look alike but have different causes.
Run `make test-breaks LAB=...` after changing a lab or its faults: it proves that
every fault shows a symptom and every fix restores the lab.

Run `make check` before committing. Runtime checks should use a fresh lab and
record both positive and negative cases in `VALIDATION.md`; YAML validation
alone is not evidence that routing or service behavior works. Never reuse or
destroy another learner's running lab for tests.

Packet-path animations are generated artifacts: edit the lab's `animation.yml`,
run `make animations`, and commit the regenerated SVGs together with the
scenario. `make check` fails when committed SVGs are stale.

`MANIFEST.sha256` records repository source files except itself. Refresh it when
source files change; exclude ignored runtime directories and captures.
