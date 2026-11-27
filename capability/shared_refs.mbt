///|
/// The kind of principal that performed or received a governed action.
/// Authentication and authorization remain host responsibilities; this enum
/// only prevents humans, agents, and services from being conflated on wire.
#derive(Debug, Eq)
pub(all) enum PrincipalKindV1 {
  Human
  Agent
  Service
}

///|
pub fn PrincipalKindV1::id(self : PrincipalKindV1) -> String {
  match self {
    Human => "human"
    Agent => "agent"
    Service => "service"
  }
}

///|
fn principal_kind_v1_from_id(
  value : String,
) -> PrincipalKindV1 raise CapabilityContractError {
  match value {
    "human" => Human
    "agent" => Agent
    "service" => Service
    _ => raise InvalidReference("unsupported principal kind: \{value}")
  }
}

///|
/// A validated identity for a human, agent, or service. The issuer/subject pair
/// is retained separately from the suite-local id so a UI label can never be
/// mistaken for authenticated identity.
#derive(Debug, Eq)
pub struct PrincipalRefV1 {
  principal_id : String
  kind : PrincipalKindV1
  issuer : String
  subject : String
}

///|
pub fn principal_ref_v1(
  principal_id : String,
  kind : PrincipalKindV1,
  issuer : String,
  subject : String,
) -> PrincipalRefV1 raise CapabilityContractError {
  if !identifier_component_is_canonical(principal_id) ||
    !identifier_component_is_canonical(issuer) ||
    !identifier_component_is_canonical(subject) {
    raise InvalidReference("principal reference is not canonical")
  }
  { principal_id, kind, issuer, subject, }
}

///|
pub fn PrincipalRefV1::principal_id(self : PrincipalRefV1) -> String {
  self.principal_id
}

///|
pub fn PrincipalRefV1::kind(self : PrincipalRefV1) -> PrincipalKindV1 {
  self.kind
}

///|
pub fn PrincipalRefV1::issuer(self : PrincipalRefV1) -> String {
  self.issuer
}

///|
pub fn PrincipalRefV1::subject(self : PrincipalRefV1) -> String {
  self.subject
}

///|
pub fn PrincipalRefV1::canonical_text(self : PrincipalRefV1) -> String {
  "\{self.kind.id()}|\{self.principal_id}|\{self.issuer}|\{self.subject}"
}

///|
/// A validated SHA-256 identity. The bytes are not trusted merely because a
/// digest is well formed; consumers still verify the referenced bytes.
#derive(Debug, Eq, Compare, Hash)
pub struct DigestRefV1 {
  text : String
}

///|
pub fn digest_ref_v1(
  value : String,
) -> DigestRefV1 raise CapabilityContractError {
  if !sha256_digest_is_canonical(value) {
    raise InvalidReference("digest must be lowercase sha256")
  }
  { text: value, }
}

///|
pub fn DigestRefV1::text(self : DigestRefV1) -> String {
  self.text
}

///|
fn shared_hex_digit(value : Int32) -> Char {
  if value < 10 {
    ('0'.to_int() + value).unsafe_to_char()
  } else {
    ('a'.to_int() + value - 10).unsafe_to_char()
  }
}

///|
pub fn sha256_digest_ref_v1(bytes : Bytes) -> DigestRefV1 {
  let digest = @crypto.sha256(bytes)
  let builder = StringBuilder()
  builder.write_string("sha256:")
  for byte in digest {
    let value = byte.to_int()
    builder.write_char(shared_hex_digit(value / 16))
    builder.write_char(shared_hex_digit(value % 16))
  }
  { text: builder.to_string(), }
}

///|
/// A versioned contract identity distinct from an operation or schema.
#derive(Debug, Eq)
pub struct ContractRefV1 {
  contract_id : String
  contract_version : String
}

///|
pub fn contract_ref_v1(
  contract_id : String,
  contract_version : String,
) -> ContractRefV1 raise CapabilityContractError {
  if !identifier_component_is_canonical(contract_id) ||
    !semantic_version_is_canonical(contract_version) {
    raise InvalidReference("contract reference is not canonical")
  }
  { contract_id, contract_version, }
}

///|
pub fn ContractRefV1::contract_id(self : ContractRefV1) -> String {
  self.contract_id
}

///|
pub fn ContractRefV1::contract_version(self : ContractRefV1) -> String {
  self.contract_version
}

