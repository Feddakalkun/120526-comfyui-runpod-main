# Fedda-runpod-main

Samlet RunPod-base for ComfyUI i `H:\07-feddafront-v7`.

Målet med denne mappa er å slutte å lage helt nye oppsett fra bunnen hver gang. Denne basen er laget for å:

- bruke den stabile CUDA 12.4 / PyTorch cu124-linja som har vært tryggest i RunPod-oppsettene her
- bake workflows direkte inn i `user/default/workflows`
- la oss legge til én workflow om gangen
- la oss holde custom nodes i en enkel manifest-fil i stedet for å hardkode alt i hvert repo

## Hvordan denne basen brukes

1. Legg workflow-JSON-fila du vil støtte i [workflows](H:/07-feddafront-v7/Fedda-runpod-main/workflows)
2. Les workflowen og finn hvilke custom nodes den faktisk bruker
3. Legg bare de nødvendige repoene inn i [custom_nodes.txt](H:/07-feddafront-v7/Fedda-runpod-main/custom_nodes.txt)
4. Bygg/push image
5. Test i RunPod
6. Gjenta for neste workflow

## Struktur

- [Dockerfile](H:/07-feddafront-v7/Fedda-runpod-main/Dockerfile): generisk RunPod-image med ComfyUI
- [runpod_start.sh](H:/07-feddafront-v7/Fedda-runpod-main/runpod_start.sh): binder `/workspace` inn i ComfyUI og seed-er baked workflows
- [install_nodes.sh](H:/07-feddafront-v7/Fedda-runpod-main/install_nodes.sh): leser custom node-manifest og kloner bare det vi trenger
- [install_models.sh](H:/07-feddafront-v7/Fedda-runpod-main/install_models.sh): leser modell-manifest og laster ned filer til `/workspace` før ComfyUI starter
- [custom_nodes.txt](H:/07-feddafront-v7/Fedda-runpod-main/custom_nodes.txt): repo-url, mappenavn og valgfri commit pin
- [models.txt](H:/07-feddafront-v7/Fedda-runpod-main/models.txt): modell-manifest for full auto-nedlasting ved første oppstart
- [workflows](H:/07-feddafront-v7/Fedda-runpod-main/workflows): workflow-filer som skal bake-es inn i imaget
- [styles.csv](H:/07-feddafront-v7/Fedda-runpod-main/styles.csv): minimal fallback for workflows som bruker style-loader

## Modellmapper i podden

Ved oppstart kobles disse inn mot `/workspace/models`:

- `checkpoints`
- `clip`
- `clip_vision`
- `controlnet`
- `detection`
- `diffusion_models`
- `embeddings`
- `loras`
- `style_models`
- `text_encoders`
- `unet`
- `unet_gguf`
- `upscale_models`
- `vae`
- `vae_approx`

Dette dekker Wan, LTX, GGUF-baserte WanVideo-oppsett og de fleste video-workflows vi har jobbet med.

## RunPod-standard for denne basen

- HTTP port: `8188`
- Volume mount path: `/workspace`
- Start command: tom

Valgfrie env vars:

- `COMFY_PORT=8188`
- `COMFY_LISTEN=0.0.0.0`
- `FORCE_WORKFLOW_SYNC=1`
- `FORCE_MODEL_SYNC=1`
- `SKIP_MODEL_SYNC=1`
- `COMFY_EXTRA_ARGS=--disable-cuda-malloc`

## Nåværende workflow-sett

Det som ligger inne akkurat nå:

- `WAN 21 STEADY DANCER.json`
- `WAN22 FLF LONG.json`

Manifestene i [custom_nodes.txt](H:/07-feddafront-v7/Fedda-runpod-main/custom_nodes.txt) og [models.txt](H:/07-feddafront-v7/Fedda-runpod-main/models.txt) er strammet til unionen av disse to workflowene.

## Full auto

Ved første oppstart gjør basen nå tre ting automatisk:

- installerer custom nodes fra [custom_nodes.txt](H:/07-feddafront-v7/Fedda-runpod-main/custom_nodes.txt)
- laster ned modeller fra [models.txt](H:/07-feddafront-v7/Fedda-runpod-main/models.txt) til `/workspace`
- seed-er workflows inn i `user/default/workflows`

Det betyr at workflowene ikke lenger trenger å være avhengige av at du trykker på en `HuggingFaceDownloader`-node manuelt i UI-et.

## Viktig

Denne mappa er en base, ikke et ferdig workflow-oppsett ennå. Den skal være stedet vi samler kunnskapen fra:

- `fedda_ltx23_runpod`
- `fedda_ltx23_runpod_user`
- `wan21_steady_dancer_runpod`

Derfra bygger vi workflow for workflow, i stedet for å spre logikken utover flere tilfeldige repoer.
