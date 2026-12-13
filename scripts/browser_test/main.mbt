///|
fn element(id : String) -> @js.Value {
  let doc : @js.Value = @js.globalThis.get_with_string("document")
  doc.apply_with_string("getElementById", [id])
}

///|
fn content(id : String) -> String {
  element(id).get_with_string("textContent")
}

///|
fn main {
  let doc : @js.Value = @js.globalThis.get_with_string("document")
  let ready = fn() {
    let api : @js.Value = @js.globalThis.get_with_string("MoonSuiteI18n")
    let lang : String = api.apply_with_string("locale", FixedArray::make(0, ""))
    let greeting : String = api.apply_with_string("message", ["greeting"])
    let fallback : String = api.apply_with_string("message", ["constructor"])
    let selector : @js.Value = doc.apply_with_string("querySelector", [
      "#moonsuite-language select",
    ])
    let choice : String = selector.get_with_string("value")
    guard lang == choice && fallback == "constructor" else { return }
    let zh = lang == "zh-Hans"
    guard greeting == (if zh { "你好，{name}" } else { "Hello {name}" }) &&
      content("keyed") == (if zh { "你好，Lisa" } else { "Hello Lisa" }) &&
      content("exact") == (if zh { "启动" } else { "Start" }) &&
      content("numeric") == (if zh { "已安装 3 个" } else { "3 installed" }) &&
      content("sentence") == "MoonClaw is not installed" &&
      content("content") == "Start" &&
      content("technical") == "Start" &&
      content("ignored") == "Start" &&
      content("source") == "Start" else {
      return
    }
    let field = element("field")
    let title : String = field.get_with_string("title")
    guard title == (if zh { "你好，Lisa" } else { "Hello Lisa" }) else {
      return
    }
    let _ : @js.Value = element("keyed").apply_with_string("setAttribute", [
      "data-i18n-params", "{\"name\":\"Ada\"}",
    ])
    let node : @js.Value = element("numeric").get_with_string("firstChild")
    node.set_with_string("nodeValue", "4 installed")
    field.set_with_string("placeholder", "Start")
    let created : @js.Value = doc.apply_with_string("createElement", ["p"])
    created.set_with_string("textContent", "7 items")
    let body : @js.Value = doc.get_with_string("body")
    let _ : @js.Value = body.apply_with_string("append", [created])
    let check = fn() {
      let added : String = created.get_with_string("textContent")
      let placeholder : String = field.get_with_string("placeholder")
      if content("keyed") == (if zh { "你好，Ada" } else { "Hello Ada" }) &&
        content("numeric") ==
        (if zh { "已安装 4 个" } else { "4 installed" }) &&
        added == (if zh { "7 项" } else { "7 items" }) &&
        placeholder == (if zh { "启动" } else { "Start" }) {
        body.set_with_string("id", "verified-" + lang)
      }
    }
    let _ : Int32 = @js.globalThis.apply_with_string("setTimeout", [
      @js.Value::cast_from(check),
      @js.Value::cast_from(0),
    ])
  }
  let _ : @js.Value = doc.apply_with_string("addEventListener", [
    @js.Value::cast_from("DOMContentLoaded"),
    @js.Value::cast_from(ready),
  ])
}
