# Jarvis Foundation — Build Scripts

Phase 0 and Phase 1 of the foundation plan (Environment setup), as plain,
idempotent bash. Run these on **your own machine** — they install Ollama,
pull local models, and clone/install OpenJarvis. They do nothing useful
inside a disposable cloud sandbox.

## Layout

```
scripts/
├── lib/common.sh          shared logging + path helpers (sourced, not run directly)
├── phase0_bootstrap.sh    prerequisites + project layout + clone OpenJarvis
└── phase1_environment.sh  Ollama + models + OpenJarvis install + verification
```

Everything the build creates lives under `$JARVIS_HOME` (default `~/jarvis`):

```
~/jarvis/
├── OpenJarvis/   source checkout
├── logs/         phase1's run log + smoke-test output
├── state/        phase completion markers (phase0_bootstrap.done, ...)
└── configs/      the generated config.toml (also copied to ~/.openjarvis/config.toml)
```

## Run it

```bash
chmod +x scripts/phase0_bootstrap.sh scripts/phase1_environment.sh
./scripts/phase0_bootstrap.sh
./scripts/phase1_environment.sh
```

Override defaults via env vars if needed:

```bash
JARVIS_HOME=/custom/path ./scripts/phase0_bootstrap.sh
JARVIS_FAST_MODEL=llama3.2:3b JARVIS_SMART_MODEL=qwen2.5:14b ./scripts/phase1_environment.sh
```

## What "done" looks like

Phase 1 ends with:
- `jarvis doctor` passing
- a one-shot `jarvis ask "Reply with exactly: OK"` smoke test getting an answer back
- a config at `~/.openjarvis/config.toml` with `engine.default = "ollama"` and
  no API key field anywhere
- two local models pulled (a fast default + a larger one, not yet wired into
  routing — that's Phase 5)

Both scripts are safe to re-run: each step checks whether it's already done
before doing it again, and each phase writes a marker to `state/` so
Phase 1 refuses to run until Phase 0 has actually completed.

## Notes

- Model tags (`llama3.2:3b`, `qwen2.5:14b`) are defaults, not requirements —
  if either fails to pull on your machine's Ollama version, override the
  `JARVIS_FAST_MODEL` / `JARVIS_SMART_MODEL` env vars with ones that work.
- `jarvis ask` is used for the smoke test based on the OpenJarvis skills
  example in its README; if your checked-out version doesn't have that
  subcommand, fall back to running `jarvis chat` interactively and confirm
  by hand that it responds using the local model.
- Nothing here touches Phase 2 (persona/identity) onward — those come next.
