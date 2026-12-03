# unsloth-q3kxl-q4-ub256
model: /home/irae/.cache/huggingface/hub/models--unsloth--Inkling-2-Mini-GGUF/snapshots/8078d149286eec7193795413b9e0643da6d11fa1/Mainline_Support/Inkling-2-Mini-UD-Q3_K_XL.gguf_file
args: -c 131072 -ngl 999 --fit off --cache-ram 0 -ctk q4_0 -ctv q4_0 -b 512 -ub 256
vram_loaded_mib: 15722
| depth | pp t/s | tg t/s | vram after |
|---|---|---|---|
| 4096 | 1442.19 | 51.59 | 15744 |
| 32768 | 1132.87 | 38.32 | 15744 |
| 65536 | 867.67 | 29.36 | 15744 |
| 130048 | 635.51 | 20.52 | 15744 |
