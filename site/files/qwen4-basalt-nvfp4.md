---
editLink: false
generated: true
---

# Qwen4-35B-A3B NVFP4 (jesdga, Basalt)

| Field | Value |
|---|---|
| Model | [Qwen4-35B-A3B](/models/qwen4-35b-a3b) |
| Quant | `NVFP4` |
| Publisher | jesdga |
| Server | `basalt` |
| Hugging Face Repo | [jesdga/Qwen4-35B-A3B-Basalt](https://huggingface.co/jesdga/Qwen4-35B-A3B-Basalt) |
| File | `Qwen4-35B-A3B-NVFP4.basalt` |
| Pinned Revision | `4fb875b2d5464e9e0db9071a43d78f9786720b03` |
| Tested On | [RTX 5060 Ti 16 GB](/setups/rtx-5060ti-16gb/) |

## Served configurations

| <span class="visually-hidden">Row variants</span> | Model / Config | Ctx | tok/s | Memory<br>(at max ctx) | HumanEval+ | Coding | Wall |
|---|---|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, basalt, jesdga, NVFP4, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" top /> | **482k** | <TokCell shallow="178.0" deep="91.2" cap="mem" top-shallow top-deep /> | **15.2 GB** | <ScoreCell value="0.951/0.890" sub="100% completion" top /> | <ScoreCell value="95" pill="mendel-blind" top /> | <span title="HumanEval+ 0h11 · Agent coding 0h35"><b>0h46</b></span> |
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" top /> | **482k** | <TokCell shallow="178.0" deep="91.2" cap="mem" top-shallow top-deep /> | **15.2 GB** | <ScoreCell value="0.939/0.878" sub="100% completion" top /> | <ScoreCell value="92" pill="mendel-blind" top /> | <span title="HumanEval+ 0h12 · Agent coding 0h24"><b>0h36</b></span> |

This pack has NVFP4 routed experts, int8 dense weights, an IQ4_NL n-gram table and both drafters. The download is `34,384,266,513` bytes (SHA-256 `09bc931b1a7b8e2544fcc2b9d8c567f72e778fd4b4cbad0d7c21f7a74e3d07c0`). Basalt's RAM expert tier takes most of the 32 GB host RAM, so its blind agent coding runs put the coding agent and the task's tests on a second machine. The decode figures are short probes under Basalt's default thinking cap. The [Basalt scout](/benchmarks/decode-speed#basalt) has the recall limit and the output-parity check.

## Serve presets


### Direct serve commands

RTX 5060 Ti 16 GB (int8 KV, dflash2/6):

```bash
# run from the Basalt v0.7.2 release folder, with its Python 3.12 .venv
./bin/basalt serve "$(hf download jesdga/Qwen4-35B-A3B-Basalt Qwen4-35B-A3B-NVFP4.basalt --revision 4fb875b2d5464e9e0db9071a43d78f9786720b03)" \
  --python .venv/bin/python --max-context 483328 --kv int8 --ple-io direct \
  --expert-cache auto --drafter dflash2 --spec 6 --max-running 1 --host 127.0.0.1 --port 8888
```

## HumanEval+ runs

| <span class="visually-hidden">Row variants</span> | config | think | budget | Scores | empties | forced | tok/s | wall |
|---|---|--:|--:|--:|--:|--:|--:|--:|
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, basalt, jesdga, NVFP4, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" /> | 8192 | 16384 | <ScoreCell value="0.963/0.902" sub="100% completion" top /> | none | 2/164 | <TokCell shallow="178.0" deep="91.2" /> | 0h12 |
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" /> | 8192 | 16384 | <ScoreCell value="0.957/0.896" sub="100% completion" top /> | none | 0/164 | <TokCell shallow="178.0" deep="91.2" /> | 0h10 |
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" /> | 8192 | 16384 | <ScoreCell value="0.957/0.890" sub="100% completion" top /> | none | 5/164 | <TokCell shallow="178.0" deep="91.2" /> | 0h14 |
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" /> | 8192 | 16384 | <ScoreCell value="0.951/0.890" sub="100% completion" /> | none | 2/164 | <TokCell shallow="178.0" deep="91.2" /> | 0h11 |
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" /> | 8192 | 16384 | <ScoreCell value="0.951/0.890" sub="100% completion" /> | none | 1/164 | <TokCell shallow="178.0" deep="91.2" /> | 0h10 |
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" offload="auto expert cache" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" /> | 8192 | 16384 | <ScoreCell value="0.939/0.878" sub="100% completion" /> | none | 3/164 | <TokCell shallow="178.0" deep="91.2" /> | 0h12 |

## Agent coding runs

Blind test:

| <span class="visually-hidden">Row variants</span> | config | prompt | window | score | completed | minutes | tokens | peak ctx | compactions | tool calls | commits | loop |
|---|---|---|--:|--:|---|--:|--:|--:|--:|--:|--:|---|
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" label="Qwen4-35B-A3B, RTX 5060 Ti 16 GB, basalt, jesdga, NVFP4, int8 KV" toggle /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 468k | **95** | 8/8/done | 35.4 | 18,401k | 175k | 0 | 246 | 18 |  |
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 468k | **94.5** | 8/8/done | 23.4 | 19,238k | 174k | 0 | 236 | 19 |  |
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 468k | **92** | 8/8/done | 23.7 | 14,637k | 191k | 0 | 191 | 18 |  |
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 468k | **89.5** | 8/8/done | 26.7 | 17,250k | 191k | 0 | 218 | 18 |  |
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" kv="int8" effort="high" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 468k | **85.5** | 8/8/done | 22.8 | 10,819k | 147k | 0 | 187 | 17 |  |
| <TableDisclosure group="1" class="dc-e-basalt dc-t-0" /> | <ModelSpec base="Qwen4-35B-A3B" quant="NVFP4" server="basalt" publisher="jesdga" repo="jesdga/Qwen4-35B-A3B-Basalt" drafter="dflash2/6" kv="int8" effort="xhigh" hardware="rtx-5060ti-16gb" page="/files/qwen4-basalt-nvfp4" model-page="/models/qwen4-35b-a3b" /> | blind-v1.2 | 468k | **84** | 8/8/done | 16.7 | 11,190k | 123k | 0 | 194 | 17 |  |
