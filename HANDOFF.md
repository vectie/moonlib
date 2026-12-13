# MoonLib handoff notes

Work on main unless the user requests a branch. Keep public interfaces stable
for a bug fix and preserve unrelated working-tree edits.

## Pack executable permissions — 2026-11-29

- MoonFish's installed .380 `bin/moonfish_cninfo` was644 while its source was755.
  The current installer source already preserves source modes, but the deployed
  MoonDesk CLI predated that fix. Rebuild the owning MoonDesk `cmd/main` before
  installing the next immutable pack; a source fix alone does not update it.
- Byte hashes do not detect chmod-only damage. New installation receipts carry
  an additional `artifact_executable_bits` map; verification checks those bits
  without changing the public v1 receipt types or byte/manifest digest contract.
  Legacy receipts remain readable. Reinstalling a legacy version compares its
  execution bits with the supplied source and refuses a mismatch; it never
  silently rewrites an immutable old version. Publish a new version instead.
- Focused native package check, interface generation and formatting completed;
  public `.mbti` unchanged. No automated tests or application deployment were
  performed for this subtask. Verification adds one metadata stat per artifact;
  it does not execute any pack binary or read extra artifact contents.

## Offline caller-contract cleanup 2026-11-07

- User paused paid reruns. No provider calls: existing journals reconstructed
  twelve source revisions in a tracked-source archive, with original pathx JS
  cases. Reproduced basename -> caller, type and root-scan errors; input contained
  both replace_ext and tests for all nine historical edits. No new model inference.
- replace_ext now dispatches empty/dot/dotdot/root from basename's result;
  removes its duplicate trim/root scan and generic LLM retry prose. Existing
  main was already functionally correct: this is behavior-preserving cleanup,
  not proof the model will stop missing callers. Native 108/108 and JS 12/12,
  public API unchanged, no added tests or states.
- Full analysis and limits: ../moondesk/docs/
  MOONCODE_OFFLINE_REPLAY_AUDIT_2026-11-07.md. Actual workspace was never restored
  to the historical bug during this audit; original cost journals unchanged.

## Interrupted real-repository comparison 2026-11-07

- Two historical source-only reproductions on main 1e0d2dd, same assertions and
  original prompt/model. First 636327/1670 input/output exposed unbounded Claw
  error output; second 158159/2323 blocked on host disk space, not green tests.
  Operator reclaimed owned diagnostic/readonly copies, kept all cost records,
  then one explicit follow-up: 140645/2176, three additional model edits before
  real Native pathx 12/12 and full 108/108. No manual business repair.
- All 35 responses total 935131/6169; do not report this as lower cost or as an
  unattended success. Independent Native 108/108 and JS 12/12. Final artifact
  differs from accepted HEAD only by scan(trimmed.view()) -> scan(trimmed), a
  redundant view removal, not a new functional repair or API change.
- Logs, blockage, retry costs and rejected prompt tuning are in sibling
  moondesk/docs/MOONCODE_SHELL_ROOT_CAUSE_AUDIT_2026-11-07.md. Daemon stopped;
  raw journals remain excluded. Tests and original accepted source preserved.

## Snapshot/round-trip comparison 2026-11-06

- Same historical source-only restoration on main be919a0, existing tests kept.
  One autonomous run, 91539 input/1679 output, ten responses, 169.897 sec:
  one Shell timeout/retry, two edits and one post-edit regression. No repeated
  source/test reads or redundant scratch cleanup. Total input rose 22.5%.
- Final source exactly matches accepted HEAD, independently Native 108/108 and
  pathx JS 12/12. No coordinator business patch, no new business diff or tests.
  All costs retained in sibling moondesk/docs/
  MOONCODE_SNAPSHOT_COST_AUDIT_2026-11-06.md; private daemon stopped.

## Short built-in skill comparison 2026-11-06

- On existing main 5545645, restored only f2cfdd9 path.mbt to reproduce the
  same historical bug, retaining all current assertions including ///. One
  real run, same prompt/model/executor config, no in-run intervention.
  Result: 74750 input/1685 output, eight responses, 134.394 sec. A single edit
  call made two atomic changes; no post-edit test failure. Final source exactly
  matches already-accepted HEAD, so no new business patch is manufactured.
- Model self-test Native 12/12 and 108/108; independent full Native 108/108 and
  pathx JS 12/12. Missing AGENTS and original red test stay in the cost record.
  Its final answer reported clean main without recounting initial repair;
  journal shows the real red -> edit -> green work. Daemon stopped.
- Report: ../moondesk/docs/MOONCODE_SKILL_COST_AUDIT_2026-11-06.md. Context
  improvement came from maintained bundled skill content, not a new truncation
  policy. Raw evidence remains excluded from Git.

