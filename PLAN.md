# Plan: GitHub Discussions & Community Management Automation

## Context

This repository (`khulnasoft/community`) currently serves as the GitHub-side
notice board for the migration to [khulnasoft.community](https://khulnasoft.community):

- `.github/workflows/auto-close.yml` — closes and locks every new discussion,
  posting a migration notice.
- `.github/workflows/lock-stale-discussions.yml` — locks discussions with no
  activity for 30+ days.
- `.github/DISCUSSION_TEMPLATE/*.yml` — all templates redirect users to the new
  community site.
- `teams/` — team rosters (`*.yaml`); `ladder/emeritus_members.yaml` —
  emeritus list.
- `tools/list-members` — lists members of a GitHub org team.

**Direction:** keep GitHub Discussions as a notice board (matching the existing
auto-close behavior and templates), and build community-ops automation on top
of it, with hooks ready to expand into active GitHub Discussions if they are
ever re-enabled.

**Scope:** moderation automation, cross-site routing & triage, member & team
management, and reporting & analytics.

## Phase 0 — Foundation (stabilize what exists)

1. **Fix latent bugs** in current workflows:
   - `auto-close.yml`: verify the discussion URL line —
     `echo '${{ github.event.discussion.number }}'` may print a login instead
     of a number for org discussions (number vs node_id semantics).
   - `lock-stale-discussions.yml`: cron is `45 * * * *` (hourly) while the
     comment says "once per day" — change cron to daily or document intent.
   - Both workflows: add explicit `permissions:` blocks (`discussions: write`)
     instead of relying on implicit `GITHUB_TOKEN` permissions.
2. **Parameterize the migration target**: move `khulnasoft.community` URLs into
   a repo variable (`vars.COMMUNITY_URL`) so workflows don't hardcode it.

## Phase 1 — Moderation automation (GitHub side)

New workflows under `.github/workflows/`:

1. `discussion-moderation.yml` — on `discussion_commented` / `discussion_closed`:
   - Auto-hide/flag comments matching spam patterns or links to known-bad
     domains (config-driven blocklist in `.github/moderation.yaml` or `ladder/`).
   - Lock discussions marked `status: answered` after N days of no activity.
2. `spam-filter.yml` — on `discussion`/`issue_comment` created: score new posts
   (first-time contributor + external links + short body); auto-close obvious
   spam with a polite notice, or apply a `needs-moderation` label for
   maintainer review.
3. `discussion-labels.yml` — on `discussion: created`, auto-apply category
   labels inferred from the chosen template/category, keeping discussions
   filterable even while closed.

## Phase 2 — Cross-site routing & triage

1. `migration-redirect.yml` — extend `auto-close.yml` to record *where* users
   tried to post: capture discussion title/body keywords and append to a
   rolling log (comments on a pinned "migration log" issue, or a
   `migration-log` branch) for the new-site team to triage.
2. `community-digest.yml` — weekly cron: GraphQL search for new/updated
   discussions + comments since last run; post a digest to a pinned issue or a
   Slack/Discord webhook (secret `COMMUNITY_WEBHOOK_URL`) so maintainers see
   inbound traffic without watching the repo.
3. **Hand-off templates** — enrich the auto-close comment with the user's
   question quoted, so nothing is lost; add maintainer reply templates under
   `.github/` pointing users to the right channel on khulnasoft.community.

## Phase 3 — Member & team management

1. Extend `ladder/` into a community-roles system:
   - `teams/moderators.yaml` (new) — dedicated moderator roster.
   - `tools/sync-ladder` — bidirectional sync: `list-members` pulls org teams;
     the new script pushes ladder-defined roles to org team membership for
     triage/automation bots.
2. `welcome.yml` — on `member added` / first contribution: welcome comment.
   (Skip on auto-closed discussions; prefer a reusable workflow for
   PRs/issues across org repos.)
3. **Emeritus handling** — script to detect inactive team members (>90 days no
   activity) and propose demotion PRs (human-approved, never automatic).

## Phase 4 — Reporting & analytics

1. `community-metrics.yml` — weekly cron: GraphQL query for discussion counts
   by category, lock/close rates, and median first-response time; write to
   `metrics/YYYY-WW.json` committed back to the repo.
2. `unanswered-digest.yml` — weekly list of discussions closed with unanswered
   questions (feeds Phase 2 triage).
3. `Makefile` — add a `metrics` target summarizing trends from committed JSON.

## Cross-cutting concerns

- **Reusable workflows**: implement logic in this repo's `.github/workflows/`
  first; extract to an org-level private repo later if other repos need it.
- **Secrets/variables needed**:
  - `GITHUB_TOKEN` (built-in) — requires explicit `discussions: write`.
  - `vars.COMMUNITY_URL` — migration target URL.
  - `secrets.COMMUNITY_WEBHOOK_URL` — optional digest webhook (Slack/Discord).
  - `secrets.COMMUNITY_SITE_API_KEY` — optional, if khulnasoft.community exposes
    an API for cross-posting.
- **Verification**: `workflow_dispatch` dry-runs plus local `jq`/GraphQL query
  tests before enabling schedules.

## Suggested implementation order

1. **Phase 0** — stabilize existing automation.
2. **Phase 2** — highest value: don't lose users during migration.
3. **Phase 1** — moderation once routing is in place.
4. **Phase 3** — member/team management.
5. **Phase 4** — reporting & analytics.
