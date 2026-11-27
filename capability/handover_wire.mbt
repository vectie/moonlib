///|
/// Export classification is descriptive, not an authority grant. Secret bytes
/// are never valid members of a portable handover bundle.
#derive(Debug, Eq)
pub(all) enum ExportClassificationV1 {
  Public
  Internal
  Confidential
  Secret
}

///|
pub fn ExportClassificationV1::id(self : ExportClassificationV1) -> String {
  match self {
    Public => "public"
    Internal => "internal"
    Confidential => "confidential"
    Secret => "secret"
  }
}

///|
fn export_classification_v1_from_id(
  value : String,
) -> ExportClassificationV1 raise CapabilityContractError {
  match value {
    "public" => Public
    "internal" => Internal
    "confidential" => Confidential
    "secret" => Secret
    _ => raise InvalidReference("unsupported export classification: \{value}")
  }
}

///|
/// One content-addressed artifact in a portable handover. The record contains
/// identity and provenance, never the artifact bytes or a credential.
#derive(Debug, Eq)
pub struct HandoverBundleEntryV1 {
  artifact : ContentAddressedEvidenceRefV1
  contract : ContractRefV1
  media_type : String
  classification : ExportClassificationV1
  provenance_digest : DigestRefV1
  untrusted_document : Bool
  executable_content : Bool
}

///|
pub fn handover_bundle_entry_v1(
  artifact_ref : String,
  artifact_digest : String,
  contract : ContractRefV1,
  media_type : String,
  classification : ExportClassificationV1,
  provenance_digest : String,
  untrusted_document~ : Bool = false,
  executable_content~ : Bool = false,
) -> HandoverBundleEntryV1 raise CapabilityContractError {
  if media_type.trim().is_empty() || media_type.length() > 256 {
    raise InvalidReference("handover media type is required")
  }
  if classification == Secret {
    raise InvalidReference("secret artifacts cannot enter a handover bundle")
  }
  {
    artifact: content_addressed_evidence_ref(artifact_ref, artifact_digest),
    contract,
    media_type,
    classification,
    provenance_digest: digest_ref_v1(provenance_digest),
    untrusted_document,
    executable_content,
  }
}

///|
pub fn HandoverBundleEntryV1::artifact(
  self : HandoverBundleEntryV1,
) -> ContentAddressedEvidenceRefV1 {
  self.artifact
}

///|
pub fn HandoverBundleEntryV1::contract(
  self : HandoverBundleEntryV1,
) -> ContractRefV1 {
  self.contract
}

///|
pub fn HandoverBundleEntryV1::classification(
  self : HandoverBundleEntryV1,
) -> ExportClassificationV1 {
  self.classification
}

///|
pub fn HandoverBundleEntryV1::untrusted_document(
  self : HandoverBundleEntryV1,
) -> Bool {
  self.untrusted_document
}

///|
pub fn HandoverBundleEntryV1::executable_content(
  self : HandoverBundleEntryV1,
) -> Bool {
  self.executable_content
}

///|
#derive(ToJson, FromJson)
priv struct HandoverBundleEntryWireV1 {
  artifact_ref : String
  artifact_digest : String
  contract_ref : Json
  media_type : String
  classification : String
  provenance_digest : String
  untrusted_document : Bool
  executable_content : Bool
}

///|
fn handover_bundle_entry_wire_v1(
  entry : HandoverBundleEntryV1,
) -> HandoverBundleEntryWireV1 {
  {
    artifact_ref: entry.artifact.evidence_ref(),
    artifact_digest: entry.artifact.evidence_digest(),
    contract_ref: encode_contract_ref_v1(entry.contract),
    media_type: entry.media_type,
    classification: entry.classification.id(),
    provenance_digest: entry.provenance_digest.text(),
    untrusted_document: entry.untrusted_document,
    executable_content: entry.executable_content,
  }
}

