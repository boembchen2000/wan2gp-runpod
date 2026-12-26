# Wan2GP auf RunPod

Fertiges Docker-Image für [Wan2GP](https://github.com/deepbeepmeep/Wan2GP) mit CUDA 12.8 und PyTorch 2.8 für aktuelle NVIDIA-GPUs (u. a. RTX PRO 5000, RTX 5090, RTX 4090, A6000).

**Image:** `ghcr.io/boembchen2000/wan2gp-runpod:latest`  
**HTTP-Port:** `7860` (Gradio-Oberfläche)  
**SSH-Port:** `22`

Das Image wird bei jedem Push auf `main` automatisch über GitHub Actions gebaut und nach GHCR geschoben.

## GHCR-Paket öffentlich machen

Nach dem ersten erfolgreichen Build das Paket in GitHub auf **Public** stellen, damit RunPod das Image ohne Registry-Token ziehen kann:

1. GitHub → Profil → **Packages** → `wan2gp-runpod`
2. **Package settings** → **Change visibility** → **Public**

## Nutzung in RunPod

1. Pod mit einer CUDA-12.8-fähigen GPU anlegen.
2. Als Container Image `ghcr.io/boembchen2000/wan2gp-runpod:latest` eintragen.
3. Volume bzw. Disk nach `/workspace` mounten (dort landen Checkpoints und Ausgaben).
4. HTTP-Port `7860` freigeben. Optional TCP-Port `22` für SSH.
5. Nach dem Start die Wan2GP-Oberfläche über die RunPod-HTTP-URL von Port `7860` öffnen.

Modellgewichte liegen unter `/workspace/Wan2GP_ckpts`, gerenderte Dateien unter `/workspace/Wan2GP_outputs`. Der Quellcode im Container ist zusätzlich über `/workspace/Wan2GP` erreichbar. Logs stehen in `/workspace/wan2gp.log`.
