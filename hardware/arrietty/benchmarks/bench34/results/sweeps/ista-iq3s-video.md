# ista-iq3s-video
model: /home/irae/.cache/huggingface/hub/models--ISTA-DASLab--Inkling-2-Mini-GSQ-RCO-GGUF/snapshots/f0da1097633dd7c2f5733e4077cff861be122245/Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf
args: -c 131072 --cache-ram 0 -ub 32 -b 512 -ctk q4_0 -ctv q4_0 -fitt 64
vram_loaded_mib: 12790
| depth | pp t/s | tg t/s | vram after |
|---|---|---|---|
| 4096 | 484.56 | 61.44 | 12816 |
| 32768 | 434.66 | 43.44 | 12816 |
| 65536 | 388.10 | 32.69 | 12816 |
| 130048 | 320.60 | 21.98 | 12816 |
