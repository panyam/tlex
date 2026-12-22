#!/usr/bin/env bash
# All of CI, in one place, so GitHub's runs and local runs run the same commands
# (panyam/ci-actions local-ci). The job in .github/workflows/tests.yml sets up Node and pnpm and
# runs `make ci-test`. `make ci` runs every group.
#
#   scripts/ci.sh test    the workflows check, install, lint, build, package check, jest
#   scripts/ci.sh all     every group
#
# Each step's output goes to a log folder, and a failing step prints its tail. The run ends with a
# `local-ci-summary:` line, also written to $GITHUB_STEP_SUMMARY on GitHub.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
groups_all=(test)
group=${1:-all}
case " all ${groups_all[*]} " in *" $group "*) ;; *) echo "usage: $0 [all|${groups_all[*]// /|}]" >&2; exit 2 ;; esac

log_dir=${LOCAL_CI_ARTIFACTS:-$(mktemp -d)}
failed=0
# step <name> <command...>: runs it with its output in the log folder, and prints one line.
step() {
  local name=$1; shift
  echo "ci: $name start"
  local start=$SECONDS
  if "$@" >"$log_dir/$name.log" 2>&1; then
    echo "ci: $name pass, $((SECONDS - start))s"
  else
    echo "ci: $name FAIL, $((SECONDS - start))s. Log: $log_dir/$name.log" >&2
    { grep -E '(FAIL|✕|error)' "$log_dir/$name.log" || tail -20 "$log_dir/$name.log"; } | head -20 | sed 's/^/  /' >&2
    # On GitHub the log folder goes away with the runner, so the whole log goes in the job output.
    [ -z "${GITHUB_ACTIONS:-}" ] || cat "$log_dir/$name.log" >&2
    failed=1
  fi
}

run_group() {
  case "$1" in
    test)
      step workflows scripts/local-ci check-workflows
      step binaries scripts/local-ci check-binaries
      step install pnpm install --frozen-lockfile
      step lint pnpm run lint
      step build pnpm run build
      step package-check pnpm run check:package
      step test pnpm test
      ;;
  esac
}

echo "ci: $group (logs in $log_dir)"
if [ "$group" = all ]; then
  for g in "${groups_all[@]}"; do run_group "$g"; done
else
  run_group "$group"
fi

# make ci leaves the tracked files as it found them.
dirty=$(git status --porcelain)
if [ -n "$dirty" ]; then
  echo "ci: the run left the tree dirty:" >&2
  echo "$dirty" | sed 's/^/  /' >&2
  failed=1
fi

summary=()
if [ -f "$log_dir/test.log" ]; then
  jest=$({ grep -E '^Tests:' "$log_dir/test.log" || true; } | sed 's/^Tests:[[:space:]]*//')
  [ -z "$jest" ] || summary+=("jest $jest")
fi
summary+=("node $(node --version)")
[ "$failed" = 0 ] || summary+=("FAILED")
line="local-ci-summary: $group: $(printf '%s, ' ${summary[@]+"${summary[@]}"} | sed 's/, $//; s/^$/no counts/')"
echo "$line"
[ -z "${GITHUB_STEP_SUMMARY:-}" ] || echo "$line" >>"$GITHUB_STEP_SUMMARY"
exit "$failed"
