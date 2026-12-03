# Retrieval-Augmented Generation (RAG)

Complete the notebooks in order:

0. `00.chatbot-norag.ipynb`: a plain chatbot, and why it hallucinates
1. `01.rag-pipeline.ipynb`: a RAG pipeline that answers from the document
2. `02.rag-chunking.ipynb`: fixed, recursive, semantic and LLM chunking
3. `03.rag-prompts.ipynb`: prompt templates for RAG

The notebooks come from
[aup-ai-tutorials](https://github.com/AMDResearch/aup-ai-tutorials/tree/main/rag),
retargeted at policy makers. Instead of the Vitis HLS User Guide they work on
the European Commission's
[proposal for the Cloud and AI Development Act (CADA)](https://digital-strategy.ec.europa.eu/en/library/proposal-cloud-and-ai-development-act-cada),
COM(2026) 502, which the image ships in `data_cada/`:

- `01.rag-pipeline.ipynb` indexes the memorandum, recitals and articles
  (pages 1-73). It is the plain RAG half of upstream's
  `03.rag-pipeline-HyDE.ipynb`, without HyDE.
- `02.rag-chunking.ipynb` chunks the explanatory memorandum (pages 1-13).

The questions, the system prompt and the LLM-chunking prompt are rewritten for
this document. Unlike upstream, the notebooks have no setup step: the image
provides every package and the model server.

## Local model server

The notebooks use [Lemonade](https://lemonade-server.ai), which the container
starts in the background on `http://localhost:13305/api/v1`. It serves two
models, both downloaded into the image at build time:

| Role       | Model                      | Environment variable |
|------------|----------------------------|----------------------|
| Chat       | `Qwen3.5-2B-GGUF`          | `AUP_CHAT_MODEL`     |
| Embeddings | `nomic-embed-text-v1-GGUF` | `AUP_EMBED_MODEL`    |

The image also sets `AUP_LEARNING_CLOUD=1`, `AUP_LLM_BASE_URL` and
`AUP_LLM_API_KEY`.

Lemonade loads each model on its first request, so the first answer takes a
few extra seconds. If the server stopped, start it again from a terminal with
`start-lemonade.sh`; its log is `/tmp/lemond.log`.

----------
Copyright (C) 2026 Advanced Micro Devices, Inc. All rights reserved.

SPDX-License-Identifier: MIT
