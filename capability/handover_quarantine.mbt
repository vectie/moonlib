///|
#derive(Debug, Eq)
pub(all) enum QuarantineStatusV1 {
  NotRequired
  Pending
  Cleared
  Rejected
}

///|
pub fn QuarantineStatusV1::id(self : QuarantineStatusV1) -> String {
  match self {
    NotRequired => "not-required"
    Pending => "pending"
    Cleared => "cleared"
    Rejected => "rejected"
  }
}

///|
fn quarantine_status_v1_from_id(
  value : String,
) -> QuarantineStatusV1 raise CapabilityContractError {
  match value {
    "not-required" => NotRequired
    "pending" => Pending
    "cleared" => Cleared
    "rejected" => Rejected
    _ => raise InvalidReference("unsupported quarantine status: \{value}")
  }
}

///|
#derive(Debug, Eq)
pub struct QuarantineMetadataV1 {
  status : QuarantineStatusV1
  evidence_refs : ReadOnlyArray[ContentAddressedEvidenceRefV1]
  reason : String
}

///|
pub fn quarantine_metadata_v1(
  status : QuarantineStatusV1,
  evidence_refs~ : Array[ContentAddressedEvidenceRefV1] = [],
  reason~ : String = "",
) -> QuarantineMetadataV1 raise CapabilityContractError {
  if status == Cleared && evidence_refs.is_empty() {
    raise InvalidReference("cleared quarantine requires evidence")
  }
  if status == Rejected && reason.trim().is_empty() {
    raise InvalidReference("rejected quarantine requires a reason")
  }
  { status, evidence_refs: ReadOnlyArray::from_array(evidence_refs), reason, }
}

///|
pub fn QuarantineMetadataV1::status(
  self : QuarantineMetadataV1,
) -> QuarantineStatusV1 {
  self.status
}

///|
pub fn QuarantineMetadataV1::evidence_refs(
  self : QuarantineMetadataV1,
) -> ReadOnlyArray[ContentAddressedEvidenceRefV1] {
  self.evidence_refs
}

///|
#derive(ToJson, FromJson)
priv struct QuarantineMetadataWireV1 {
  status : String
  evidence_refs : Array[Json]
  reason : String
}

///|
pub fn encode_quarantine_metadata_v1(metadata : QuarantineMetadataV1) -> Json {
  QuarantineMetadataWireV1::{
    status: metadata.status.id(),
    evidence_refs: metadata.evidence_refs
    .iter()
    .to_array()
    .map(reference => {
      "evidence_ref": reference.evidence_ref(),
      "evidence_digest": reference.evidence_digest(),
    }),
    reason: metadata.reason,
  }.to_json()
}

///|
pub fn decode_quarantine_metadata_v1(
  value : Json,
) -> QuarantineMetadataV1 raise CapabilityContractError {
  let wire : QuarantineMetadataWireV1 = decode_wire(
    value, "moonsuite.quarantine-metadata.v1",
  )
  let evidence : Array[ContentAddressedEvidenceRefV1] = []
  for item in wire.evidence_refs {
    guard item
      is {
        "evidence_ref": String(reference),
        "evidence_digest": String(digest),
        ..
      } else {
      raise InvalidReference("invalid quarantine evidence reference")
    }
    evidence.push(content_addressed_evidence_ref(reference, digest))
  }
  quarantine_metadata_v1(
    quarantine_status_v1_from_id(wire.status),
    evidence_refs=evidence,
    reason=wire.reason,
  )
}

///|
pub extend QuarantineStatusV1 with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend QuarantineStatusV1 with Eq::{not_equal, equal}

///|
pub extend QuarantineMetadataV1 with @moonbitlang/core/debug.Debug::{to_repr}

///|
pub extend QuarantineMetadataV1 with Eq::{not_equal, equal}

///|
extend QuarantineMetadataWireV1 with ToJson::{to_json}
