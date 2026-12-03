# ista-iq3s-q8-dspark3
model: /home/irae/.cache/huggingface/hub/models--ISTA-DASLab--Inkling-2-Mini-GSQ-RCO-GGUF/snapshots/f0da1097633dd7c2f5733e4077cff861be122245/Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf
args: -c 131072 -ngl 999 --fit off --cache-ram 0 -ctk q8_0 -ctv q8_0 --temp 1.0 --top-p 1.0 --top-k 0 --min-p 0.0 -md /home/irae/.cache/huggingface/hub/models--ISTA-DASLab--Inkling-2-Mini-GSQ-RCO-GGUF/snapshots/f0da1097633dd7c2f5733e4077cff861be122245/dspark-Inkling-2-Mini-Q8_0.gguf -ngld 99 --spec-type draft-dspark --spec-draft-n-max 3 -ctkd q4_0 -ctvd q4_0
vram_loaded_mib: 15646
| depth | pp t/s | tg t/s | vram after |
|---|---|---|---|
| 4096 | 1430.28 | 70.15 | 15722 |
| 32768 | 1110.82 | 58.21 | 15724 |
| 65536 | 881.71 | 42.74 | 15724 |