///|
fn decode_handover_bundle_entry_v1(
  value : Json,
) -> HandoverBundleEntryV1 raise CapabilityContractError {
  let wire : HandoverBundleEntryWireV1 = decode_wire(
    value, "moonsuite.handover-bundle-entry.v1",
  )
  handover_bundle_entry_v1(
    wire.artifact_ref,
    wire.artifact_digest,
    decode_contract_ref_v1(wire.contract_ref),
    wire.media_type,
    export_classification_v1_from_id(wire.classification),
    wire.provenance_digest,
    untrusted_document=wire.untrusted_document,
    executable_content=wire.executable_content,
  )
}

///|
#derive(ToJson)
priv struct HandoverBundlePayloadWireV1 {
  contract_id : String
  bundle_id : String
  workspace_ref : Json
  created_by : Json
  entries : Array[HandoverBundleEntryWireV1]
  excluded_secret_refs : Array[String]
  created_at : String
}

///|
#derive(ToJson, FromJson)
priv struct HandoverBundleWireV1 {
  contract_id : String
  bundle_id : String
  workspace_ref : Json
  created_by : Json
  entries : Array[HandoverBundleEntryWireV1]
  excluded_secret_refs : Array[String]
  created_at : String
  content_digest : String
}

///|
/// Immutable, content-addressed portable bundle manifest. Repeated construction
/// from the same normalized fields produces the same digest.
#derive(Debug, Eq)
pub struct HandoverBundleV1 {
  bundle_id : String
  workspace : WorkspaceRefV1
  created_by : PrincipalRefV1
  entries : ReadOnlyArray[HandoverBundleEntryV1]
  excluded_secret_refs : ReadOnlyArray[String]
  created_at : String
  content_digest : DigestRefV1
}

///|
fn handover_bundle_payload_wire_v1(
  bundle_id : String,
  workspace : WorkspaceRefV1,
  created_by : PrincipalRefV1,
  entries : Array[HandoverBundleEntryV1],
  excluded_secret_refs : Array[String],
  created_at : String,
) -> HandoverBundlePayloadWireV1 {
  {
    contract_id: "moonsuite.handover-bundle.v1",
    bundle_id,
    workspace_ref: encode_workspace_ref_v1(workspace),
    created_by: encode_principal_ref_v1(created_by),
    entries: entries.map(entry => handover_bundle_entry_wire_v1(entry)),
    excluded_secret_refs,
    created_at,
  }
}

///|
fn validate_handover_bundle_inputs_v1(
  bundle_id : String,
  entries : Array[HandoverBundleEntryV1],
  excluded_secret_refs : Array[String],
  created_at : String,
) -> Unit raise CapabilityContractError {
  if !identifier_component_is_canonical(bundle_id) ||
    !wire_timestamp_is_canonical(created_at) ||
    entries.is_empty() {
    raise InvalidReference(
      "handover bundle identity, timestamp, and entries are required",
    )
  }
  let artifact_refs : Array[String] = []
  for entry in entries {
    let artifact_ref = entry.artifact.evidence_ref()
    if artifact_refs.contains(artifact_ref) {
      raise InvalidReference("duplicate handover artifact: \{artifact_ref}")
    }
    artifact_refs.push(artifact_ref)
    if entry.classification == Secret {
      raise InvalidReference("secret artifacts cannot enter a handover bundle")
    }
  }
  if has_duplicate(excluded_secret_refs) ||
    excluded_secret_refs.any(value => value.trim().is_empty()) {
    raise InvalidReference(
      "excluded secret references must be unique non-empty labels",
    )
  }
}

