///|
pub(all) enum Part {
  Text(String)
  Field(String)
}

///|
fn letter(c : Char) -> Bool {
  ('a' <= c && c <= 'z') || ('A' <= c && c <= 'Z')
}

///|
fn digit(c : Char) -> Bool {
  '0' <= c && c <= '9'
}

///|
/// Split once, preserving malformed fields and all literal text.
pub fn parts(text : String) -> Array[Part] {
  let chars = text.to_array()
  let out = []
  let mut start = 0
  let mut i = 0
  while i + 2 < chars.length() {
    if chars[i] != '{' || !letter(chars[i + 1]) {
      i += 1
      continue
    }
    let mut end = i + 2
    while end < chars.length() &&
          (letter(chars[end]) || digit(chars[end]) || chars[end] == '_') {
      end += 1
    }
    if end < chars.length() && chars[end] == '}' {
      if i > start {
        out.push(Text(String::from_array(chars[start:i])))
      }
      out.push(Field(String::from_array(chars[i + 1:end])))
      start = end + 1
      i = start
    } else {
      i = end
    }
  }
  if start < chars.length() {
    out.push(Text(String::from_array(chars[start:])))
  }
  out
}

///|
/// Interpolate without reinterpreting braces in user-provided values.
pub fn render(template : Array[Part], get : (String) -> String?) -> String {
  let output = StringBuilder()
  for part in template {
    match part {
      Text(s) => output.write_string(s)
      Field(key) => output.write_string(get(key).unwrap_or("{" + key + "}"))
    }
  }
  output.to_string()
}

///|
fn fields(s : String) -> Array[String] {
  let result = []
  for part in parts(s) {
    if part is Field(name) {
      result.push(name)
    }
  }
  result.sort_by(String::lexical_compare)
  result
}
