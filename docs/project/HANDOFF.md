# MoonLib Engineering Handoff

This file summarizes day-to-day entry points, verification commands, and operational pitfalls for `vectie/moonlib`. Chronological incident and benchmark logs remain in the root [HANDOFF.md](../../HANDOFF.md).

## Entry Points

- Root module manifest: [`moon.mod`](../../moon.mod) (`vectie/moonlib`, `preferred_target = "native"`).
- Public package interfaces: generated `pkg.generated.mbti` files under each package directory (`c`, `capability`, `clock`, `conversation`, `errno`, `fsx`, `i18n`, `moonsuite`, `os`, `pack`, `pack/host`, `pack/installer`, `pack/registry`, `pathx`, `pipeline`, `rand`, `spawn`, `uuid`).
- Architecture and contract references: [ARCHITECTURE.md](../ARCHITECTURE.md), [PRODUCT_CONTRACT.md](../PRODUCT_CONTRACT.md), and [RESPONSIBILITY_AND_TESTABILITY.md](../RESPONSIBILITY_AND_TESTABILITY.md).
- Pack boundary guard: [`pack/check-boundaries.sh`](../../pack/check-boundaries.sh).
- Nested browser-catalog tooling module: [`scripts/moon.mod`](../../scripts/moon.mod) (`vectie/moonlib-i18n-tools`) and [`scripts/verify-web.mbtx`](../../scripts/verify-web.mbtx).

## Build and Verification Commands

Run the standard check, test, interface, and formatting pass from the repository root before committing or publishing:

```sh
moon check
moon test
moon info
moon fmt
```

For cross-target release checks:

```sh
moon check --target all
moon test --target all
```

For pack boundary checks:

```sh
./pack/check-boundaries.sh
```

For the nested i18n tooling module in `scripts/`:

```sh
(cd scripts && moon check && moon test)
```

Review `git diff` on every `pkg.generated.mbti` file after running `moon info`. Never edit `.mbti` files by hand.

## Operational and Development Notes

- **Branching and interface stability**: Work on `main` unless a branch is requested. Bug fixes should keep public `.mbti` interfaces unchanged and leave unrelated working-tree edits intact.
- **Pack executable permissions**: Byte digests alone miss `chmod`-only corruption. Installation receipts in `pack/installer` record `artifact_executable_bits` without breaking legacy v1 receipt decoding. When reinstalling a legacy version, bit mismatches are rejected instead of rewriting an immutable version. Publish a new version and rebuild any consuming MoonDesk `cmd/main` binary before installing.
- **Native test sandboxes**: `moonbitlang/async/fs` temporary directory helpers can resolve host `/tmp` regardless of `TMPDIR`. In test fixtures, prefer `fsx.mkdtemp` combined with `os.tmpdir` to stay inside sandbox-allowed directories.
- **Private executor environments**: Native builds running under an isolated `HOME` need explicit Moon SDK registry and Command Line Tools compiler/SDK environment variables configured before invoking `moon`.
- **Nested `scripts/` browser catalogs**: Run `scripts/` separately from the root native library. Sort catalog keys and placeholders with `String::lexical_compare` because default `String` comparison orders by length first and alters diagnostic ordering. Verify catalog validation directly because a clean asset build does not mean the catalog passed. Preserve product-specific additions (such as MoonRobo's in-place language switch) when refreshing deployed browser assets.
- **Cross-product smoke tests**: Changes to `@moonsuite` or `@conversation` affect downstream products directly. Run at least one consumer check in MoonDesk or MoonGate before running `moon publish`.
- **Excluded local artifacts**: Keep `.moonsuite` local run evidence, raw evaluation journals, and credential-bearing deployment configs out of Git.
