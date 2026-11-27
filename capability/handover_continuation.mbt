///|
/// Bounded ceilings travel with continuation context. Missing dimensions are
/// unsupported rather than unlimited; at least one explicit ceiling is needed.
#derive(Debug, Eq)
pub struct HandoverBudgetCeilingsV1 {
  max_cost_micro_usd : Int64?
  max_runtime_ms : Int64?
  max_tokens : Int64?
  max_artifacts : Int32?
}

///|
pub fn handover_budget_ceilings_v1(
  max_cost_micro_usd? : Int64,
  max_runtime_ms? : Int64,
  max_tokens? : Int64,
  max_artifacts? : Int32,
) -> HandoverBudgetCeilingsV1 raise CapabilityContractError {
  if max_cost_micro_usd is None &&
    max_runtime_ms is None &&
    max_tokens is None &&
    max_artifacts is None {
    raise InvalidReference("handover budget must declare at least one ceiling")
  }
  if (max_cost_micro_usd is Some(value) && value <= 0L) ||
    (max_runtime_ms is Some(value) && value <= 0L) ||
    (max_tokens is Some(value) && value <= 0L) ||
    (max_artifacts is Some(value) && value <= 0) {
    raise InvalidReference("handover budget ceilings must be positive")
  }
  { max_cost_micro_usd, max_runtime_ms, max_tokens, max_artifacts, }
}

///|
pub fn HandoverBudgetCeilingsV1::max_cost_micro_usd(
  self : HandoverBudgetCeilingsV1,
) -> Int64? {
  self.max_cost_micro_usd
}

///|
pub fn HandoverBudgetCeilingsV1::max_runtime_ms(
  self : HandoverBudgetCeilingsV1,
) -> Int64? {
  self.max_runtime_ms
}

///|
pub fn HandoverBudgetCeilingsV1::max_tokens(
  self : HandoverBudgetCeilingsV1,
) -> Int64? {
  self.max_tokens
}

///|
pub fn HandoverBudgetCeilingsV1::max_artifacts(
  self : HandoverBudgetCeilingsV1,
) -> Int32? {
  self.max_artifacts
}

///|
#derive(ToJson, FromJson)
priv struct HandoverBudgetCeilingsWireV1 {
  max_cost_micro_usd : Int64?
  max_runtime_ms : Int64?
  max_tokens : Int64?
  max_artifacts : Int32?
}

///|
fn encode_handover_budget_ceilings_v1(
  ceilings : HandoverBudgetCeilingsV1,
) -> Json {
  HandoverBudgetCeilingsWireV1::{
    max_cost_micro_usd: ceilings.max_cost_micro_usd,
    max_runtime_ms: ceilings.max_runtime_ms,
    max_tokens: ceilings.max_tokens,
    max_artifacts: ceilings.max_artifacts,
  }.to_json()
}

///|
fn decode_handover_budget_ceilings_v1(
  value : Json,
) -> HandoverBudgetCeilingsV1 raise CapabilityContractError {
  let wire : HandoverBudgetCeilingsWireV1 = decode_wire(
    value, "moonsuite.handover-budget-ceilings.v1",
  )
  handover_budget_ceilings_v1(
    max_cost_micro_usd?=wire.max_cost_micro_usd,
    max_runtime_ms?=wire.max_runtime_ms,
    max_tokens?=wire.max_tokens,
    max_artifacts?=wire.max_artifacts,
  )
}

///|
/// Reference to the prior immutable envelope in a continuation chain.
#derive(Debug, Eq)
pub struct PreviousHandoverRefV1 {
  handover_id : String
  envelope_digest : DigestRefV1
}

///|
pub fn previous_handover_ref_v1(
  handover_id : String,
  envelope_digest : String,
) -> PreviousHandoverRefV1 raise CapabilityContractError {
  if !identifier_component_is_canonical(handover_id) {
    raise InvalidReference("previous handover id is not canonical")
  }
  { handover_id, envelope_digest: digest_ref_v1(envelope_digest), }
}

