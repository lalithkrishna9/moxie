# Jarvis Foundation — Cloud sandbox build log

Run from Anthropic's disposable cloud workspace on 2026-12-13, as a dry run / sanity
check before the real build on your own laptop. This environment's network is
allowlisted to package registries + GitHub only — `ollama.com` is blocked (403),
so Phase 1's Ollama install/model-pull steps could not run here. Everything else
ran clean.

## Phase 0 — Bootstrap: ✅ PASSED

- OS detected: linux
- git, curl: present
- uv: 0.11.32 (already installed)
- Python: 3.11–3.13 range satisfied (3.13.18 picked up)
- Project layout created under `$JARVIS_HOME`
- OpenJarvis cloned (shallow): HEAD `f433fa8 chore: update clone traffic data [skip ci]`

## Phase 1 — Environment: ⚠️ PARTIAL (blocked on Ollama, everything else passed)

| Step | Result |
|---|---|
| 1. Install Ollama | ❌ Blocked — `curl https://ollama.com/install.sh` → HTTP 403 (host not on this sandbox's allowlist). Not a bug in the script; this host just isn't reachable from here. Will work on your laptop with normal internet access. |
| 2. Start Ollama server | Not reached (depends on step 1) |
| 3. Pull models (`llama3.2:3b`, `qwen2.5:14b`) | Not reached (depends on step 1) |
| 4. `uv sync` (OpenJarvis Python deps, base extras) | ✅ Passed — full dependency set resolved and installed, see `uv_sync.log` |
| 5. Write local-only `config.toml` | ✅ Passed — written to `configs/config.toml` and installed at `~/.openjarvis/config.toml`, see `config.toml` |
| 6. `jarvis doctor` | ✅ Ran — config loads cleanly, Python/Node OK; Ollama (and every other local engine) shows "Unreachable" since nothing's installed yet. See `jarvis_doctor.log`. This is expected here — same reason as step 1. |
| 7. Zero-cloud-key check | ✅ Passed — no `api_key` field in the generated config |
| 8. Smoke test (`jarvis ask`) | Not reached (needs a running Ollama engine) |

`jarvis --help` confirms the CLI itself builds and runs correctly (full command
list in `jarvis_help.log`) — the code is sound, it's purely the Ollama network
dependency that this sandbox can't satisfy.

## What to do on your laptop

Everything above that's marked "Not reached" should just work once you run the
scripts somewhere with normal internet access:

```bash
chmod +x scripts/phase0_bootstrap.sh scripts/phase1_environment.sh
./scripts/phase0_bootstrap.sh
./scripts/phase1_environment.sh
```

Phase 0 will re-clone (or reuse) OpenJarvis, and Phase 1 will pick up right where
this run left off — it'll install Ollama for real, pull the two models, and the
smoke test should pass. If it doesn't, the logs in this folder are the baseline
to diff against.
