# quartz chart

Builds a **private** Obsidian vault repo with [Quartz](https://github.com/jackyzha0/quartz) and serves the result **publicly** with NGINX. Modelled on Quartz's own Dockerfile (`node:22`, `npm ci`, `npx quartz build`), but serving static output via NGINX instead of `--serve`.

## How it works
- `initial-build` init container: clones the Quartz repo, `npm ci`, clones the vault, builds into a shared volume.
- `sync` sidecar: polls the vault every `sync.intervalSeconds` and rebuilds on change (the old site stays up if a build fails).
- `nginx` (unprivileged, port 8080) serves the output. No TLS here: terminate TLS in your external reverse proxy and point it at the Service.

## Quartz source / config
`quartz.repo` defaults to `https://github.com/jackyzha0/quartz` (branch `v4`). `quartz.config.ts` and `quartz.layout.ts` live in that repo, so to customise the site fork Quartz, edit the config there and set `quartz.repo`/`quartz.branch`.

## Install
```sh
# HTTPS token (fine-grained PAT with read access to the vault repo)
helm install quartz "custom charts/quartz" -n quartz --create-namespace \
  --set vault.repo=https://github.com/you/vault.git \
  --set vault.token=ghp_xxx

# or SSH deploy key / pre-created secret
helm install quartz "custom charts/quartz" -n quartz --create-namespace \
  --set vault.repo=git@github.com:you/vault.git \
  --set-file vault.sshPrivateKey=./deploy_key

kubectl -n quartz create secret generic vault-auth --from-literal=token=ghp_xxx   # then: --set vault.existingSecret=vault-auth
```
For MetalLB use `--set service.type=LoadBalancer`. Own fork: `--set quartz.repo=https://github.com/you/quartz --set quartz.branch=v4`. A private Quartz fork has its own credentials: `quartz.token`, `quartz.sshPrivateKey` or `quartz.existingSecret` (separate from the vault ones).

## Key values
| Value | Default | Notes |
|---|---|---|
| `quartz.repo` / `quartz.branch` | jackyzha0/quartz / `v4` | Source incl. config |
| `quartz.existingSecret` / `token` / `sshPrivateKey` | | Only for private forks; keys `token`, `ssh-privatekey` |
| `vault.repo` | (required) | Private vault |
| `vault.branch` / `vault.subPath` | `main` / `""` | |
| `vault.existingSecret` / `token` / `sshPrivateKey` | | Secret keys: `token`, `ssh-privatekey` |
| `sync.intervalSeconds` | 300 | 0 disables polling |
| `service.type` | ClusterIP | |
| `ingress.enabled` | false | |

Build output is stored in an `emptyDir`, so a pod restart triggers a rebuild.

## Use from Portainer (Helm repository)
Portainer needs a real Helm repo (`index.yaml`), not the GitHub repo URL. `.github/workflows/publish-charts.yml` packages this chart and publishes it to the `gh-pages` branch on each push.
1. Push, then let the workflow run (Actions tab).
2. Repo Settings > Pages: source = `gh-pages` branch, root.
3. In Portainer add the repository `https://luucyf3r.github.io/Quartz_helm` (it must be publicly reachable; GitHub Pages on a private repo requires a paid plan and is still public).
