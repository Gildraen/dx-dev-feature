# DX Dev Feature

This repository owns the source and release automation for the `developer-setup` Dev
Container Feature previously maintained in `Gildraen/dx`. The `Gildraen/dx`
repository can remain the documentation catalog; `dx-agents` and `dx-tools`
remain the canonical sources for their respective resources.

## Feature

The Feature ID is `developer-setup`; it is published in this repository's OCI namespace:

```json
{
  "features": {
    "ghcr.io/gildraen/dx-dev-feature/developer-setup:1": {}
  }
}
```

It installs the existing Node, GitHub CLI, Task, and package baseline, then
fetches the released `dx-agents` and `dx-tools` snapshots pinned by tag and
commit SHA. The resources are installed under `/opt/dx`; `dx-mcp`, the Task
commands, and the `DX_*` environment variables remain available as before.

For VS Code Dev Containers, the Feature supplies defaults for the Local chat
harness and sets `chat.permissions.default` to `autopilot`. In the Local
harness, Autopilot automatically approves tool calls as well as continuing
work without further prompts. Review the workspace and available credentials
before using it. To change the default for new chats, override
`chat.permissions.default` in the workspace settings; changing the permission
level in one session only affects that session. Container settings can override
local user settings, and workspace settings or organization policies can take
precedence over the container default.

This setting does not configure Copilot harness sessions, and its behavior
depends on the VS Code version and workspace trust. Microsoft has deprecated
the Local harness and plans to remove it in February 2027; see its
[migration guide](https://code.visualstudio.com/docs/agents/run/move-to-copilot).

Agent and skill discovery locations depend on the consuming repository's
layout. The Feature adds `.agents/agents`; consumers must configure any other
locations they need. Check the effective settings and discovery in VS Code
after creating or rebuilding the container.

The previous package `ghcr.io/gildraen/dx/dx` remains available for existing
consumers during migration. The known consumers, `dx-agents` and
`renovate-config`, must update their Feature references and lockfiles only after
the new Feature and collection packages are published and public.

The Feature sets `GH_CONFIG_DIR` to `.devcontainer/.gh` through a bind mount.
Add `.devcontainer/.gh/` to the consuming repository's `.gitignore` and never
commit that directory: it contains local GitHub CLI authentication state.

## Maintenance

This repository consumes `dx-agents` as the pinned Git submodule at
`.devcontainer/components/agents`. Its Dev Container initializes submodules
before creation, points `DX_AGENTS_HOME` to that checkout, and configures VS Code
agent and skill locations. Outside the Dev Container, initialize it with
`git submodule update --init --recursive` before using the shared bootstrap in
`AGENTS.md`. The Feature's bundled snapshots remain available to its consumers;
this repository's `remoteEnv` selects the submodule for its own agent sessions.

The repository's Dev Container uses a published `developer-setup` version.
Changes to the Feature source are exercised separately with `task feature:test`
and reach this Dev Container after a new release and reference update. The
Feature test requires Docker, which this Dev Container does not configure; run
it in an environment with Docker access.

`renovate.json` extends the shared Gildraen preset. It updates the tagged
agent/tool snapshots, GitHub Actions pins, Dev Container Features, the pinned
Dev Container CLI used by tests, and the SHA-pinned `dx-tools` Taskfile include.

The remote Taskfile requires `github.com` to be trusted for each local Task
command:

```sh
TASK_REMOTE_TRUSTED_HOSTS=github.com task validate
TASK_REMOTE_TRUSTED_HOSTS=github.com task test
TASK_REMOTE_TRUSTED_HOSTS=github.com task feature:test
```

The root Taskfile includes the published `dx-tools` Taskfile for the
`tools:doctor` and `tools:mcp:github` commands.

Release Please requires the repository variable
`RELEASE_PLEASE_APP_CLIENT_ID` and secret `RELEASE_PLEASE_APP_PRIVATE_KEY`.
Feature publication runs for a matching published GitHub Release and publishes
to the `dx-dev-feature` namespace. The first release `1.6.0` created a GitHub
Release but failed while pushing to the old `dx` namespace. A `fix:` commit for
this namespace correction will be handled by Release Please according to the
merged Conventional Commit; review its generated version before merging the
release PR.
GHCR creates new Feature and collection packages as private. After the first
successful publish, an owner must make both packages public for anonymous pulls;
changing a package to public is irreversible.
