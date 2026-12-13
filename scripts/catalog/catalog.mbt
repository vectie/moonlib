///|
fn valid_key(key : String) -> Bool {
  let mut separator = true
  let mut first = true
  for c in key {
    if ('a' <= c && c <= 'z') || (!first && digit(c)) {
      separator = false
    } else if !separator && (c == '.' || c == '_' || c == '-') {
      separator = true
    } else {
      return false
    }
    first = false
  }
  !separator
}

///|
pub fn read(
  text : String,
  file : String,
  strict~ : Bool,
) -> Map[String, String] raise {
  guard @json.parse(text) is Object(obj) else {
    fail("\{file}: catalog must be a JSON object")
  }
  let map = Map([])
  for key, value in obj {
    if strict && !valid_key(key) {
      fail(
        "\{file}: invalid semantic message key " + Json::string(key).stringify(),
      )
    }
    guard value is String(s) && (!strict || s != "") else {
      fail("\{file}: \{key} must be a non-empty string")
    }
    map[key] = s
  }
  map
}

///|
fn missing(a : Map[String, String], b : Map[String, String]) -> String {
  let absent = a.keys().filter(k => !b.contains(k)).to_array()
  absent.sort_by(String::lexical_compare)
  if absent.is_empty() {
    "none"
  } else {
    absent.join(", ")
  }
}

///|
pub fn validate(
  dir : String,
  en : Map[String, String],
  zh : Map[String, String],
) -> Unit raise {
  if en.length() != zh.length() || en.keys().any(k => !zh.contains(k)) {
    fail(
      "\{dir}: catalog key mismatch\n  missing in zh-Hans: \{missing(en,zh)}\n  extra in zh-Hans: \{missing(zh,en)}",
    )
  }
  let keys = en.keys().to_array()
  keys.sort_by(String::lexical_compare)
  for key in keys {
    let a = fields(en[key])
    let b = fields(zh[key])
    if a != b {
      fail(
        "\{dir}: placeholder mismatch for \{key}: " +
        a.join(", ") +
        " != " +
        b.join(", "),
      )
    }
  }
  let seen : Map[String, String] = Map([])
  for key in keys {
    let source = en[key]
    if seen.get(source) is Some(old) && zh[old] != zh[key] {
      fail(
        "\{dir}: duplicate English message " +
        Json::string(source).stringify() +
        " has conflicting translations for \{old} and \{key}",
      )
    }
    seen[source] = key
  }
}