///|
pub fn ContractRefV1::format(self : ContractRefV1) -> String {
  "\{self.contract_id}@\{self.contract_version}"
}

///|
/// A content-bound workspace identity. It does not grant access to the path.
#derive(Debug, Eq)
pub struct WorkspaceRefV1 {
  workspace_id : String
  revision : String
  digest : DigestRefV1
}

///|
pub fn workspace_ref_v1(
  workspace_id : String,
  revision : String,
  digest : String,
) -> WorkspaceRefV1 raise CapabilityContractError {
  if !identifier_component_is_canonical(workspace_id) ||
    !identifier_component_is_canonical(revision) {
    raise InvalidReference("workspace identity is not canonical")
  }
  { workspace_id, revision, digest: digest_ref_v1(digest), }
}

///|
pub fn WorkspaceRefV1::workspace_id(self : WorkspaceRefV1) -> String {
  self.workspace_id
}

///|
pub fn WorkspaceRefV1::revision(self : WorkspaceRefV1) -> String {
  self.revision
}

///|
pub fn WorkspaceRefV1::digest(self : WorkspaceRefV1) -> DigestRefV1 {
  self.digest
}

///|
pub fn WorkspaceRefV1::canonical_text(self : WorkspaceRefV1) -> String {
  "\{self.workspace_id}|\{self.revision}|\{self.digest.text()}"
}

///|
fn portable_correlation_token(value : String) -> Bool {
  !value.is_empty() &&
  value.length() <= 512 &&
  value
  .iter()
  .all(fn(char) {
    char.is_ascii_alphabetic() ||
    char.is_ascii_digit() ||
    char == '.' ||
    char == '-' ||
    char == '_' ||
    char == ':' ||
    char == '/' ||
    char == '@'
  })
}

///|
/// Exact cross-product correlation. Empty optional identities are represented
/// as `None`, never as magic empty strings.
#derive(Debug, Eq)
pub struct CorrelationRefV1 {
  run_id : String
  work_item_id : String
  request_id : String?
  attempt_id : String?
  idempotency_key : String?
}

///|
pub fn correlation_ref_v1(
  run_id : String,
  work_item_id : String,
  request_id? : String,
  attempt_id? : String,
  idempotency_key? : String,
) -> CorrelationRefV1 raise CapabilityContractError {
  let required = [run_id, work_item_id]
  if required.any(value => !portable_correlation_token(value)) ||
    [request_id, attempt_id, idempotency_key].any(value => {
      value is Some(token) && !portable_correlation_token(token)
    }) {
    raise InvalidReference("correlation reference is not canonical")
  }
  { run_id, work_item_id, request_id, attempt_id, idempotency_key, }
}

///|
pub fn CorrelationRefV1::run_id(self : CorrelationRefV1) -> String {
  self.run_id
}

///|
pub fn CorrelationRefV1::work_item_id(self : CorrelationRefV1) -> String {
  self.work_item_id
}

///|
pub fn CorrelationRefV1::request_id(self : CorrelationRefV1) -> String? {
  self.request_id
}

///|
pub fn CorrelationRefV1::attempt_id(self : CorrelationRefV1) -> String? {
  self.attempt_id
}

///|
pub fn CorrelationRefV1::idempotency_key(self : CorrelationRefV1) -> String? {
  self.idempotency_key
}

///|
pub fn CorrelationRefV1::canonical_text(self : CorrelationRefV1) -> String {
  let request = self.request_id.unwrap_or("-")
  let attempt = self.attempt_id.unwrap_or("-")
  let idempotency = self.idempotency_key.unwrap_or("-")
  "\{self.run_id}|\{self.work_item_id}|\{request}|\{attempt}|\{idempotency}"
}

///|
/// Reference to an immutable, content-bound delegation. Scope and budgets live
/// in the owning runtime record; this shared value only preserves the chain.
#derive(Debug, Eq)
pub struct DelegationRefV1 {
  delegation_id : String
  delegator : PrincipalRefV1
  delegate : PrincipalRefV1
  digest : DigestRefV1
  parent_digest : DigestRefV1?
}

