///|
/// Detached signature metadata. Cryptographic verification remains a host
/// responsibility; the metadata and signature artifact are digest-bound here.
#derive(Debug, Eq)
pub struct HandoverSignatureMetadataV1 {
  signer : PrincipalRefV1
  algorithm : String
  key_id : String
  signed_bundle_digest : DigestRefV1
  signature : ContentAddressedEvidenceRefV1
  signed_at : String
}

///|
pub fn handover_signature_metadata_v1(
  signer : PrincipalRefV1,
  algorithm : String,
  key_id : String,
  signed_bundle_digest : String,
  signature_ref : String,
  signature_digest : String,
  signed_at : String,
) -> HandoverSignatureMetadataV1 raise CapabilityContractError {
  if !identifier_component_is_canonical(algorithm) ||
    !identifier_component_is_canonical(key_id) ||
    !wire_timestamp_is_canonical(signed_at) {
    raise InvalidReference("handover signature metadata is not canonical")
  }
  {
    signer,
    algorithm,
    key_id,
    signed_bundle_digest: digest_ref_v1(signed_bundle_digest),
    signature: content_addressed_evidence_ref(signature_ref, signature_digest),
    signed_at,
  }
}

///|
pub fn HandoverSignatureMetadataV1::signer(
  self : HandoverSignatureMetadataV1,
) -> PrincipalRefV1 {
  self.signer
}

///|
pub fn HandoverSignatureMetadataV1::signed_bundle_digest(
  self : HandoverSignatureMetadataV1,
) -> DigestRefV1 {
  self.signed_bundle_digest
}

///|
#derive(ToJson, FromJson)
priv struct HandoverSignatureMetadataWireV1 {
  signer : Json
  algorithm : String
  key_id : String
  signed_subject : String
  signed_digest : String
  signature_ref : String
  signature_digest : String
  signed_at : String
}

///|
fn encode_handover_signature_metadata_v1(
  metadata : HandoverSignatureMetadataV1,
) -> Json {
  HandoverSignatureMetadataWireV1::{
    signer: encode_principal_ref_v1(metadata.signer),
    algorithm: metadata.algorithm,
    key_id: metadata.key_id,
    signed_subject: "bundle-content-digest",
    signed_digest: metadata.signed_bundle_digest.text(),
    signature_ref: metadata.signature.evidence_ref(),
    signature_digest: metadata.signature.evidence_digest(),
    signed_at: metadata.signed_at,
  }.to_json()
}

///|
fn decode_handover_signature_metadata_v1(
  value : Json,
) -> HandoverSignatureMetadataV1 raise CapabilityContractError {
  let wire : HandoverSignatureMetadataWireV1 = decode_wire(
    value, "moonsuite.handover-signature-metadata.v1",
  )
  if wire.signed_subject != "bundle-content-digest" {
    raise InvalidReference(
      "handover signature subject must be the bundle digest",
    )
  }
  handover_signature_metadata_v1(
    decode_principal_ref_v1(wire.signer),
    wire.algorithm,
    wire.key_id,
    wire.signed_digest,
    wire.signature_ref,
    wire.signature_digest,
    wire.signed_at,
  )
}

///|
/// Immutable control envelope around a portable bundle. It requests authority
/// but deliberately contains no grant; import always requires a fresh decision
/// for the exact recipient.
#derive(Debug, Eq)
pub struct HandoverControlEnvelopeV1 {
  handover_id : String
  bundle_digest : DigestRefV1
  source_principal : PrincipalRefV1
  recipient_principal : PrincipalRefV1
  workspace : WorkspaceRefV1
  correlation : CorrelationRefV1
  source_product_id : String
  target_product_id : String
  source_operation : OperationRef
  target_operation : OperationRef
  source_output_schemas : ReadOnlyArray[SchemaRef]
  target_input_schemas : ReadOnlyArray[SchemaRef]
  target_output_schemas : ReadOnlyArray[SchemaRef]
  continuation : HandoverContinuationContextV1
  open_items : ReadOnlyArray[String]
  blockers : ReadOnlyArray[String]
  acceptance_criteria : ReadOnlyArray[String]
  requested_authority : String
  review_required : Bool
  return_destination : String
  quarantine : QuarantineMetadataV1
  signature_metadata : HandoverSignatureMetadataV1?
  created_at : String
  expires_at : String
  envelope_digest : DigestRefV1
}

