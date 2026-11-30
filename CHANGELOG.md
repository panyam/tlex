# Changelog

Notable changes to tlex. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Releases before v1.2.0 were tags without notes, and are not back-filled here.

## [v1.2.2] - 2026-11-30

This release publishes the v1.2.1 changes to npm. v1.2.1 was tagged, but its publish job failed, so npm never got it. Install 1.2.2 to get those changes.

### Fixed

- `pnpm run check:package` now reads both shapes of `npm pack --json`. npm 10 and 11 print an array, and npm 12 prints an object keyed by package name. The publish workflow installs `npm@latest`, which is now npm 12, so the check threw and stopped the v1.2.1 publish.
- The docs site footer shows 1.2.2. It had shown 1.2.0 since v1.2.1.

### From v1.2.1

- The tarball no longer ships compiled test code, and the `.d.ts` files keep their JSDoc again (issue 10, issue 11, PR 12).
- A `v*` tag publishes to npm through trusted publishing, using the npm-publish workflow in panyam/ci-actions v0.1.4 (PR 13, PR 15).

Full notes: [docs/releases/v1.2.2.md](docs/releases/v1.2.2.md)

## [v1.2.1] - 2026-11-29

This release fixes the published package and leaves the library API alone. v1.2.0 shipped compiled test code, and its type declarations had no doc comments. The release also moves the docs site onto newer Go dependencies and adds a CI workflow that publishes to npm.

### Fixed

- The tarball no longer ships `src/tests/utils.ts` and its siblings. v1.2.0 carried 6 test files and 68 kB of test code into `lib/` because `tsconfig.json` excluded only `*.spec.ts` (issue 10, PR 12).
- The `.d.ts` files keep their JSDoc again, so exported symbols show hover docs at the call site. `removeComments` had been stripping them, which also hid the union-on-repeat contract for `addVar` (issue 11, PR 12).
- The docs site footer shows 1.2.0. It had shown 1.1.1, a version that was never released.

### Changed

- A new `pnpm run check:package` script runs `npm pack` and fails if the tarball holds test code or the declarations carry no JSDoc. CI runs it between build and test (PR 12).
- A `v*` tag now publishes to npm through npm trusted publishing, using the shared npm-publish workflow in panyam/ci-actions v0.1.4, with no token (PR 13, PR 15).

### Dependencies

- docs: `github.com/panyam/goutils` v0.1.3 → v0.1.16
- docs: `github.com/panyam/s3gen` v0.1.4 → v0.1.8
- docs: `github.com/panyam/templar` v0.0.20 → v0.1.4

Full notes: [docs/releases/v1.2.1.md](docs/releases/v1.2.1.md)

## [1.2.0] - 2026-09-21

Full notes: `docs/releases/v1.2.0.md`. Version 1.1.0 was published to npm from this same range without a tag, so its contents are folded in below. The number skips 1.1.1 because this release adds exported API and changes what an existing call does, neither of which belongs in a patch.

### Added

- `TokenBuffer.reset()` discards buffered lookahead so one buffer can serve several independent runs, including after a run that threw and left its offending token queued (PR 3). The tape is not rewound and `tokenizerContext` is kept.
- A test file for `TokenBuffer`, which had none.

### Fixed

- `Tokenizer.addVar` keeps both definitions when one name is added twice, instead of dropping the first (PR 7, issue 5). The name now stands for the alternation of everything added under it, in call order. Observable for callers that redefine a name; see the upgrade note in the full release notes.

### Changed

- `npm run lint` and `npm run lintfix` run again, on a flat `eslint.config.mjs` that eslint 9 can actually read (PR 6, issue 4).
- Formatting across ten source files, from `eslint --fix` against the repo's prettier config, plus `case` clause braces in `vm.ts`, `jsparser.ts` and `repr.ts` (PR 6). No behavior change.
- CI runs lint, build and tests on master and on every PR, across node 20 and 22 (PR 3, PR 6).
- `addVar` and `getVar` carry doc comments for the first time (PR 7).

### Known issues

- The API reference documents `addVar` taking a `RegExp`, which throws (issue 8).
- The playground `%define` path, the only caller of `addVar` in this repo, has no tests (issue 9).