///|
pub fn delegation_ref_v1(
  delegation_id : String,
  delegator : PrincipalRefV1,
  delegate : PrincipalRefV1,
  digest : String,
  parent_digest? : String,
) -> DelegationRefV1 raise CapabilityContractError {
  if !identifier_component_is_canonical(delegation_id) || delegator == delegate {
    raise InvalidReference("delegation identity is not canonical")
  }
  {
    delegation_id,
    delegator,
    delegate,
    digest: digest_ref_v1(digest),
    parent_digest: match parent_digest {
      Some(value) => Some(digest_ref_v1(value))
      None => None
    },
  }
}

///|
pub fn DelegationRefV1::delegation_id(self : DelegationRefV1) -> String {
  self.delegation_id
}

///|
pub fn DelegationRefV1::delegator(self : DelegationRefV1) -> PrincipalRefV1 {
  self.delegator
}

///|
pub fn DelegationRefV1::delegate(self : DelegationRefV1) -> PrincipalRefV1 {
  self.delegate
}

///|
pub fn DelegationRefV1::digest(self : DelegationRefV1) -> DigestRefV1 {
  self.digest
}

///|
pub fn DelegationRefV1::parent_digest(self : DelegationRefV1) -> DigestRefV1? {
  self.parent_digest
}

///|
/// Reference to a fresh authority decision. A handover may cite an older
/// decision as evidence, but an importing runtime must require a decision that
/// names its own receiver principal and remains unexpired.
#derive(Debug, Eq)
pub struct AuthorityDecisionRefV1 {
  decision_id : String
  principal : PrincipalRefV1
  digest : DigestRefV1
  decided_at : String
  expires_at : String
}

///|
pub fn authority_decision_ref_v1(
  decision_id : String,
  principal : PrincipalRefV1,
  digest : String,
  decided_at : String,
  expires_at : String,
) -> AuthorityDecisionRefV1 raise CapabilityContractError {
  if !identifier_component_is_canonical(decision_id) ||
    !wire_timestamp_is_canonical(decided_at) ||
    !wire_timestamp_is_canonical(expires_at) ||
    decided_at >= expires_at {
    raise InvalidReference("authority decision reference is not canonical")
  }
  {
    decision_id,
    principal,
    digest: digest_ref_v1(digest),
    decided_at,
    expires_at,
  }
}

///|
pub fn AuthorityDecisionRefV1::decision_id(
  self : AuthorityDecisionRefV1,
) -> String {
  self.decision_id
}

///|
pub fn AuthorityDecisionRefV1::principal(
  self : AuthorityDecisionRefV1,
) -> PrincipalRefV1 {
  self.principal
}

///|
pub fn AuthorityDecisionRefV1::digest(
  self : AuthorityDecisionRefV1,
) -> DigestRefV1 {
  self.digest
}

///|
pub fn AuthorityDecisionRefV1::decided_at(
  self : AuthorityDecisionRefV1,
) -> String {
  self.decided_at
}

///|
pub fn AuthorityDecisionRefV1::expires_at(
  self : AuthorityDecisionRefV1,
) -> String {
  self.expires_at
}

///|
pub fn AuthorityDecisionRefV1::is_fresh_for(
  self : AuthorityDecisionRefV1,
  principal : PrincipalRefV1,
  at : String,
) -> Bool {
  self.principal == principal &&
  wire_timestamp_is_canonical(at) &&
  self.decided_at <= at &&
  at < self.expires_at
}

///|
pub extend PrincipalKindV1 with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend PrincipalKindV1 with Eq::{not_equal, equal}

///|
pub extend PrincipalRefV1 with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend PrincipalRefV1 with Eq::{not_equal, equal}

///|
pub extend DigestRefV1 with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend DigestRefV1 with Eq::{not_equal, equal}

///|
pub extend DigestRefV1 with Compare::{op_lt, op_le, op_ge, compare, op_gt}

///|
pub extend DigestRefV1 with Hash::{hash, hash_combine}

///|
pub extend ContractRefV1 with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend ContractRefV1 with Eq::{not_equal, equal}

///|
pub extend WorkspaceRefV1 with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend WorkspaceRefV1 with Eq::{not_equal, equal}

///|
pub extend CorrelationRefV1 with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend CorrelationRefV1 with Eq::{not_equal, equal}

///|
pub extend DelegationRefV1 with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend DelegationRefV1 with Eq::{not_equal, equal}

///|
pub extend AuthorityDecisionRefV1 with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend AuthorityDecisionRefV1 with Eq::{not_equal, equal}
