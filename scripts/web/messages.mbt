///|
priv struct Template {
  regex : Value
  names : Array[String]
  target : Array[@catalog.Part]
}

///|
priv struct Messages {
  catalogs : Value
  translations : Map[String, String]
  templates : Array[Template]
}

///|
fn compile_template(parts : Array[@catalog.Part], target : String) -> Template {
  let names = []
  let pattern = StringBuilder()
  pattern.write_char('^')
  for part in parts {
    match part {
      Text(s) =>
        for c in s {
          match c {
            '.'
            | '*'
            | '+'
            | '?'
            | '^'
            | '$'
            | '{'
            | '}'
            | '('
            | ')'
            | '|'
            | '['
            | ']'
            | '\\' => pattern.write_char('\\')
            _ => ()
          }
          pattern.write_char(c)
        }
      Field(name) => {
        names.push(name)
        match name {
          "count"
          | "selected"
          | "total"
          | "items"
          | "folders"
          | "files"
          | "ran"
          | "failed" => pattern.write_string("([0-9]+)")
          _ => pattern.write_string("(.+?)")
        }
      }
    }
  }
  pattern.write_char('$')
  let regex : Value = global("RegExp").new([pattern.to_string()])
  { regex, names, target: @catalog.parts(target), }
}

///|
fn messages(catalogs : Value) -> Messages {
  let en = prop(catalogs, "en-US")
  let zh = prop(catalogs, "zh-Hans")
  let templates = []
  let translations = Map([])
  each(call(global("Object"), "keys", [en]), fn(k) {
    let key = text(k)
    let source = text(prop(en, key))
    if own(zh, key) {
      let target = text(prop(zh, key))
      translations[source] = target
      if source.contains("{") {
        let parts = @catalog.parts(source)
        if parts.any(p => p is Field(_)) {
          templates.push(compile_template(parts, target))
        }
      }
    }
  })
  { catalogs, templates, translations, }
}

///|
fn Messages::message(
  self : Messages,
  locale : String,
  key : String,
  params : Value,
) -> String {
  let localized = prop(self.catalogs, locale)
  let en = prop(self.catalogs, "en-US")
  let s = if own(localized, key) {
    text(prop(localized, key))
  } else if own(en, key) {
    text(prop(en, key))
  } else {
    key
  }
  if !s.contains("{") {
    return s
  }
  @catalog.render(@catalog.parts(s), fn(name) {
    if own(params, name) {
      let value : String = global("String").apply([prop(params, name)])
      Some(value)
    } else {
      None
    }
  })
}

///|
fn Messages::lookup(
  self : Messages,
  core : String,
  templates~ : Bool,
) -> String? {
  if self.translations.get(core) is Some(s) {
    return Some(s)
  }
  if templates {
    for t in self.templates {
      let result = call(t.regex, "exec", [arg(core)])
      if !absent(result) {
        let args = Map([])
        for i, name in t.names {
          args[name] = text(result.get_with_index(i + 1))
        }
        return Some(@catalog.render(t.target, name => args.get(name)))
      }
    }
  }
  None
}

///|
fn Messages::translate(
  self : Messages,
  value : String,
  templates~ : Bool,
) -> String {
  let raw = arg(value)
  let core = text(call(raw, "trim", []))
  guard core != "" && self.lookup(core, templates~) is Some(translated) else {
    return value
  }
  let left = value.length() - text(call(raw, "trimStart", [])).length()
  value[:left].to_owned() + translated + value[left + core.length():].to_owned()
}
