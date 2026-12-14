# MoonLib documentation

- [MoonSuite product implementation standard v2](PRODUCT_IMPLEMENTATION_STANDARD_V2.md)
  defines the common repository, interaction, and cross-product conformance
  contract used by second-iteration product work.

- [Product contract](PRODUCT_CONTRACT.md): outcome, boundary, capability
  status, verification and release gates.
- [Architecture](ARCHITECTURE.md): module layout, package dependency layers,
  data flow, and public interface boundaries.
- [Engineering handoff](project/HANDOFF.md): entry points, verification
  commands, and active operational notes.
- [Responsibility and testability](RESPONSIBILITY_AND_TESTABILITY.md): public
  package ownership, promotion rules, and consumer qualification seams.
- [Root README](../README.md) and [中文文档](../README_CN.md): packages and
  integration guidance.
- Generated `pkg.generated.mbti` files: authoritative public MoonBit APIs.
- [Real-repository Native bug delivery](../../moondesk/docs/MOONCODE_LIVE_NATIVE_REPOSITORY_2026-11-06.md)
  records the MoonCode run, independent acceptance and earlier failed-attempt
  costs; [handoff notes](../HANDOFF.md) cover Native test/deployment pitfalls.

MoonLib is a library. It intentionally has no operator, provider, deployment or
domain-policy manual.
