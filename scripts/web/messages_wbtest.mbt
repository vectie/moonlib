///|
fn fixture() -> Messages raise {
  messages(
    Value::from_json_string(
      (
        #|{"en-US":{"greet":"Hello {name}", "items":"{count} items", "installed":"{count} installed", "start":"Start", "file":"[{name}] ({total} files)", "only_en":"English {n}"},
        #|"zh-Hans":{"greet":"你好，{name}", "items":"{count} 项", "installed":"已安装 {count} 个", "start":"启动", "file":"{total} 个文件：{name}"}}
      ),
    ),
  )
}

///|
test "numeric templates never match ordinary messages" {
  let m = fixture()
  assert_eq(m.translate("3 items", templates=true), "3 项")
  assert_eq(m.translate("3 installed", templates=true), "已安装 3 个")
  assert_eq(
    m.translate("MoonClaw is not installed", templates=true),
    "MoonClaw is not installed",
  )
  assert_eq(
    m.translate("  [a+b] (3 files) \n", templates=true),
    "  3 个文件：a+b \n",
  )
  assert_eq(
    m.translate("  [a+b] (3 files) \n", templates=false),
    "  [a+b] (3 files) \n",
  )
  assert_eq(m.translate("  Start  ", templates=false), "  启动  ")
  assert_eq(m.translate("constructor", templates=true), "constructor")
}

///|
test "keyed formatting keeps false, numbers and missing arguments distinct" {
  let m = fixture()
  let params = Value::from_json_string(
    (
      #|{"name":false,"n":0}
    ),
  )
  assert_eq(m.message("zh-Hans", "greet", params), "你好，false")
  assert_eq(m.message("zh-Hans", "only_en", params), "English 0")
  assert_eq(m.message("zh-Hans", "greet", obj()), "你好，{name}")
  assert_eq(m.message("en-US", "constructor", obj()), "constructor")
}

///|
test "system language and explicit preference" {
  for code in ["zh", "zh-CN", "zh_Hans_CN", "zh-SG"] {
    assert_eq(resolve("system", code), "zh-Hans")
  }
  assert_eq(resolve("system", "zh-TW"), "en-US")
  assert_eq(resolve("en-US", "zh-Hans"), "en-US")
  assert_eq(resolve("zh-Hans", "en-US"), "zh-Hans")
}