///|
#derive(ToJson)
priv struct HandoverControlPayloadWireV1 {
  contract_id : String
  handover_id : String
  bundle_digest : String
  source_principal : Json
  recipient_principal : Json
  workspace_ref : Json
  correlation_ref : Json
  source_product_id : String
  target_product_id : String
  source_operation_ref : Json
  target_operation_ref : Json
  source_output_schema_refs : Array[Json]
  target_input_schema_refs : Array[Json]
  target_output_schema_refs : Array[Json]
  continuation_context : Json
  open_items : Array[String]
  blockers : Array[String]
  acceptance_criteria : Array[String]
  requested_authority : String
  fresh_authority_required : Bool
  review_required : Bool
  return_destination : String
  quarantine : Json
  signature_metadata : Json?
  created_at : String
  expires_at : String
}

///|
#derive(ToJson, FromJson)
priv struct HandoverControlWireV1 {
  contract_id : String
  handover_id : String
  bundle_digest : String
  source_principal : Json
  recipient_principal : Json
  workspace_ref : Json
  correlation_ref : Json
  source_product_id : String
  target_product_id : String
  source_operation_ref : Json
  target_operation_ref : Json
  source_output_schema_refs : Array[Json]
  target_input_schema_refs : Array[Json]
  target_output_schema_refs : Array[Json]
  continuation_context : Json
  open_items : Array[String]
  blockers : Array[String]
  acceptance_criteria : Array[String]
  requested_authority : String
  fresh_authority_required : Bool
  review_required : Bool
  return_destination : String
  quarantine : Json
  signature_metadata : Json?
  created_at : String
  expires_at : String
  envelope_digest : String
}

///|
fn handover_control_payload_wire_v1(
  handover_id : String,
  bundle_digest : DigestRefV1,
  source_principal : PrincipalRefV1,
  recipient_principal : PrincipalRefV1,
  workspace : WorkspaceRefV1,
  correlation : CorrelationRefV1,
  source_product_id : String,
  target_product_id : String,
  source_operation : OperationRef,
  target_operation : OperationRef,
  source_output_schemas : Array[SchemaRef],
  target_input_schemas : Array[SchemaRef],
  target_output_schemas : Array[SchemaRef],
  continuation : HandoverContinuationContextV1,
  open_items : Array[String],
  blockers : Array[String],
  acceptance_criteria : Array[String],
  requested_authority : String,
  review_required : Bool,
  return_destination : String,
  quarantine : QuarantineMetadataV1,
  signature_metadata : HandoverSignatureMetadataV1?,
  created_at : String,
  expires_at : String,
) -> HandoverControlPayloadWireV1 {
  {
    contract_id: "moonsuite.handover-control.v1",
    handover_id,
    bundle_digest: bundle_digest.text(),
    source_principal: encode_principal_ref_v1(source_principal),
    recipient_principal: encode_principal_ref_v1(recipient_principal),
    workspace_ref: encode_workspace_ref_v1(workspace),
    correlation_ref: encode_correlation_ref_v1(correlation),
    source_product_id,
    target_product_id,
    source_operation_ref: encode_operation_ref_v1(source_operation),
    target_operation_ref: encode_operation_ref_v1(target_operation),
    source_output_schema_refs: source_output_schemas.map(schema => {
      encode_schema_ref_v1(schema)
    }),
    target_input_schema_refs: target_input_schemas.map(schema => {
      encode_schema_ref_v1(schema)
    }),
    target_output_schema_refs: target_output_schemas.map(schema => {
      encode_schema_ref_v1(schema)
    }),
    continuation_context: encode_handover_continuation_context_v1(continuation),
    open_items,
    blockers,
    acceptance_criteria,
    requested_authority,
    fresh_authority_required: true,
    review_required,
    return_destination,
    quarantine: encode_quarantine_metadata_v1(quarantine),
    signature_metadata: signature_metadata.map(value => {
      encode_handover_signature_metadata_v1(value)
    }),
    created_at,
    expires_at,
  }
}

