# CI lives in scripts/ci.sh. Each GitHub job sets up tools and runs one `make ci-<group>`.
ci:
	./scripts/ci.sh all

ci-test:
	./scripts/ci.sh test

# Installs local-ci's pre-push hook into .git/hooks.
hooks:
	scripts/local-ci install-hook

.PHONY: ci ci-test hooks
