#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

node scripts/validate-contract.mjs
for path in AGENTS.md README.md renovate.json Taskfile.yml release-please-config.json .release-please-manifest.json version.txt; do
	test -f "$path"
done
test "$(git config -f .gitmodules --get submodule..devcontainer/components/agents.path)" = .devcontainer/components/agents
test "$(git config -f .gitmodules --get submodule..devcontainer/components/agents.url)" = https://github.com/Gildraen/dx-agents.git
[[ "$(git config -f .gitmodules --get submodule..devcontainer/components/agents.branch)" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
git ls-files --stage -- .devcontainer/components/agents | grep -Eq '^160000 [0-9a-f]{40} 0[[:space:]]+\.devcontainer/components/agents$'
for workflow in validate release release-please; do
	test -f ".github/workflows/$workflow.yaml"
done
test ! -f src/dx/devcontainer-feature.json
test -x src/developer-setup/install.sh
test -x src/developer-setup/dx-mcp
test -x test/developer-setup/test.sh
printf 'DX repository contracts pass\n'