///|
fn handover_string_list_is_canonical_v1(values : Array[String]) -> Bool {
  let seen : Array[String] = []
  for value in values {
    if value.trim().is_empty() || value.length() > 2048 || seen.contains(value) {
      return false
    }
    seen.push(value)
  }
  true
}

///|
fn handover_schema_list_is_canonical_v1(
  schemas : Array[SchemaRef],
  product_id : String,
) -> Bool {
  if schemas.is_empty() {
    return false
  }
  let seen : Array[String] = []
  for schema in schemas {
    let formatted = schema.format()
    if schema.product_id() != product_id || seen.contains(formatted) {
      return false
    }
    seen.push(formatted)
  }
  true
}

///|
pub fn handover_control_envelope_v1(
  handover_id : String,
  bundle : HandoverBundleV1,
  source_principal : PrincipalRefV1,
  recipient_principal : PrincipalRefV1,
  correlation : CorrelationRefV1,
  source_operation~ : OperationRef,
  target_operation~ : OperationRef,
  source_output_schemas~ : Array[SchemaRef],
  target_input_schemas~ : Array[SchemaRef],
  target_output_schemas~ : Array[SchemaRef],
  continuation~ : HandoverContinuationContextV1,
  open_items~ : Array[String] = [],
  blockers~ : Array[String] = [],
  acceptance_criteria~ : Array[String],
  requested_authority~ : String,
  review_required~ : Bool = true,
  return_destination~ : String,
  quarantine~ : QuarantineMetadataV1,
  signature_metadata? : HandoverSignatureMetadataV1,
  created_at~ : String,
  expires_at~ : String,
) -> HandoverControlEnvelopeV1 raise CapabilityContractError {
  if !identifier_component_is_canonical(handover_id) ||
    source_principal != bundle.created_by ||
    source_principal == recipient_principal ||
    !handover_schema_list_is_canonical_v1(
      source_output_schemas,
      source_operation.product_id(),
    ) ||
    !handover_schema_list_is_canonical_v1(
      target_input_schemas,
      target_operation.product_id(),
    ) ||
    !handover_schema_list_is_canonical_v1(
      target_output_schemas,
      target_operation.product_id(),
    ) ||
    continuation.run_ref != correlation.run_id() ||
    continuation.work_ref != correlation.work_item_id() ||
    continuation.attempt_ref != correlation.attempt_id() ||
    !handover_string_list_is_canonical_v1(open_items) ||
    !handover_string_list_is_canonical_v1(blockers) ||
    acceptance_criteria.is_empty() ||
    !handover_string_list_is_canonical_v1(acceptance_criteria) ||
    !identifier_component_is_canonical(requested_authority) ||
    !evidence_artifact_ref_is_canonical(return_destination) ||
    !wire_timestamp_is_canonical(created_at) ||
    !wire_timestamp_is_canonical(expires_at) ||
    created_at >= expires_at {
    raise InvalidReference("handover control envelope is not canonical")
  }
  if bundle.requires_quarantine() && quarantine.status == NotRequired {
    raise InvalidReference(
      "untrusted or executable content requires quarantine",
    )
  }
  if continuation.checkpoint is Some(checkpoint) &&
    !bundle.entries.any(entry => entry.artifact == checkpoint) {
    raise InvalidReference(
      "continuation checkpoint must be present in the bundle",
    )
  }
  if continuation.previous_handover is Some(previous) &&
    previous.handover_id == handover_id {
    raise InvalidReference("handover cannot cite itself as its predecessor")
  }
  if signature_metadata is Some(signature) &&
    (
      signature.signer != source_principal ||
      signature.signed_at > created_at ||
      signature.signed_bundle_digest != bundle.content_digest
    ) {
    raise InvalidReference(
      "handover signature must bind the source and exact bundle before creation",
    )
  }
  let source_product_id = source_operation.product_id()
  let target_product_id = target_operation.product_id()
  let payload = handover_control_payload_wire_v1(
    handover_id,
    bundle.content_digest,
    source_principal,
    recipient_principal,
    bundle.workspace,
    correlation,
    source_product_id,
    target_product_id,
    source_operation,
    target_operation,
    source_output_schemas,
    target_input_schemas,
    target_output_schemas,
    continuation,
    open_items,
    blockers,
    acceptance_criteria,
    requested_authority,
    review_required,
    return_destination,
    quarantine,
    signature_metadata,
    created_at,
    expires_at,
  )
  let envelope_digest = sha256_digest_ref_v1(
    @utf8.encode(payload.to_json().stringify()),
  )
  {
    handover_id,
    bundle_digest: bundle.content_digest,
    source_principal,
    recipient_principal,
    workspace: bundle.workspace,
    correlation,
    source_product_id,
    target_product_id,
    source_operation,
    target_operation,
    source_output_schemas: ReadOnlyArray::from_array(source_output_schemas),
    target_input_schemas: ReadOnlyArray::from_array(target_input_schemas),
    target_output_schemas: ReadOnlyArray::from_array(target_output_schemas),
    continuation,
    open_items: ReadOnlyArray::from_array(open_items),
    blockers: ReadOnlyArray::from_array(blockers),
    acceptance_criteria: ReadOnlyArray::from_array(acceptance_criteria),
    requested_authority,
    review_required,
    return_destination,
    quarantine,
    signature_metadata,
    created_at,
    expires_at,
    envelope_digest,
  }
}

