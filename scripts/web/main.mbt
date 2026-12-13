///|
fn install_selector(document : Value, body : Value, chinese : Bool) -> Unit {
  if !absent(call(document, "getElementById", [arg("moonsuite-language")])) {
    return
  }
  let label = call(document, "createElement", [arg("label")])
  label.set_with_string("id", "moonsuite-language")
  let title = if chinese { "界面语言" } else { "Interface language" }
  set_attr(label, "aria-label", title)
  prop(label, "style").set_with_string(
    "cssText", "position:fixed;right:14px;bottom:14px;z-index:2147483647;padding:6px;border:1px solid rgba(148,163,184,.45);border-radius:10px;background:rgba(255,255,255,.94);box-shadow:0 8px 28px rgba(15,23,42,.16)",
  )
  let select = call(document, "createElement", [arg("select")])
  set_attr(select, "aria-label", title)
  prop(select, "style").set_with_string(
    "cssText", "border:0;background:transparent;color:#0f172a;font:600 13px system-ui;cursor:pointer",
  )
  let system = if chinese { "系统语言" } else { "System language" }
  for
    choice in [
      ("system", system),
      ("en-US", "English"),
      ("zh-Hans", "简体中文"),
    ] {
    let option = call(document, "createElement", [arg("option")])
    option.set_with_string("value", choice.0)
    option.set_with_string("textContent", choice.1)
    ignore(call(select, "append", [option]))
  }
  select.set_with_string("value", preference())
  listen(select, "change", fn() { store(text(prop(select, "value"))) })
  ignore(call(label, "append", [select]))
  ignore(call(body, "append", [label]))
}

///|
fn boot(messages : Messages) -> Unit {
  let document = global("document")
  let body = prop(document, "body")
  let html = prop(document, "documentElement")
  let lang = locale()
  global("window").set_with_string("name", WINDOW_PREFIX + preference())
  html.set_with_string("lang", lang)
  html.set_with_string("dir", "ltr")
  if lang == "zh-Hans" {
    prop(body, "style").set_with_string(
      "fontFamily", "'PingFang SC','Microsoft YaHei','Noto Sans CJK SC',system-ui,sans-serif",
    )
  }
  messages.translate_root(body)
  install_selector(document, body, lang == "zh-Hans")
  messages.observe(body)
}

///|
fn main {
  let data = Value::from_json_string("__MOONLIB_CATALOG_V1__") catch {
    _ => return
  }
  let translations = messages(data)
  let api = obj()
  api.set_with_string("locale", locale)
  api.set_with_string("preference", preference)
  api.set_with_string("message", fn(key : String, params : Value) {
    translations.message(locale(), key, params)
  })
  api.set_with_string("translate", fn(root : Value) {
    translations.translate_root(root)
  })
  global("window").set_with_string(
    "MoonSuiteI18n",
    call(global("Object"), "freeze", [api]),
  )
  let document = global("document")
  if text(prop(document, "readyState")) == "loading" {
    listen(document, "DOMContentLoaded", fn() { boot(translations) })
  } else {
    boot(translations)
  }
}
