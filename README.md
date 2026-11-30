# Tyk Sync GitOps demo

API configurations for the **Orders API** live in Git. GitHub Actions + [Tyk Sync](https://tyk.io/docs/api-management/automations/sync/) apply them to each Tyk environment. Nobody pushes to production by hand.

| Path | What it is |
|---|---|
| `apis/orders-api.json` | Tyk OAS API definition (Tyk Sync format) |
| `policies/orders-standard.json` | Security policy: 10 requests / 10 s |
| `.tyk.json` | Tyk Sync index: which files to sync |
| `rules/` | Spectral governance rulesets (auth on, versioned listen path, owner contact, rate limit) |

## Pipeline

1. **`1 · Validate API config`**: runs on every pull request. Lints APIs and policies against `rules/` and dry-runs Tyk Sync. This check is required, so a red check means the PR cannot merge.
2. **`2 · Validate and sync to staging`**: runs on merge to `main`. Validates again, runs `tyk-sync sync` against the **staging** Dashboard, then smoke-tests the staging gateway.
3. **`3 · Promote staging to production`**: starts after a successful staging sync. It checks that staging serves this commit, **waits for approval** on the `production` environment, then syncs the same commit to the **production** Dashboard and smoke-tests it.

`main` is protected (PR + green check required, admins included). The production Dashboard secret exists only in the `production` environment.

Workflows run on a self-hosted runner (`tyk-local`) because both Tyk environments are on the presenter's machine. With Tyk Cloud or a reachable Dashboard, swap in `ubuntu-latest`.
