# Irae's Local LLMs

This site documents how I choose my local LLMs. Manual testing is tedious and imprecise, so I designed my own method. [llama-benchy](https://github.com/eugr/llama-benchy) depth sweeps measure decode speed and usable context. [HumanEval+](https://irae.github.io/choose-a-local-llm/method/quality) checks single-turn code. My [agent coding challenge](https://irae.github.io/choose-a-local-llm/method/agent-coding) runs in the Pi harness on [a public codebase of mine](https://github.com/irae/mendel/tree/benchmark), so results are comparable, and the best model available at scoring time scores each run out of 100.

I test on my RTX 5060 Ti 16 GB desktop and M1 Max 32 GB laptop. AI agents run and coordinate the benchmarks. For privacy, I use the winners in my [Local LLM Sandbox](https://github.com/irae/home-lab/blob/master/local-llm-sandboxed/README.md) and other projects.

Measured decode speed at depth, real-memory context limits, HumanEval+ coding quality, and end-to-end coding agent scores across consumer hardware.

**Live site:** <https://irae.github.io/choose-a-local-llm/>

## Repository Layout

- `site/` — Published VitePress website (findings, per-machine picks, canonical model pages, auto-generated `/files/*` catalog, benchmarks, and public scientific method).
- `data/` — Single source of truth (`data/binaries.json`, `data/setups/*/models.json`) feeding all generated tables, file pages, and build-time compute stats.
- `docs/repo/` — Operator documentation for running benchmarks on your own hardware ([start here](./docs/repo/README.md)).
- `docs/agents/` — Internal agent guides and standing rules ([index](./docs/agents/README.md)).
- `hardware/` & `benchmarks/` — Raw benchmark run logs, router presets, and measurement scripts.

## Develop the Website Locally

```bash
npm install
npm run docs:tables
npm run dev
```

Verify before committing:

```bash
npm run verify
npm run docs:check
```