///|
pub fn handover_bundle_v1(
  bundle_id : String,
  workspace : WorkspaceRefV1,
  created_by : PrincipalRefV1,
  entries : Array[HandoverBundleEntryV1],
  excluded_secret_refs~ : Array[String] = [],
  created_at~ : String,
) -> HandoverBundleV1 raise CapabilityContractError {
  validate_handover_bundle_inputs_v1(
    bundle_id, entries, excluded_secret_refs, created_at,
  )
  let payload = handover_bundle_payload_wire_v1(
    bundle_id, workspace, created_by, entries, excluded_secret_refs, created_at,
  )
  let content_digest = sha256_digest_ref_v1(
    @utf8.encode(payload.to_json().stringify()),
  )
  {
    bundle_id,
    workspace,
    created_by,
    entries: ReadOnlyArray::from_array(entries),
    excluded_secret_refs: ReadOnlyArray::from_array(excluded_secret_refs),
    created_at,
    content_digest,
  }
}

///|
pub fn HandoverBundleV1::bundle_id(self : HandoverBundleV1) -> String {
  self.bundle_id
}

///|
pub fn HandoverBundleV1::workspace(self : HandoverBundleV1) -> WorkspaceRefV1 {
  self.workspace
}

///|
pub fn HandoverBundleV1::created_by(self : HandoverBundleV1) -> PrincipalRefV1 {
  self.created_by
}

///|
pub fn HandoverBundleV1::entries(
  self : HandoverBundleV1,
) -> ReadOnlyArray[HandoverBundleEntryV1] {
  self.entries
}

///|
pub fn HandoverBundleV1::excluded_secret_refs(
  self : HandoverBundleV1,
) -> ReadOnlyArray[String] {
  self.excluded_secret_refs
}

///|
pub fn HandoverBundleV1::content_digest(self : HandoverBundleV1) -> DigestRefV1 {
  self.content_digest
}

///|
pub fn HandoverBundleV1::requires_quarantine(self : HandoverBundleV1) -> Bool {
  self.entries.any(entry => entry.untrusted_document || entry.executable_content)
}

///|
pub fn encode_handover_bundle_v1(bundle : HandoverBundleV1) -> Json {
  HandoverBundleWireV1::{
    contract_id: "moonsuite.handover-bundle.v1",
    bundle_id: bundle.bundle_id,
    workspace_ref: encode_workspace_ref_v1(bundle.workspace),
    created_by: encode_principal_ref_v1(bundle.created_by),
    entries: bundle.entries
    .iter()
    .to_array()
    .map(entry => handover_bundle_entry_wire_v1(entry)),
    excluded_secret_refs: bundle.excluded_secret_refs.iter().to_array(),
    created_at: bundle.created_at,
    content_digest: bundle.content_digest.text(),
  }.to_json()
}

///|
pub fn decode_handover_bundle_v1(
  value : Json,
) -> HandoverBundleV1 raise CapabilityContractError {
  let wire : HandoverBundleWireV1 = decode_wire(
    value, "moonsuite.handover-bundle.v1",
  )
  if wire.contract_id != "moonsuite.handover-bundle.v1" {
    raise InvalidReference("unsupported handover bundle contract")
  }
  let bundle = handover_bundle_v1(
    wire.bundle_id,
    decode_workspace_ref_v1(wire.workspace_ref),
    decode_principal_ref_v1(wire.created_by),
    wire.entries.map(entry => decode_handover_bundle_entry_v1(entry.to_json())),
    excluded_secret_refs=wire.excluded_secret_refs,
    created_at=wire.created_at,
  )
  if bundle.content_digest.text() != wire.content_digest {
    raise InvalidReference("handover bundle content digest mismatch")
  }
  bundle
}

///|
pub extend ExportClassificationV1 with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend ExportClassificationV1 with Eq::{not_equal, equal}

///|
pub extend HandoverBundleEntryV1 with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend HandoverBundleEntryV1 with Eq::{not_equal, equal}

///|
pub extend HandoverBundleV1 with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend HandoverBundleV1 with Eq::{not_equal, equal}

///|
extend HandoverBundlePayloadWireV1 with ToJson::{to_json}

///|
extend HandoverBundleWireV1 with ToJson::{to_json}

///|
extend HandoverBundleEntryWireV1 with ToJson::{to_json}
