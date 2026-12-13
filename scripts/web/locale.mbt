///|
const COOKIE = "moonsuite_interface_locale"

///|
const STORAGE = "moonsuite.interfaceLocale"

///|
const WINDOW_PREFIX = "moonsuite-locale:"

///|
fn allowed(s : String) -> Bool {
  s == "system" || s == "zh-Hans" || s == "en-US"
}

///|
fn preference() -> String {
  let params : Value = global("URLSearchParams").new([
    prop(global("location"), "search"),
  ])
  let query = text(call(params, "get", [arg("locale")]))
  if allowed(query) {
    return query
  }
  let cookie = text(prop(global("document"), "cookie"))
  for part in cookie.split(";") {
    let trimmed = part.trim()
    if trimmed.has_prefix(COOKIE + "=") {
      let value = trimmed[COOKIE.length() + 1:].to_owned()
      let decoded : Value = @js.Error_::wrap(fn() {
        global("decodeURIComponent").apply([value])
      }) catch {
        _ => arg("")
      }
      if allowed(text(decoded)) {
        return text(decoded)
      }
    }
  }
  let name = text(prop(global("window"), "name"))
  if name.has_prefix(WINDOW_PREFIX) {
    let v = name[WINDOW_PREFIX.length():].to_owned()
    if allowed(v) {
      return v
    }
  }
  let stored : Value = @js.Error_::wrap(fn() {
    call(global("localStorage"), "getItem", [arg(STORAGE)])
  }) catch {
    _ => arg("")
  }
  let s = text(stored)
  if allowed(s) {
    s
  } else {
    "system"
  }
}

///|
fn resolve(pref : String, detected : String) -> String {
  if pref != "system" {
    return pref
  }
  let tag = detected.to_lower().replace_all(old="_", new="-")
  if tag == "zh" ||
    tag.has_prefix("zh-hans") ||
    tag.has_prefix("zh-cn") ||
    tag.has_prefix("zh-sg") {
    "zh-Hans"
  } else {
    "en-US"
  }
}

///|
fn locale() -> String {
  let pref = preference()
  if pref != "system" {
    return pref
  }
  let nav = global("navigator")
  let languages = prop(nav, "languages")
  let first = if absent(languages) {
    ""
  } else {
    text(languages.get_with_index(0))
  }
  resolve(pref, if first != "" { first } else { text(prop(nav, "language")) })
}

///|
fn store(pref : String) -> Unit {
  let value = if allowed(pref) { pref } else { "system" }
  global("document").set_with_string(
    "cookie",
    COOKIE + "=" + value + "; Path=/; Max-Age=31536000; SameSite=Lax",
  )
  let _ : Value = @js.Error_::wrap(fn() {
    call(global("localStorage"), "setItem", [arg(STORAGE), arg(value)])
  }) catch {
    _ => arg("")
  }
  global("window").set_with_string("name", WINDOW_PREFIX + value)
  ignore(call(global("location"), "reload", []))
}
