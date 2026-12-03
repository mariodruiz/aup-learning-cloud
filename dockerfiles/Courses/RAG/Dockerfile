# Copyright (C) 2026 Advanced Micro Devices, Inc. All rights reserved.
# SPDX-License-Identifier: MIT

ARG BASE_IMAGE=ghcr.io/amdresearch/auplc-base:latest
FROM ${BASE_IMAGE}

# pip as jovyan would install into ~/.local, which the user PVC masks.
USER root
SHELL ["/bin/bash", "-c"]

RUN apt-get update \
    && apt-get install -y --no-install-recommends software-properties-common \
    && add-apt-repository -y ppa:lemonade-team/stable \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
      lemonade-server \
      libvulkan1 \
      mesa-vulkan-drivers \
      vulkan-tools \
    && rm -rf /var/lib/apt/lists/*

# Keep the ROCm torch from the base image.
RUN python3 -c "from importlib.metadata import version; \
print('torch==' + version('torch')); \
print('torchvision==' + version('torchvision')); \
print('torchaudio==' + version('torchaudio'))" > /opt/torch-constraints.txt \
    && PIP_CONSTRAINT=/opt/torch-constraints.txt pip3 install --no-cache-dir \
      "openai==2.21" \
      langchain \
      "langchain-community==0.4.1" \
      "langchain-experimental==0.4.1" \
      langchain-text-splitters \
      langchain-openai \
      langchain-chroma \
      chromadb \
      faiss-cpu \
      pypdf \
      bs4 \
      huggingface_hub \
    && python3 -c \
      "import torch; assert torch.version.hip, 'RAG dependencies replaced ROCm torch'; print('RAG ROCm environment OK:', torch.__version__)"

# TokenTextSplitter in notebook 01 otherwise downloads this encoding at runtime.
ENV TIKTOKEN_CACHE_DIR=/opt/tiktoken-cache
RUN python3 -c "import tiktoken; tiktoken.get_encoding('gpt2')"

# Outside /home/jovyan, which the user PVC masks. The defaults raise llama.cpp's
# batch to 2048 because nomic must embed each input in a single batch.
ENV LEMONADE_CACHE=/opt/lemonade-cache/lemonade \
    LEMONADE_HF_HOME=/opt/lemonade-cache/huggingface \
    LEMONADE_DEFAULTS_PATH=/opt/lemonade-cache/defaults.json

COPY lemonade-defaults.json ${LEMONADE_DEFAULTS_PATH}

RUN install -d -o jovyan -g 100 \
      /opt/lemonade-cache "${LEMONADE_CACHE}" "${LEMONADE_HF_HOME}" \
    && runuser -u jovyan -- env HF_HOME="${LEMONADE_HF_HOME}" python3 - <<'PY'
from huggingface_hub import snapshot_download

models = {
    "unsloth/Qwen3.5-2B-GGUF": [
        "Qwen3.5-2B-UD-Q4_K_XL.gguf",
        "mmproj-F16.gguf",
    ],
    "nomic-ai/nomic-embed-text-v1-GGUF": [
        "nomic-embed-text-v1.Q4_K_S.gguf",
    ],
}
for repository, files in models.items():
    snapshot_download(repository, allow_patterns=files)
PY

# Render GID of hosts where /dev/kfd and /dev/dri are not world-accessible.
ARG HOST_RENDER_GID=992

RUN { getent group "${HOST_RENDER_GID}" >/dev/null \
      || groupadd --gid "${HOST_RENDER_GID}" hostrender; } \
    && usermod -aG "$(getent group "${HOST_RENDER_GID}" | cut -d: -f1)" jovyan

COPY --chmod=755 start-lemonade.sh start-rag.sh /usr/local/bin/
COPY --chown=jovyan:100 ./course_data /opt/workspace/RAG
RUN runuser -u jovyan -- curl -fsSL --create-dirs \
      -o /opt/workspace/RAG/data_cada/cada_proposal.pdf \
      https://ec.europa.eu/newsroom/dae/redirection/document/129111

ENV AUP_LEARNING_CLOUD=1 \
    AUP_LLM_BASE_URL=http://localhost:13305/api/v1 \
    AUP_LLM_API_KEY=lemonade \
    AUP_CHAT_MODEL=Qwen3.5-2B-GGUF \
    AUP_EMBED_MODEL=nomic-embed-text-v1-GGUF

USER jovyan
WORKDIR /opt/workspace/RAG

# An ENTRYPOINT, because KubeSpawner replaces CMD.
ENTRYPOINT ["/usr/local/bin/start-rag.sh"]
CMD ["/bin/bash", "/entrypoint.sh"]
