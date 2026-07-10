# Branching & promotion

Generated from this project's repo rules (`repo.rules`, preset: staged-promotion-3tier).
Managed by the Repository panel in Thundr — edit the rules there, not just this file.

## Topology

```
main (production)
  ↑ staging
    ↑ dev (integration — work branches merge here)
  ↑
feat|fix|chore/<slug>   ← all day-to-day work
```

Promotion is one-way: `work branch → dev → staging → main`.

## Naming

All work branches must match:

```
^(feat|fix|chore|hotfix)/[a-z0-9._-]+$
```

Dependabot branches (`dependabot/...`) are exempt.

## Protection

Every tier blocks direct pushes, force pushes, and deletion; PRs require 1 approval and the
required status checks listed in the ruleset (`dev protection`, `staging protection`, `main protection`).

## Hotfix path

1. Branch `hotfix/<slug>` from **main**.
2. PR to **main**. The same gate runs.
3. After merge, back-merge down the whole ladder: `main → staging → dev` — skipping a tier resurrects
   the production bug on the next full promotion.

## Deploys

| Branch | Environment |
|---|---|
| `dev` | _fill in (dev)_ |
| `staging` | _fill in (staging)_ |
| `main` | _fill in (production)_ |

Deploy wiring lives in the hosting provider, not in repo rules — this table documents intent and
the repo audit does not count it as drift.
