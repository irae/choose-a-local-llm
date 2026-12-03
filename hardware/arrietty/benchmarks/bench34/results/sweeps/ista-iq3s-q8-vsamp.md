# ista-iq3s-q8-vsamp
model: /home/irae/.cache/huggingface/hub/models--ISTA-DASLab--Inkling-2-Mini-GSQ-RCO-GGUF/snapshots/f0da1097633dd7c2f5733e4077cff861be122245/Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf
args: -c 131072 -ngl 999 --fit off --cache-ram 0 -ctk q8_0 -ctv q8_0 --temp 1.0 --top-p 1.0 --top-k 0 --min-p 0.0
vram_loaded_mib: 14400
| depth | pp t/s | tg t/s | vram after |
|---|---|---|---|
| 4096 | 1433.97 | 66.23 | 14424 |
| 32768 | 1123.17 | 58.50 | 14424 |
| 65536 | 885.69 | 50.83 | 14451 |
