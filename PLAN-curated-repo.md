# Plan: Community-Curated KhulnaSoft Repository

A community-curated repository of KhulnaSoft resources: development
environment recipes, helper utilities, and programmatic configuration
samples for KhulnaSoft Agents (PrimeAgent).

## Recommendation: new repo `khulnasoft/primeagent-community`

This repo (`khulnasoft/community`) remains the community-ops hub
(discussions automation, digests, ladders). The curated content repo is
separate so it can have its own CI, issues, and contribution flow.

Name alternatives: `primeagent-examples`, `community-cookbook`,
`khulnasoft/community-examples` (if scope is broader than PrimeAgent).

## Proposed structure

```
primeagent-community/
├── README.md                  # what this repo is, how to contribute
├── LICENSE                    # Apache-2.0 or MIT to match PrimeAgent
├── CODE_OF_CONDUCT.md         # link to org CoC
├── CONTRIBUTING.md            # template requirements per directory
│
├── devenv/                    # development environment recipe
│   ├── devcontainer.json      # VS Code dev container (recommended default)
│   ├── Dockerfile             # pinned Python + Node + CLI toolchain
│   ├── docker-compose.yml     # optional: local PrimeAgent + Postgres
│   ├── .env.example           # required env vars documented
│   └── README.md              # "open in codespace / devcontainer" guide
│
├── utilities/                 # helper scripts (bash + python)
│   ├── primeagent-cli-helpers/  # wrappers: deploy, logs tail, env check
│   ├── agent-scaffolder/        # generate agent skeleton from template
│   ├── log-inspector/           # query/filter agent run logs
│   └── README.md
│
├── configuration/             # sample apps configuring agents programmatically
│   ├── sdk-quickstart/          # minimal PrimeAgent SDK agent
│   ├── api-config/              # REST API agent/workflow CRUD examples
│   ├── llm-providers/           # OpenAI/Anthropic/Google provider setups
│   ├── vector-stores/           # Pinecone/Weaviate/Chroma config samples
│   ├── multi-agent/             # orchestrated agent team example
│   └── README.md                # index + "which sample do I need?"
│
└── .github/
    ├── workflows/
    │   ├── validate.yml         # lint/shellcheck each utilities script, compile-check python samples
    │   └── stale.yml            # mark samples stale if upstream SDK major version bumps
    └── ISSUE_TEMPLATE/          # "share your setup", "request sample"
```

## Status

- **Phase 0 done** — repo `khulnasoft/primeagent-community` created and
  initial scaffold pushed: `devenv/` (devcontainer, Dockerfile,
  compose), `utilities/` (agent-doctor, agent-logs, agent-scaffold),
  `configuration/` (sdk-quickstart, api-config, llm-providers,
  multi-agent, vector-stores, deployment), validate workflow,
  issue templates.
- **Phase 1 mostly done** — all samples verified end-to-end against
  `utilities/mock-primeagent` AND a live PrimeAgent backend
  (`uvicorn primeagent.main:create_app` on :7860). Real-server findings
  baked into the samples: Bearer login + `x-api-key` auto-provisioning
  for AUTO_LOGIN deployments, flow run by UUID (names 404),
  `LanguageModelComponent` payloads extracted from live
  `/api/v1/flows/basic_examples/`. Run dispatch verified; a fully
  successful LLM execution still needs a provider API key in `.env`.
  `vector-stores/astradb-rag` verified live (clones "Vector Store
  RAG", patches both AstraDB nodes). Still pending: devcontainer boot
  test (needs Docker/Codespaces).
- **Phase 2+**: see phases below.

## Phases

### Phase 0 — Repo bootstrap

1. Create repo `khulnasoft/primeagent-community` (private → public flip
   when ready), push initial scaffold.
2. README with value prop: "copy-paste dev environments, utilities, and
   agent configuration samples reviewed by the community."
3. `CONTRIBUTING.md` defining the bar: each sample must run against the
   latest PrimeAgent release, include `.env.example`, and a `README.md`
   with prerequisites + steps.

### Phase 1 — `devenv/` (development environment recipe)

- Devcontainer as primary artifact (Codespaces + VS Code + JetBrains
  supported): Python matching PrimeAgent's supported versions, Node LTS,
  `primeagent` CLI installed in `postCreateCommand`, optional
  docker-in-docker for local agent runs.
- `docker-compose.yml` variant for users who want the full local stack
  (PrimeAgent server + Postgres/Redis if required — verify against
  `PrimeAgent/deploy` and `PrimeAgent/docker`).
- `.env.example` documenting `PRIMEAGENT_API_KEY` / LLM provider keys.
- Verify: fresh codespace → `primeagent --version` works → run
  `configuration/sdk-quickstart`.

### Phase 2 — `utilities/` (helper scripts)

- Start with 3 scripts, each <200 lines, POSIX/bash or stdlib Python
  (matching the `tools/` style in this repo):
  - `agent-doctor` — checks env vars, CLI auth, network reachability to
    the PrimeAgent API
  - `agent-logs` — tail/filter run logs via CLI or API
  - `agent-scaffold` — cookiecutter-style generator for new agent
    projects
- `validate.yml` runs `shellcheck`/`bash -n`/`py_compile` on every script.

### Phase 3 — `configuration/` (programmatic agent config samples)

- Each sample = self-contained dir: `README.md`, `.env.example`, source,
  `requirements.txt`/`package.json` pinned to released SDK versions
  (verify exact package names from `PrimeAgent/pyproject.toml`).
- MVP set: `sdk-quickstart`, `api-config` (create/update agent via REST),
  `llm-providers` (one example per provider), `multi-agent`.
- Optional later: `vector-stores`, `deployment` (Docker/K8s/Helm samples
  referencing `PrimeAgent/helm`).

### Phase 4 — Community loop

- Link repo from khulnasoft.community docs + PrimeAgent README
  "Community examples" section.
- Cross-post calls for samples to the community Discord
  (`discord.gg/EqksyE2EX9`) using the Slack/X/Discord automation built in
  this repo.
- Quarterly "sample audit": open issues for samples broken by upstream
  releases; `stale.yml` automates detection.

## Open questions to resolve before Phase 1

1. **Repo name/org** — `khulnasoft/primeagent-community`? Or fold into
   existing `kexample`?
2. **Which SDK is canonical** — PrimeAgent's own Python SDK (check
   `PrimeAgent/pyproject.toml` / `docs/`), `cognix-agent-sdk`, or both?
3. **Audience** — PrimeAgent users only, or all KhulnaSoft products
   (serverless Postgres drivers, kengine, etc.)? If broader, name should
   be `khulnasoft/community-examples` instead.
4. **Hosting the dev environment** — devcontainer only, or also a
   `devenv.nix`/devbox recipe for Nix users?
