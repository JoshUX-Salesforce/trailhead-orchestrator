# Trailhead Orchestrator

Central orchestration repo for dispatching GitHub Actions workflows across allowlisted repositories in `JoshUX-Salesforce`.

## What it does

- Reads targets from `config/targets.yml`
- Authenticates with a GitHub App token
- Dispatches `workflow_dispatch` events to child repos
- Supports manual runs and push-triggered runs
- Supports dry-run mode and target filtering

## Required secrets

Configure these repository secrets in `JoshUX-Salesforce/trailhead-orchestrator`:

- `ORCH_APP_ID`
- `ORCH_APP_PRIVATE_KEY`

The GitHub App must be installed on each target repository.

## Target configuration

Edit `config/targets.yml`:

```yaml
targets:
  - repo: JoshUX-Salesforce/lwc-recipes
    workflow: ci.yml
    ref: main
    enabled: true
    inputs:
      orchestrated: "true"
      source_repo: "JoshUX-Salesforce/trailhead-orchestrator"
```

## Manual run

Use `Actions -> Orchestrate Dispatch -> Run workflow`.

Inputs:
- `target_filter`: optional comma-separated list, e.g. `JoshUX-Salesforce/lwc-recipes`
- `dry_run`: `true` to validate/preview without dispatching

## Notes for child repos

Each target repo workflow file must support:

```yaml
on:
  workflow_dispatch:
```
