#!/usr/bin/env bash
set -euo pipefail

npx --yes @devcontainers/cli@0.92.0 features test \
	--features developer-setup \
	--project-folder . \
	--base-image mcr.microsoft.com/devcontainers/base:ubuntu-24.04 \
	--remote-user vscode \
	--skip-scenarios \
	--skip-duplicated