///|
pub fn PreviousHandoverRefV1::handover_id(
  self : PreviousHandoverRefV1,
) -> String {
  self.handover_id
}

///|
pub fn PreviousHandoverRefV1::envelope_digest(
  self : PreviousHandoverRefV1,
) -> DigestRefV1 {
  self.envelope_digest
}

///|
#derive(ToJson, FromJson)
priv struct PreviousHandoverWireV1 {
  handover_id : String
  envelope_digest : String
}

///|
fn encode_previous_handover_ref_v1(reference : PreviousHandoverRefV1) -> Json {
  PreviousHandoverWireV1::{
    handover_id: reference.handover_id,
    envelope_digest: reference.envelope_digest.text(),
  }.to_json()
}

///|
fn decode_previous_handover_ref_v1(
  value : Json,
) -> PreviousHandoverRefV1 raise CapabilityContractError {
  let wire : PreviousHandoverWireV1 = decode_wire(
    value, "moonsuite.previous-handover-ref.v1",
  )
  previous_handover_ref_v1(wire.handover_id, wire.envelope_digest)
}

///|
/// Explicit restart context. It is data, never an authority grant. Consumers
/// must use the named checkpoint and may not infer a broader continuation.
#derive(Debug, Eq)
pub struct HandoverContinuationContextV1 {
  purpose : String
  run_ref : String
  work_ref : String
  stage_ref : String?
  attempt_ref : String?
  checkpoint : ContentAddressedEvidenceRefV1?
  budget_ceilings : HandoverBudgetCeilingsV1?
  compatibility_requirements : ReadOnlyArray[ContractRefV1]
  previous_handover : PreviousHandoverRefV1?
}

///|
pub fn handover_continuation_context_v1(
  purpose : String,
  run_ref : String,
  work_ref : String,
  compatibility_requirements : Array[ContractRefV1],
  stage_ref? : String,
  attempt_ref? : String,
  checkpoint? : ContentAddressedEvidenceRefV1,
  budget_ceilings? : HandoverBudgetCeilingsV1,
  previous_handover? : PreviousHandoverRefV1,
) -> HandoverContinuationContextV1 raise CapabilityContractError {
  if purpose.trim().is_empty() ||
    purpose.length() > 1024 ||
    !portable_correlation_token(run_ref) ||
    !portable_correlation_token(work_ref) ||
    (stage_ref is Some(value) && !portable_correlation_token(value)) ||
    (attempt_ref is Some(value) && !portable_correlation_token(value)) {
    raise InvalidReference("handover continuation context is not canonical")
  }
  let contracts : Array[String] = []
  for requirement in compatibility_requirements {
    let formatted = requirement.format()
    if contracts.contains(formatted) {
      raise InvalidReference(
        "duplicate compatibility requirement: \{formatted}",
      )
    }
    contracts.push(formatted)
  }
  {
    purpose,
    run_ref,
    work_ref,
    stage_ref,
    attempt_ref,
    checkpoint,
    budget_ceilings,
    compatibility_requirements: ReadOnlyArray::from_array(
      compatibility_requirements,
    ),
    previous_handover,
  }
}

///|
pub fn HandoverContinuationContextV1::purpose(
  self : HandoverContinuationContextV1,
) -> String {
  self.purpose
}

///|
pub fn HandoverContinuationContextV1::run_ref(
  self : HandoverContinuationContextV1,
) -> String {
  self.run_ref
}

///|
pub fn HandoverContinuationContextV1::work_ref(
  self : HandoverContinuationContextV1,
) -> String {
  self.work_ref
}

///|
pub fn HandoverContinuationContextV1::stage_ref(
  self : HandoverContinuationContextV1,
) -> String? {
  self.stage_ref
}

///|
pub fn HandoverContinuationContextV1::attempt_ref(
  self : HandoverContinuationContextV1,
) -> String? {
  self.attempt_ref
}

///|
pub fn HandoverContinuationContextV1::checkpoint(
  self : HandoverContinuationContextV1,
) -> ContentAddressedEvidenceRefV1? {
  self.checkpoint
}

