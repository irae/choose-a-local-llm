# unsloth-q3kxl-video
model: /home/irae/.cache/huggingface/hub/models--unsloth--Inkling-2-Mini-GGUF/snapshots/8078d149286eec7193795413b9e0643da6d11fa1/Mainline_Support/Inkling-2-Mini-UD-Q3_K_XL.gguf_file
args: -c 131072 --cache-ram 0 -ub 32 -b 512 -ctk q4_0 -ctv q4_0 -fitt 64
vram_loaded_mib: 15474
| depth | pp t/s | tg t/s | vram after |
|---|---|---|---|
| 4096 | 531.95 | 51.82 | 15502 |
| 32768 | 473.53 | 38.49 | 15502 |
| 65536 | 419.43 | 29.92 | 15502 |
| 130048 | 338.26 | 20.53 | 15518 |
