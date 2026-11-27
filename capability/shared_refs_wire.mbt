///|
#derive(ToJson, FromJson)
priv struct PrincipalRefWireV1 {
  contract_id : String
  principal_id : String
  kind : String
  issuer : String
  subject : String
}

///|
pub fn encode_principal_ref_v1(reference : PrincipalRefV1) -> Json {
  PrincipalRefWireV1::{
    contract_id: "moonsuite.principal-ref.v1",
    principal_id: reference.principal_id,
    kind: reference.kind.id(),
    issuer: reference.issuer,
    subject: reference.subject,
  }.to_json()
}

///|
pub fn decode_principal_ref_v1(
  value : Json,
) -> PrincipalRefV1 raise CapabilityContractError {
  let wire : PrincipalRefWireV1 = decode_wire(
    value, "moonsuite.principal-ref.v1",
  )
  if wire.contract_id != "moonsuite.principal-ref.v1" {
    raise InvalidReference("unsupported principal reference contract")
  }
  principal_ref_v1(
    wire.principal_id,
    principal_kind_v1_from_id(wire.kind),
    wire.issuer,
    wire.subject,
  )
}

///|
#derive(ToJson, FromJson)
priv struct ContractRefWireV1 {
  contract_id : String
  referenced_contract_id : String
  referenced_contract_version : String
}

///|
pub fn encode_contract_ref_v1(reference : ContractRefV1) -> Json {
  ContractRefWireV1::{
    contract_id: "moonsuite.contract-ref.v1",
    referenced_contract_id: reference.contract_id,
    referenced_contract_version: reference.contract_version,
  }.to_json()
}

///|
pub fn decode_contract_ref_v1(
  value : Json,
) -> ContractRefV1 raise CapabilityContractError {
  let wire : ContractRefWireV1 = decode_wire(value, "moonsuite.contract-ref.v1")
  if wire.contract_id != "moonsuite.contract-ref.v1" {
    raise InvalidReference("unsupported contract reference contract")
  }
  contract_ref_v1(wire.referenced_contract_id, wire.referenced_contract_version)
}

///|
#derive(ToJson, FromJson)
priv struct WorkspaceRefWireV1 {
  contract_id : String
  workspace_id : String
  revision : String
  digest : String
}

///|
pub fn encode_workspace_ref_v1(reference : WorkspaceRefV1) -> Json {
  WorkspaceRefWireV1::{
    contract_id: "moonsuite.workspace-ref.v1",
    workspace_id: reference.workspace_id,
    revision: reference.revision,
    digest: reference.digest.text(),
  }.to_json()
}

///|
pub fn decode_workspace_ref_v1(
  value : Json,
) -> WorkspaceRefV1 raise CapabilityContractError {
  let wire : WorkspaceRefWireV1 = decode_wire(
    value, "moonsuite.workspace-ref.v1",
  )
  if wire.contract_id != "moonsuite.workspace-ref.v1" {
    raise InvalidReference("unsupported workspace reference contract")
  }
  workspace_ref_v1(wire.workspace_id, wire.revision, wire.digest)
}

///|
#derive(ToJson, FromJson)
priv struct CorrelationRefWireV1 {
  contract_id : String
  run_id : String
  work_item_id : String
  request_id : String?
  attempt_id : String?
  idempotency_key : String?
}

///|
pub fn encode_correlation_ref_v1(reference : CorrelationRefV1) -> Json {
  CorrelationRefWireV1::{
    contract_id: "moonsuite.correlation-ref.v1",
    run_id: reference.run_id,
    work_item_id: reference.work_item_id,
    request_id: reference.request_id,
    attempt_id: reference.attempt_id,
    idempotency_key: reference.idempotency_key,
  }.to_json()
}

///|
pub fn decode_correlation_ref_v1(
  value : Json,
) -> CorrelationRefV1 raise CapabilityContractError {
  let wire : CorrelationRefWireV1 = decode_wire(
    value, "moonsuite.correlation-ref.v1",
  )
  if wire.contract_id != "moonsuite.correlation-ref.v1" {
    raise InvalidReference("unsupported correlation reference contract")
  }
  correlation_ref_v1(
    wire.run_id,
    wire.work_item_id,
    request_id?=wire.request_id,
    attempt_id?=wire.attempt_id,
    idempotency_key?=wire.idempotency_key,
  )
}

///|
#derive(ToJson, FromJson)
priv struct DigestRefWireV1 {
  contract_id : String
  digest : String
}

///|
pub fn encode_digest_ref_v1(reference : DigestRefV1) -> Json {
  DigestRefWireV1::{
    contract_id: "moonsuite.digest-ref.v1",
    digest: reference.text,
  }.to_json()
}

///|
pub fn decode_digest_ref_v1(
  value : Json,
) -> DigestRefV1 raise CapabilityContractError {
  let wire : DigestRefWireV1 = decode_wire(value, "moonsuite.digest-ref.v1")
  if wire.contract_id != "moonsuite.digest-ref.v1" {
    raise InvalidReference("unsupported digest reference contract")
  }
  digest_ref_v1(wire.digest)
}

