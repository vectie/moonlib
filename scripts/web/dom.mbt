///|
const EXCLUDED = "[data-i18n-scope=\"content\"],[data-i18n-scope=\"technical\"],[translate=\"no\"]"

///|
const KEYED = "[data-i18n],[data-i18n-placeholder],[data-i18n-title],[data-i18n-aria-label]"

///|
const ATTRIBUTES = "[placeholder],[title],[aria-label]"

///|
fn within(element : Value, selector : String) -> Bool {
  !absent(call(element, "closest", [arg(selector)]))
}

///|
fn for_matching(root : Value, selector : String, f : (Value) -> Unit) -> Unit {
  each(call(root, "querySelectorAll", [arg(selector)]), fn(node) {
    if !within(node, EXCLUDED) {
      f(node)
    }
  })
  if call(root, "matches", [arg(selector)]).cast() {
    f(root)
  }
}

///|
fn Messages::keyed(self : Messages, element : Value, lang : String) -> Unit {
  let raw = attr(element, "data-i18n-params")
  let params = if raw == "" {
    obj()
  } else {
    Value::from_json_string(raw) catch {
      _ => obj()
    }
  }
  let key = attr(element, "data-i18n")
  if key != "" {
    let s = self.message(lang, key, params)
    if text(prop(element, "textContent")) != s {
      element.set_with_string("textContent", s)
    }
  }
  for name in ["placeholder", "title", "aria-label"] {
    let field = attr(element, "data-i18n-" + name)
    if field != "" {
      set_attr(element, name, self.message(lang, field, params))
    }
  }
}

///|
fn Messages::translate_root(self : Messages, root : Value) -> Unit {
  if absent(root) || within(root, EXCLUDED) {
    return
  }
  let lang = locale()
  for_matching(root, KEYED, el => self.keyed(el, lang))
  if lang != "zh-Hans" {
    return
  }
  let walker = call(global("document"), "createTreeWalker", [root, arg(4)])
  let mut node = call(walker, "nextNode", [])
  while !absent(node) {
    let parent = prop(node, "parentElement")
    if !absent(parent) &&
      !within(parent, EXCLUDED + ",[data-i18n],script,style,code,pre,textarea") {
      let s = text(prop(node, "nodeValue"))
      let replacement = self.translate(s, templates=true)
      if replacement != s {
        node.set_with_string("nodeValue", replacement)
      }
    }
    node = call(walker, "nextNode", [])
  }
  for_matching(root, ATTRIBUTES, fn(el) {
    for name in ["placeholder", "title", "aria-label"] {
      let s = attr(el, name)
      if s != "" && attr(el, "data-i18n-" + name) == "" {
        set_attr(el, name, self.translate(s, templates=false))
      }
    }
  })
}

///|
fn Messages::observe(self : Messages, body : Value) -> Unit {
  let observer : Value = global("MutationObserver").new([
    fn(records : Value) {
      each(records, fn(record) {
        let target = prop(record, "target")
        match text(prop(record, "type")) {
          "childList" =>
            each(prop(record, "addedNodes"), fn(node) {
              let kind : Int32 = node.get_with_string("nodeType")
              if kind == 1 {
                self.translate_root(node)
              }
              if kind == 3 {
                self.translate_root(prop(node, "parentElement"))
              }
            })
          "characterData" => self.translate_root(prop(target, "parentElement"))
          "attributes" => self.translate_root(target)
          _ => ()
        }
      })
    },
  ])
  let options = obj()
  for name in ["childList", "characterData", "attributes", "subtree"] {
    options.set_with_string(name, true)
  }
  let attributes : FixedArray[String] = [
    "placeholder", "title", "aria-label", "data-i18n", "data-i18n-params", "data-i18n-placeholder",
    "data-i18n-title", "data-i18n-aria-label",
  ]
  options.set_with_string("attributeFilter", attributes)
  ignore(call(observer, "observe", [body, options]))
}
