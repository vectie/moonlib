///|
test "catalog grammar and non-empty translations" {
  let ok = @catalog.read(
    (
      #|{"hello_2.x-y": "Hello", "b3": "OK"}
    ),
    "en",
    strict=true,
  )
  assert_eq(ok.length(), 2)
  for
    input in [
      "[]", "null", "{\"a\":42}", "{\"a\":\"\"}", "{\"3x\":\"x\"}", "{\"A\":\"x\"}",
      "{\"x_\":\"x\"}", "{\"a..x\":\"x\"}", "{\"x.y-z.A\":\"x\"}",
    ] {
    let parsed = Ok(@catalog.read(input, "invalid", strict=true)) catch {
      e => Err(e)
    }
    assert_true(parsed is Err(_))
  }
}

///|
test "placeholder matching keeps multiplicity and permits reordering" {
  let en = { "x": "📦 {a_1} and {b}, {b} (literal {_bad})" }
  @catalog.validate("test", en, { "x": "{b} {a_1} {b}" })
  let mismatch = Ok(@catalog.validate("test", en, { "x": "{b} {a_1}" })) catch {
    e => Err(e)
  }
  assert_true(mismatch is Err(_))
}

///|
test "mismatched keys and conflicting translations remain invalid" {
  let en = { "a": "Start", "b": "Start" }
  @catalog.validate("test", en, { "a": "启动", "b": "启动" })
  let different = Ok(
    @catalog.validate("test", en, { "a": "启动", "c": "启动" }),
  ) catch {
    e => Err(e)
  }
  assert_true(different is Err(_))
  let conflict = Ok(
    @catalog.validate("test", en, { "a": "启动", "b": "开始" }),
  ) catch {
    e => Err(e)
  }
  assert_true(conflict is Err(_))
}

///|
test "nonrecursive interpolation preserves braces, unknown fields and emoji" {
  let args = { "user": "{n}", "n": "42" }
  let template = @catalog.parts("你好 👋 {user} {n} {missing} {1} {a{n}}")
  assert_eq(
    @catalog.render(template, name => args.get(name)),
    "你好 👋 {n} 42 {missing} {1} {a42}",
  )
}

///|
test "diagnostics sort keys lexically instead of by length" {
  let message = try {
    @catalog.validate(
      "fixture",
      { "common.start": "Start", "plain.start": "Start" },
      { "common.start": "启动", "plain.start": "开始" },
    )
    ""
  } catch {
    e => e.to_string()
  }
  assert_true(message.contains("for common.start and plain.start"))
}