///|
pub fn HandoverControlEnvelopeV1::handover_id(
  self : HandoverControlEnvelopeV1,
) -> String {
  self.handover_id
}

///|
pub fn HandoverControlEnvelopeV1::bundle_digest(
  self : HandoverControlEnvelopeV1,
) -> DigestRefV1 {
  self.bundle_digest
}

///|
pub fn HandoverControlEnvelopeV1::source_principal(
  self : HandoverControlEnvelopeV1,
) -> PrincipalRefV1 {
  self.source_principal
}

///|
pub fn HandoverControlEnvelopeV1::recipient_principal(
  self : HandoverControlEnvelopeV1,
) -> PrincipalRefV1 {
  self.recipient_principal
}

///|
pub fn HandoverControlEnvelopeV1::workspace(
  self : HandoverControlEnvelopeV1,
) -> WorkspaceRefV1 {
  self.workspace
}

///|
pub fn HandoverControlEnvelopeV1::correlation(
  self : HandoverControlEnvelopeV1,
) -> CorrelationRefV1 {
  self.correlation
}

///|
pub fn HandoverControlEnvelopeV1::source_product_id(
  self : HandoverControlEnvelopeV1,
) -> String {
  self.source_product_id
}

///|
pub fn HandoverControlEnvelopeV1::target_product_id(
  self : HandoverControlEnvelopeV1,
) -> String {
  self.target_product_id
}

///|
pub fn HandoverControlEnvelopeV1::source_operation(
  self : HandoverControlEnvelopeV1,
) -> OperationRef {
  self.source_operation
}

///|
pub fn HandoverControlEnvelopeV1::target_operation(
  self : HandoverControlEnvelopeV1,
) -> OperationRef {
  self.target_operation
}

///|
/// Compatibility alias for callers that previously treated the only operation
/// as the target continuation operation.
pub fn HandoverControlEnvelopeV1::operation(
  self : HandoverControlEnvelopeV1,
) -> OperationRef {
  self.target_operation
}

