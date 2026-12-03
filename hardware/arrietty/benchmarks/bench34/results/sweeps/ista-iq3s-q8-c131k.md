# ista-iq3s-q8-c131k
model: /home/irae/.cache/huggingface/hub/models--ISTA-DASLab--Inkling-2-Mini-GSQ-RCO-GGUF/snapshots/f0da1097633dd7c2f5733e4077cff861be122245/Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf
args: -c 131072 -ngl 999 --fit off --cache-ram 0 -ctk q8_0 -ctv q8_0
vram_loaded_mib: 14416
| depth | pp t/s | tg t/s | vram after |
|---|---|---|---|
| 4096 | 1443.45 | 67.84 | 14440 |
| 32768 | 1120.68 | 62.27 | 14408 |
| 65536 | 893.13 | 55.48 | 14408 |
| 130048 | 632.77 | 44.95 | 14408 |
