# CI lives in scripts/ci.sh. Each GitHub job sets up tools and runs one `make ci-<group>`.
ci:
	./scripts/ci.sh all

ci-test:
	./scripts/ci.sh test

# Installs local-ci's pre-push hook into .git/hooks.
hooks:
	scripts/local-ci install-hook

.PHONY: ci ci-test hooks

# devci runs this after a green run on master, in a worktree detached at that commit. It tags
# the next patch version without a GitHub release; `dagbump publish` makes the release later.
# The flags are in dagbump's README, "Staged releases".
tag-next:
	go run github.com/panyam/devloop/cmd/dagbump@v0.8.1 release --next-patch --no-github-release --allow-lagging --branch $(LOCAL_CI_BRANCH)