///|
pub fn HandoverControlEnvelopeV1::source_output_schemas(
  self : HandoverControlEnvelopeV1,
) -> ReadOnlyArray[SchemaRef] {
  self.source_output_schemas
}

///|
pub fn HandoverControlEnvelopeV1::target_input_schemas(
  self : HandoverControlEnvelopeV1,
) -> ReadOnlyArray[SchemaRef] {
  self.target_input_schemas
}

///|
pub fn HandoverControlEnvelopeV1::target_output_schemas(
  self : HandoverControlEnvelopeV1,
) -> ReadOnlyArray[SchemaRef] {
  self.target_output_schemas
}

///|
pub fn HandoverControlEnvelopeV1::continuation(
  self : HandoverControlEnvelopeV1,
) -> HandoverContinuationContextV1 {
  self.continuation
}

///|
pub fn HandoverControlEnvelopeV1::open_items(
  self : HandoverControlEnvelopeV1,
) -> ReadOnlyArray[String] {
  self.open_items
}

///|
pub fn HandoverControlEnvelopeV1::blockers(
  self : HandoverControlEnvelopeV1,
) -> ReadOnlyArray[String] {
  self.blockers
}

///|
pub fn HandoverControlEnvelopeV1::acceptance_criteria(
  self : HandoverControlEnvelopeV1,
) -> ReadOnlyArray[String] {
  self.acceptance_criteria
}

///|
pub fn HandoverControlEnvelopeV1::requested_authority(
  self : HandoverControlEnvelopeV1,
) -> String {
  self.requested_authority
}

///|
pub fn HandoverControlEnvelopeV1::quarantine(
  self : HandoverControlEnvelopeV1,
) -> QuarantineMetadataV1 {
  self.quarantine
}

///|
pub fn HandoverControlEnvelopeV1::review_required(
  self : HandoverControlEnvelopeV1,
) -> Bool {
  self.review_required
}

///|
pub fn HandoverControlEnvelopeV1::return_destination(
  self : HandoverControlEnvelopeV1,
) -> String {
  self.return_destination
}

///|
pub fn HandoverControlEnvelopeV1::signature_metadata(
  self : HandoverControlEnvelopeV1,
) -> HandoverSignatureMetadataV1? {
  self.signature_metadata
}

///|
pub fn HandoverControlEnvelopeV1::created_at(
  self : HandoverControlEnvelopeV1,
) -> String {
  self.created_at
}

///|
pub fn HandoverControlEnvelopeV1::expires_at(
  self : HandoverControlEnvelopeV1,
) -> String {
  self.expires_at
}

///|
pub fn HandoverControlEnvelopeV1::envelope_digest(
  self : HandoverControlEnvelopeV1,
) -> DigestRefV1 {
  self.envelope_digest
}

///|
pub fn encode_handover_control_envelope_v1(
  envelope : HandoverControlEnvelopeV1,
) -> Json {
  let payload = handover_control_payload_wire_v1(
    envelope.handover_id,
    envelope.bundle_digest,
    envelope.source_principal,
    envelope.recipient_principal,
    envelope.workspace,
    envelope.correlation,
    envelope.source_product_id,
    envelope.target_product_id,
    envelope.source_operation,
    envelope.target_operation,
    envelope.source_output_schemas.iter().to_array(),
    envelope.target_input_schemas.iter().to_array(),
    envelope.target_output_schemas.iter().to_array(),
    envelope.continuation,
    envelope.open_items.iter().to_array(),
    envelope.blockers.iter().to_array(),
    envelope.acceptance_criteria.iter().to_array(),
    envelope.requested_authority,
    envelope.review_required,
    envelope.return_destination,
    envelope.quarantine,
    envelope.signature_metadata,
    envelope.created_at,
    envelope.expires_at,
  )
  HandoverControlWireV1::{
    contract_id: payload.contract_id,
    handover_id: payload.handover_id,
    bundle_digest: payload.bundle_digest,
    source_principal: payload.source_principal,
    recipient_principal: payload.recipient_principal,
    workspace_ref: payload.workspace_ref,
    correlation_ref: payload.correlation_ref,
    source_product_id: payload.source_product_id,
    target_product_id: payload.target_product_id,
    source_operation_ref: payload.source_operation_ref,
    target_operation_ref: payload.target_operation_ref,
    source_output_schema_refs: payload.source_output_schema_refs,
    target_input_schema_refs: payload.target_input_schema_refs,
    target_output_schema_refs: payload.target_output_schema_refs,
    continuation_context: payload.continuation_context,
    open_items: payload.open_items,
    blockers: payload.blockers,
    acceptance_criteria: payload.acceptance_criteria,
    requested_authority: payload.requested_authority,
    fresh_authority_required: true,
    review_required: payload.review_required,
    return_destination: payload.return_destination,
    quarantine: payload.quarantine,
    signature_metadata: payload.signature_metadata,
    created_at: payload.created_at,
    expires_at: payload.expires_at,
    envelope_digest: envelope.envelope_digest.text(),
  }.to_json()
}

