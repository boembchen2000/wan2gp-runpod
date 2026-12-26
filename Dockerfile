# RunPod image for Wan2GP / WanGP.
# Base already ships CUDA 12.8.1 + PyTorch 2.8.0+cu128 (Blackwell sm_120).
FROM runpod/pytorch:1.0.2-cu1281-torch280-ubuntu2404

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    HF_HUB_ENABLE_HF_TRANSFER=1 \
    PIP_BREAK_SYSTEM_PACKAGES=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1

# Keep the image lean: only the runtime packages Wan2GP and RunPod SSH need.
RUN apt-get update --yes && \
    apt-get install --yes --no-install-recommends \
        ffmpeg \
        git \
        curl \
        openssh-server \
        libgl1 \
    && if apt-cache show libglib2.0-0t64 >/dev/null 2>&1; then \
         apt-get install --yes --no-install-recommends libglib2.0-0t64; \
       else \
         apt-get install --yes --no-install-recommends libglib2.0-0; \
       fi \
    && rm -rf /var/lib/apt/lists/*

# /workspace is a RunPod volume mount at runtime and would hide baked-in files.
RUN git clone --depth 1 https://github.com/deepbeepmeep/Wan2GP.git /opt/Wan2GP

COPY scripts/filter_requirements.py /opt/filter_requirements.py

# Install Wan2GP deps without touching the base image CUDA/Blackwell PyTorch stack.
# Filter torch / torchvision / torchaudio / xformers, then pin the installed versions
# so transitive deps cannot downgrade or replace them.
RUN python3 /opt/filter_requirements.py /opt/Wan2GP/requirements.txt /tmp/wan2gp-requirements.txt && \
    python3 -c "import torch, torchvision, torchaudio; print('\n'.join(['torch==' + torch.__version__, 'torchvision==' + torchvision.__version__, 'torchaudio==' + torchaudio.__version__]))" > /tmp/torch-constraints.txt && \
    python3 -c "import torch; print('Preserving', torch.__version__, 'CUDA', torch.version.cuda)" && \
    python3 -m pip install --upgrade pip setuptools wheel && \
    python3 -m pip install -c /tmp/torch-constraints.txt -r /tmp/wan2gp-requirements.txt && \
    python3 -m pip install -c /tmp/torch-constraints.txt openai-whisper "huggingface_hub[hf_transfer]" hf_transfer && \
    python3 -c "import torch, torchvision, torchaudio; print('torch', torch.__version__, 'CUDA', torch.version.cuda); print('torchvision', torchvision.__version__); print('torchaudio', torchaudio.__version__); assert str(torch.version.cuda or '').startswith('12.8'), torch.version.cuda" && \
    rm -f /tmp/wan2gp-requirements.txt /tmp/torch-constraints.txt /opt/filter_requirements.py

COPY start.sh /opt/start.sh
RUN chmod +x /opt/start.sh

WORKDIR /opt/Wan2GP
EXPOSE 7860 22
CMD ["/opt/start.sh"]
