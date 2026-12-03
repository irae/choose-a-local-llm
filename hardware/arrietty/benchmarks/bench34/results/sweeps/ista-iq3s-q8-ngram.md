# ista-iq3s-q8-ngram
model: /home/irae/.cache/huggingface/hub/models--ISTA-DASLab--Inkling-2-Mini-GSQ-RCO-GGUF/snapshots/f0da1097633dd7c2f5733e4077cff861be122245/Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf
args: -c 131072 -ngl 999 --fit off --cache-ram 0 -ctk q8_0 -ctv q8_0 --temp 1.0 --top-p 1.0 --top-k 0 --min-p 0.0 --spec-type ngram-mod
vram_loaded_mib: 14238
| depth | pp t/s | tg t/s | vram after |
|---|---|---|---|
| 4096 | 1438.27 | 64.83 | 14262 |
| 32768 | 1120.01 | 89.99 | 14264 |
| 65536 | 875.40 | 51.79 | 14262 |