///|
pub fn HandoverContinuationContextV1::budget_ceilings(
  self : HandoverContinuationContextV1,
) -> HandoverBudgetCeilingsV1? {
  self.budget_ceilings
}

///|
pub fn HandoverContinuationContextV1::compatibility_requirements(
  self : HandoverContinuationContextV1,
) -> ReadOnlyArray[ContractRefV1] {
  self.compatibility_requirements
}

///|
pub fn HandoverContinuationContextV1::previous_handover(
  self : HandoverContinuationContextV1,
) -> PreviousHandoverRefV1? {
  self.previous_handover
}

///|
#derive(ToJson, FromJson)
priv struct HandoverContinuationContextWireV1 {
  purpose : String
  run_ref : String
  work_ref : String
  stage_ref : String?
  attempt_ref : String?
  checkpoint_ref : String?
  checkpoint_digest : String?
  budget_ceilings : Json?
  compatibility_requirements : Array[Json]
  previous_handover : Json?
}

///|
fn encode_handover_continuation_context_v1(
  context : HandoverContinuationContextV1,
) -> Json {
  HandoverContinuationContextWireV1::{
    purpose: context.purpose,
    run_ref: context.run_ref,
    work_ref: context.work_ref,
    stage_ref: context.stage_ref,
    attempt_ref: context.attempt_ref,
    checkpoint_ref: context.checkpoint.map(value => value.evidence_ref()),
    checkpoint_digest: context.checkpoint.map(value => value.evidence_digest()),
    budget_ceilings: context.budget_ceilings.map(value => {
      encode_handover_budget_ceilings_v1(value)
    }),
    compatibility_requirements: context.compatibility_requirements
    .iter()
    .to_array()
    .map(value => encode_contract_ref_v1(value)),
    previous_handover: context.previous_handover.map(value => {
      encode_previous_handover_ref_v1(value)
    }),
  }.to_json()
}

///|
fn decode_handover_continuation_context_v1(
  value : Json,
) -> HandoverContinuationContextV1 raise CapabilityContractError {
  let wire : HandoverContinuationContextWireV1 = decode_wire(
    value, "moonsuite.handover-continuation-context.v1",
  )
  if (wire.checkpoint_ref is Some(_)) != (wire.checkpoint_digest is Some(_)) {
    raise InvalidReference(
      "checkpoint reference and digest must appear together",
    )
  }
  let checkpoint = match (wire.checkpoint_ref, wire.checkpoint_digest) {
    (Some(reference), Some(digest)) =>
      Some(content_addressed_evidence_ref(reference, digest))
    _ => None
  }
  handover_continuation_context_v1(
    wire.purpose,
    wire.run_ref,
    wire.work_ref,
    wire.compatibility_requirements.map(value => decode_contract_ref_v1(value)),
    stage_ref?=wire.stage_ref,
    attempt_ref?=wire.attempt_ref,
    checkpoint?,
    budget_ceilings?=wire.budget_ceilings.map(value => {
      decode_handover_budget_ceilings_v1(value)
    }),
    previous_handover?=wire.previous_handover.map(value => {
      decode_previous_handover_ref_v1(value)
    }),
  )
}

///|
pub extend HandoverBudgetCeilingsV1 with @moonbitlang/core/debug.Debug::{
  to_repr,
}

///|
pub extend HandoverBudgetCeilingsV1 with Eq::{not_equal, equal}

///|
pub extend PreviousHandoverRefV1 with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend PreviousHandoverRefV1 with Eq::{not_equal, equal}

///|
pub extend HandoverContinuationContextV1 with @moonbitlang/core/debug.Debug::{
  to_repr,
}

///|
pub extend HandoverContinuationContextV1 with Eq::{not_equal, equal}

///|
extend HandoverBudgetCeilingsWireV1 with ToJson::{to_json}

///|
extend PreviousHandoverWireV1 with ToJson::{to_json}

///|
extend HandoverContinuationContextWireV1 with ToJson::{to_json}