///|
#derive(ToJson, FromJson)
priv struct SchemaRefWireV1 {
  contract_id : String
  product_id : String
  schema_id : String
  schema_version : String
}

///|
pub fn encode_schema_ref_v1(reference : SchemaRef) -> Json {
  SchemaRefWireV1::{
    contract_id: "moonsuite.schema-ref.v1",
    product_id: reference.product_id,
    schema_id: reference.schema_id,
    schema_version: reference.schema_version,
  }.to_json()
}

///|
pub fn decode_schema_ref_v1(
  value : Json,
) -> SchemaRef raise CapabilityContractError {
  let wire : SchemaRefWireV1 = decode_wire(value, "moonsuite.schema-ref.v1")
  if wire.contract_id != "moonsuite.schema-ref.v1" {
    raise InvalidReference("unsupported schema reference contract")
  }
  schema_ref(wire.product_id, wire.schema_id, wire.schema_version)
}

///|
#derive(ToJson, FromJson)
priv struct OperationRefWireV1 {
  contract_id : String
  product_id : String
  tool_id : String
  pack_version : String
}

///|
pub fn encode_operation_ref_v1(reference : OperationRef) -> Json {
  OperationRefWireV1::{
    contract_id: "moonsuite.operation-ref.v1",
    product_id: reference.product_id,
    tool_id: reference.tool_id,
    pack_version: reference.pack_version,
  }.to_json()
}

///|
pub fn decode_operation_ref_v1(
  value : Json,
) -> OperationRef raise CapabilityContractError {
  let wire : OperationRefWireV1 = decode_wire(
    value, "moonsuite.operation-ref.v1",
  )
  if wire.contract_id != "moonsuite.operation-ref.v1" {
    raise InvalidReference("unsupported operation reference contract")
  }
  operation_ref(wire.product_id, wire.tool_id, wire.pack_version)
}

///|
#derive(ToJson, FromJson)
priv struct DelegationRefWireV1 {
  contract_id : String
  delegation_id : String
  delegator : Json
  delegate : Json
  digest : String
  parent_digest : String?
}

///|
pub fn encode_delegation_ref_v1(reference : DelegationRefV1) -> Json {
  DelegationRefWireV1::{
    contract_id: "moonsuite.delegation-ref.v1",
    delegation_id: reference.delegation_id,
    delegator: encode_principal_ref_v1(reference.delegator),
    delegate: encode_principal_ref_v1(reference.delegate),
    digest: reference.digest.text(),
    parent_digest: reference.parent_digest.map(value => value.text()),
  }.to_json()
}

///|
pub fn decode_delegation_ref_v1(
  value : Json,
) -> DelegationRefV1 raise CapabilityContractError {
  let wire : DelegationRefWireV1 = decode_wire(
    value, "moonsuite.delegation-ref.v1",
  )
  if wire.contract_id != "moonsuite.delegation-ref.v1" {
    raise InvalidReference("unsupported delegation reference contract")
  }
  delegation_ref_v1(
    wire.delegation_id,
    decode_principal_ref_v1(wire.delegator),
    decode_principal_ref_v1(wire.delegate),
    wire.digest,
    parent_digest?=wire.parent_digest,
  )
}

///|
#derive(ToJson, FromJson)
priv struct AuthorityDecisionRefWireV1 {
  contract_id : String
  decision_id : String
  principal : Json
  digest : String
  decided_at : String
  expires_at : String
}

///|
pub fn encode_authority_decision_ref_v1(
  reference : AuthorityDecisionRefV1,
) -> Json {
  AuthorityDecisionRefWireV1::{
    contract_id: "moonsuite.authority-decision-ref.v1",
    decision_id: reference.decision_id,
    principal: encode_principal_ref_v1(reference.principal),
    digest: reference.digest.text(),
    decided_at: reference.decided_at,
    expires_at: reference.expires_at,
  }.to_json()
}

///|
pub fn decode_authority_decision_ref_v1(
  value : Json,
) -> AuthorityDecisionRefV1 raise CapabilityContractError {
  let wire : AuthorityDecisionRefWireV1 = decode_wire(
    value, "moonsuite.authority-decision-ref.v1",
  )
  if wire.contract_id != "moonsuite.authority-decision-ref.v1" {
    raise InvalidReference("unsupported authority decision reference contract")
  }
  authority_decision_ref_v1(
    wire.decision_id,
    decode_principal_ref_v1(wire.principal),
    wire.digest,
    wire.decided_at,
    wire.expires_at,
  )
}

///|
extend PrincipalRefWireV1 with ToJson::{to_json}

///|
extend ContractRefWireV1 with ToJson::{to_json}

///|
extend WorkspaceRefWireV1 with ToJson::{to_json}

///|
extend CorrelationRefWireV1 with ToJson::{to_json}

///|
extend DigestRefWireV1 with ToJson::{to_json}

///|
extend SchemaRefWireV1 with ToJson::{to_json}

///|
extend OperationRefWireV1 with ToJson::{to_json}

///|
extend DelegationRefWireV1 with ToJson::{to_json}

///|
extend AuthorityDecisionRefWireV1 with ToJson::{to_json}
