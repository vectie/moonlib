# MoonLib Architecture

MoonLib (`vectie/moonlib`) is the low-level shared library for MoonSuite products including MoonGate, MoonClaw, MoonDesk, MoonTown, and MoonBook. The module stays deterministic, lightweight, and free of product policy. Ownership rules and capability labels live in [PRODUCT_CONTRACT.md](PRODUCT_CONTRACT.md) and [RESPONSIBILITY_AND_TESTABILITY.md](RESPONSIBILITY_AND_TESTABILITY.md).

## Module Layout

The repository contains two MoonBit modules:

- Root module (`moon.mod`): `vectie/moonlib` (`preferred_target = "native"`), depending only on `moonbitlang/async` and `moonbitlang/x`.
- Nested tooling module (`scripts/moon.mod`): `vectie/moonlib-i18n-tools`, a separate workspace for browser catalog verification (`catalog`, native CLI `tool`, and Rabbita JS targets `web` and `browser_test`, plus `verify-web.mbtx`).

## Package Layers and Dependencies

Packages in the root module fall into three layers with strict downward dependencies.

### 1. Portable Utilities and Contracts

These packages have no native C stubs and compile across targets where their dependencies allow:

| Package | Internal dependencies | Role |
| --- | --- | --- |
| `pathx` | none | Cross-platform path joining, normalization, basename, and extension helpers |
| `uuid` | none | Deterministic and random UUID generation and formatting |
| `clock` | none | Timestamp and clock helpers backed by `moonbitlang/async` and `moonbitlang/x/time` |
| `moonsuite` | `pathx` | Canonical suite-root, `books/<book-id>`, `.moonsuite/products/<product-id>`, `.tmp/products/<product-id>`, and accepted-output path rules |
| `conversation` | none | Totally ordered journal records, resumable watch cursors, and `moonsuite-conversation-control.v1` approval and cancellation DTOs |
| `capability` | none | Capability identity, declaration, evidence, conformance, and execution vocabulary |
| `pipeline` | none | Versioned cross-product run, evidence, messaging, constitutional-conformance, and embodied workspace handoff contracts |
| `i18n` | none | Locale tags, preference resolution, and catalog primitives |
| `pack` | none | Manifest types, JSON codecs, and pure validation rules |
| `pack/registry` | `pack` | Policy-free registry record structures and lookup helpers |

### 2. Native OS and C FFI Primitives

These packages declare `supported_targets = "native"` and wrap small C stubs for host system calls:

| Package | Internal dependencies | Role |
| --- | --- | --- |
| `c` | none | Low-level C pointer, nullable, memory, string, and exit helpers (`c.c`, `malloc.c`, `memcpy.c`, `strlen.c`) |
| `errno` | `c` | Native system error code constants (`errno.c`) |
| `os` | `c`, `errno` | Host environment and temporary directory queries (`os.c`) |
| `rand` | `errno` | OS-backed random byte generation (`rand.c`) |
| `fsx` | `pathx`, `errno`, `os` | Explicit filesystem operations including stat, `mkdtemp`, `readlink`, file locking, truncate, and atomic rename |
| `spawn` | `errno`, `clock` | Child process spawning and timeout-aware execution (`spawn.c`) |

### 3. Native Pack Planning and Host Projection

These packages build on `pack` and `fsx` to plan and verify immutable pack installations on native hosts:

| Package | Internal dependencies | Role |
| --- | --- | --- |
| `pack/installer` | `pack`, `fsx` | Digest computation, source inspection, authority checks, install planning, receipt I/O, and executable-bit verification |
| `pack/host` | `pack`, `pack/installer` | Host-side projection of installed pack artifacts and descriptors |

## Data and Control Flow

MoonLib runs no background threads, daemons, or network loops. Every call executes synchronously or within a caller-owned async task and returns explicit values or typed errors.

```text
Consuming Product (MoonGate / MoonDesk / MoonClaw / MoonTown / MoonBook)
  |-- supplies explicit paths, configs, and boundary registries
  v
Portable Contracts (moonsuite, conversation, capability, pipeline, i18n, pack)
  |-- JSON decode: ignore unknown fields, reject missing required fields
  |-- pure validation: check lineage, authority shape, containment, and invariants
  v
Native Primitives (fsx, spawn, os, rand, errno, c, pack/installer, pack/host)
  |-- explicit host effects: bounded filesystem ops, process spawn, receipt verification
  v
Typed Results, Digests, and Receipts returned to caller
```

## Boundaries and Public Interfaces

- Generated `pkg.generated.mbti` files define the authoritative public MoonBit API for every package. Treat `.mbti` diffs after `moon info` as the primary review signal and never edit them by hand.
- Dependencies flow strictly into MoonLib. Packages here never import MoonDesk, MoonGate, MoonClaw, MoonTown, or MoonBook. `pack/check-boundaries.sh` verifies pack-layer boundary rules.
- Product-local DTOs stay in their owning product until at least two independent consumers need the same contract.
- Policy, authorization, provider selection, UI rendering, and daemon lifecycle remain outside MoonLib. Consumers pass configuration explicitly into MoonLib functions instead of having MoonLib read product config files.

## Related Design Documents

- [Product Contract](PRODUCT_CONTRACT.md)
- [Responsibility and Testability](RESPONSIBILITY_AND_TESTABILITY.md)
- [Product Implementation Standard v2](PRODUCT_IMPLEMENTATION_STANDARD_V2.md)
- [Collaborative Correctness Spine](COLLABORATIVE_CORRECTNESS_SPINE.md)
- [MoonSuite Platform Iteration 3](MOONSUITE_PLATFORM_ITERATION_3.md) and [Qualification](MOONSUITE_PLATFORM_ITERATION_3_QUALIFICATION.md)
- [Product Conformance 2026-07-31](PRODUCT_CONFORMANCE_2026-07-31.md)
