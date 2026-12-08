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

The previous package `ghcr.io/gildraen/dx/dx` remains available for existing
consumers during migration. The known consumers, `dx-agents` and
`renovate-config`, must update their Feature references and lockfiles only after
the new Feature and collection packages are published and public.

The Feature sets `GH_CONFIG_DIR` to `.devcontainer/.gh` through a bind mount.
Add `.devcontainer/.gh/` to the consuming repository's `.gitignore` and never
commit that directory: it contains local GitHub CLI authentication state.

## Maintenance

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