## Same-bug cost follow-up 2026-11-06

- Reproduced the historical basename bug by restoring only f2cfdd9's path.mbt
  while preserving main's existing failing assertions; HEAD remained 74ab34f.
  This is a repeat of a real bug, not a newly discovered feature request.
  Two model trials: input 248354/12 responses then 213432/11, final 2144 output
  and 183.982 sec. Both repaired/tested/delivered without in-run takeover.
- Final model output returns the first slash for slash-only basenames, with
  replace_ext unchanged. Relative to already-fixed HEAD this is one logic line;
  relative to restored bug each trial actually used two edits and one post-edit
  regression. Coordinator added one /// -> / assertion during independent
  acceptance, without rewriting implementation. Native 108/108 and JS 12/12.
- Both costs, default IDE fix, snapshot mode correction and remaining skill
  overhead: ../moondesk/docs/MOONCODE_TOKEN_AUDIT_FOLLOWUP_2026-11-06.md.
  Evaluation daemon stopped; raw evidence remains excluded from Git.

## Basename peer-task comparison 2026-11-06

- Coordinator added three failing assertions in the existing basename test:
  docs/// -> docs, 资料/// -> 资料, / -> /. MoonCode on the complete main
  repository authored the implementation, preserved empty/file/single-slash
  and existing multi-root behavior, and kept replace_ext slash-only paths
  unchanged. Three model edits and two post-edit regression failures, then
  actual Native pathx 12/12 and full 108/108; no manual business rewrite.
- First trial exposed opaque timeout-policy errors in Claw/Fort; one runtime
  repair/restart resumed it. Cost 918024 input / 5404 output, 499.657 sec.
  Saved that delivered file, restored only original implementation and reran
  identical prompt/assertions after diagnostic fix. Final delivered file is
  from this second run, not the saved first patch. No in-run intervention;
  16 responses, 382588 input (cached 29568) / 2620 output, 235.327 sec.
- Independent final Native 108/108 and pathx JS 12/12. Public API unchanged;
  info/fmt/whitespace checked. Full audit, both costs and remaining snapshot
  executable-mode noise are in sibling MoonDesk:
  docs/MOONCODE_TOKEN_AUDIT_2026-11-06.md. The evaluation daemon is stopped;
  .moonsuite evidence stays out of Git. Cash fees unknown.

## Actual MoonCode Native delivery 2026-11-06

- MoonCode worked directly in this complete Git checkout, not a core package
  copy. Fixed replace_ext for dotfiles by treating a leading dot as part of
  the name. Coordinator supplied .env/.gitignore failing assertions; model
  added hidden-name-with-suffix assertions. Final implementation was accepted
  without manual revision.
- The tested async/fs tmpdir uses host /tmp regardless of TMPDIR. Five real
  sandbox failures were fixed only in test fixtures using existing
  fsx.mkdtemp + os.tmpdir, with one test-only os import; no new library API.
- Native commands in a private executor HOME need explicit Moon SDK registry
  and direct CLT compiler/ar/SDK environment. See
  ../moonfort/docs/EXECUTOR_CONFIG.md for the existing Shell command. Shell
  assignments do not configure a later semantic moon_cmd invocation.
- Full-repository Native 108/108 and pathx JS 12/12 passed independently. Model
  final run also passed Native 12/12 and full 108/108 before finish. Two earlier
  attempts were cancelled for deployment/runtime problems, not counted as
  successful deliveries. Full record:
  ../moondesk/docs/MOONCODE_LIVE_NATIVE_REPOSITORY_2026-11-06.md.
- All attempts: 49 observed responses, input 2294816 (cached 739712), output
  6350; final attempt 104.580 sec, first submission to final finish 977.635 sec.
  Cash cost unknown. Final run had no in-run steering, business patch or test
  takeover; do not hide earlier coordinator intervention or infer general
  success rates. LocalOs/Degraded, not a full production-isolation claim.
- .moonsuite contains local run evidence; excluded via .git/info/exclude and
  never committed. The evaluation daemon was stopped. Keep journal facts and
  credential-bearing deployment configuration out of Git.

## MoonBit browser catalogs, 2026-12-13

Run the nested module in `scripts` separately from the root native library.
The browser runtime and its driver compile from MoonBit with Rabbita bindings.
Use `String::lexical_compare` when sorting keys or placeholders. The default
string ordering compares length first, changing diagnostic order.
The old checker and the new one both reject `research.field_gapLabel` in the
MoonDesk snapshot and conflicting translations for "Start" in MoonGate.
A successful asset build alone does not establish that the catalog passes.
Some deployed copies have product-specific additions, including MoonRobo's
in-place language switch. Preserve those additions when refreshing assets.