///|
pub fn decode_handover_control_envelope_v1(
  value : Json,
  bundle : HandoverBundleV1,
) -> HandoverControlEnvelopeV1 raise CapabilityContractError {
  let wire : HandoverControlWireV1 = decode_wire(
    value, "moonsuite.handover-control.v1",
  )
  if wire.contract_id != "moonsuite.handover-control.v1" ||
    !wire.fresh_authority_required {
    raise InvalidReference("unsupported or unsafe handover control contract")
  }
  let envelope = handover_control_envelope_v1(
    wire.handover_id,
    bundle,
    decode_principal_ref_v1(wire.source_principal),
    decode_principal_ref_v1(wire.recipient_principal),
    decode_correlation_ref_v1(wire.correlation_ref),
    source_operation=decode_operation_ref_v1(wire.source_operation_ref),
    target_operation=decode_operation_ref_v1(wire.target_operation_ref),
    source_output_schemas=wire.source_output_schema_refs.map(value => {
      decode_schema_ref_v1(value)
    }),
    target_input_schemas=wire.target_input_schema_refs.map(value => {
      decode_schema_ref_v1(value)
    }),
    target_output_schemas=wire.target_output_schema_refs.map(value => {
      decode_schema_ref_v1(value)
    }),
    continuation=decode_handover_continuation_context_v1(
      wire.continuation_context,
    ),
    open_items=wire.open_items,
    blockers=wire.blockers,
    acceptance_criteria=wire.acceptance_criteria,
    requested_authority=wire.requested_authority,
    review_required=wire.review_required,
    return_destination=wire.return_destination,
    quarantine=decode_quarantine_metadata_v1(wire.quarantine),
    signature_metadata?=wire.signature_metadata.map(value => {
      decode_handover_signature_metadata_v1(value)
    }),
    created_at=wire.created_at,
    expires_at=wire.expires_at,
  )
  if wire.bundle_digest != bundle.content_digest.text() ||
    wire.workspace_ref != encode_workspace_ref_v1(bundle.workspace) ||
    wire.source_product_id != envelope.source_product_id ||
    wire.target_product_id != envelope.target_product_id ||
    wire.envelope_digest != envelope.envelope_digest.text() {
    raise InvalidReference("handover control identity or digest mismatch")
  }
  envelope
}

///|
pub extend HandoverSignatureMetadataV1 with @moonbitlang/core/debug.Debug::{
  to_repr,
}

///|
pub extend HandoverSignatureMetadataV1 with Eq::{not_equal, equal}

///|
pub extend HandoverControlEnvelopeV1 with @moonbitlang/core/debug.Debug::{
  to_repr,
}

///|
pub extend HandoverControlEnvelopeV1 with Eq::{not_equal, equal}

///|
extend HandoverSignatureMetadataWireV1 with ToJson::{to_json}

///|
extend HandoverControlPayloadWireV1 with ToJson::{to_json}

///|
extend HandoverControlWireV1 with ToJson::{to_json}
