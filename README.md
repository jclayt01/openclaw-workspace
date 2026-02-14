# Exocortex Workspace

Umbrella operations repo for shared automation, notes, and supporting projects.

## Bring-Up

```bash
docker compose -f docker-compose.unified.yml up -d
```

## Repo Inventory

Run the standard audit to classify project roots:

```bash
./scripts/repo-inventory.sh
```

The report is written to `reports/git-repo-inventory.md`.

## Git Standard

- Keep this repo as the umbrella truth layer.
- Keep `deploymentapp/` as an independent repo with its own CI/CD.
- Do not commit secrets; use `.env.example` files and docs for required variables.

## Secrets

Use `.env.example` as the baseline template and keep real values in local `.env` only.
