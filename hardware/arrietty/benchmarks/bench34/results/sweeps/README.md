# Bench 34 depth sweeps

All sweeps ran with llama.cpp build 12900. The router was restored on build 12909 after the queue finished; build 12900 was then removed.

Method: llama-benchy used pp 512 and tg 128 with two runs below 64K depth and one run at or above 64K.
Corpus: Mendel JS, served locally; the queue used one llama-server at port 8890 and corpus server at 8089.

Rates are tokens/s. VRAM values are MiB. `pp/tg` gives prompt-processing and generation rates. Empty entries mean the config failed to load. Arguments omit `-m`; model is named by the config.

## ista-iq3s-q8-c131k

| Args | VRAM loaded | 4096 pp/tg | 32768 pp/tg | 65536 pp/tg | 130048 pp/tg | Failures |
|---|---:|---:|---:|---:|---:|---|
| `-c 131072 -ngl 999 --fit off --cache-ram 0 -ctk q8_0 -ctv q8_0` | 14416 | 1443.45/67.84 | 1120.68/62.27 | 893.13/55.48 | 632.77/44.95 | None |

## ista-iq3s-video

| Args | VRAM loaded | 4096 pp/tg | 32768 pp/tg | 65536 pp/tg | 130048 pp/tg | Failures |
|---|---:|---:|---:|---:|---:|---|
| `-c 131072 --cache-ram 0 -ub 32 -b 512 -ctk q4_0 -ctv q4_0 -fitt 64` | 12790 | 484.56/61.44 | 434.66/43.44 | 388.10/32.69 | 320.60/21.98 | None |

## ista-iq3s-f16-c131k

| Args | VRAM loaded | 4096 pp/tg | 32768 pp/tg | 65536 pp/tg | 130048 pp/tg | Failures |
|---|---:|---:|---:|---:|---:|---|
| `-c 131072 -ngl 999 --fit off --cache-ram 0` | — | — | — | — | — | LOAD FAILED; log has no diagnostic text |

## unsloth-q3kxl-q8-c131k

| Args | VRAM loaded | 4096 pp/tg | 32768 pp/tg | 65536 pp/tg | 130048 pp/tg | Failures |
|---|---:|---:|---:|---:|---:|---|
| `-c 131072 -ngl 999 --fit off --cache-ram 0 -ctk q8_0 -ctv q8_0` | — | — | — | — | — | LOAD FAILED: CUDA OOM allocating 2176 MiB |

## unsloth-q3kxl-video

| Args | VRAM loaded | 4096 pp/tg | 32768 pp/tg | 65536 pp/tg | 130048 pp/tg | Failures |
|---|---:|---:|---:|---:|---:|---|
| `-c 131072 --cache-ram 0 -ub 32 -b 512 -ctk q4_0 -ctv q4_0 -fitt 64` | 15474 | 531.95/51.82 | 473.53/38.49 | 419.43/29.92 | 338.26/20.53 | None |

## unsloth-q3kxl-q4-ub256

| Args | VRAM loaded | 4096 pp/tg | 32768 pp/tg | 65536 pp/tg | 130048 pp/tg | Failures |
|---|---:|---:|---:|---:|---:|---|
| `-c 131072 -ngl 999 --fit off --cache-ram 0 -ctk q4_0 -ctv q4_0 -b 512 -ub 256` | 15722 | 1442.19/51.59 | 1132.87/38.32 | 867.67/29.36 | 635.51/20.52 | None |

## unsloth-q3kxl-q8-ot23

| Args | VRAM loaded | 4096 pp/tg | 32768 pp/tg | 65536 pp/tg | 130048 pp/tg | Failures |
|---|---:|---:|---:|---:|---:|---|
| `-c 131072 -ngl 999 --fit off --cache-ram 0 -ctk q8_0 -ctv q8_0 -ot 'blk\\.23\\.ffn_.*exps.*=CPU'` | — | — | — | — | — | LOAD FAILED: CUDA OOM allocating 1044.57 MiB |

## ista-iq3s-q8-vsamp

| Args | VRAM loaded | 4096 pp/tg | 32768 pp/tg | 65536 pp/tg | 130048 pp/tg | Failures |
|---|---:|---:|---:|---:|---:|---|
| `-c 131072 -ngl 999 --fit off --cache-ram 0 -ctk q8_0 -ctv q8_0 --temp 1.0 --top-p 1.0 --top-k 0 --min-p 0.0` | 14400 | 1433.97/66.23 | 1123.17/58.50 | 885.69/50.83 | — | None |

## ista-iq3s-q8-dspark2

| Args | VRAM loaded | 4096 pp/tg | 32768 pp/tg | 65536 pp/tg | 130048 pp/tg | Failures |
|---|---:|---:|---:|---:|---:|---|
| `-c 131072 -ngl 999 --fit off --cache-ram 0 -ctk q8_0 -ctv q8_0 --temp 1.0 --top-p 1.0 --top-k 0 --min-p 0.0 -md dspark-Inkling-2-Mini-Q8_0.gguf -ngld 99 --spec-type draft-dspark --spec-draft-n-max 2 -ctkd q4_0 -ctvd q4_0` | 15797 | 1323.70/64.82 | 1061.58/57.76 | 879.69/39.73 | — | None |

## ista-iq3s-q8-dspark3

| Args | VRAM loaded | 4096 pp/tg | 32768 pp/tg | 65536 pp/tg | 130048 pp/tg | Failures |
|---|---:|---:|---:|---:|---:|---|
| `-c 131072 -ngl 999 --fit off --cache-ram 0 -ctk q8_0 -ctv q8_0 --temp 1.0 --top-p 1.0 --top-k 0 --min-p 0.0 -md dspark-Inkling-2-Mini-Q8_0.gguf -ngld 99 --spec-type draft-dspark --spec-draft-n-max 3 -ctkd q4_0 -ctvd q4_0` | 15646 | 1430.28/70.15 | 1110.82/58.21 | 881.71/42.74 | — | None |

## ista-iq3s-q8-ngram

| Args | VRAM loaded | 4096 pp/tg | 32768 pp/tg | 65536 pp/tg | 130048 pp/tg | Failures |
|---|---:|---:|---:|---:|---:|---|
| `-c 131072 -ngl 999 --fit off --cache-ram 0 -ctk q8_0 -ctv q8_0 --temp 1.0 --top-p 1.0 --top-k 0 --min-p 0.0 --spec-type ngram-mod` | 14238 | 1438.27/64.83 | 1120.01/89.99 | 875.40/51.79 | — | None |

Retries: none. No loaded config logged `SERVER DIED` or `CELL FAILED`. The two unsuccessful Unsloth Q8 configurations reported CUDA allocation failures; the F16 config's log was empty. No dry-run results are repeated here; see `../dry-run.md`.
