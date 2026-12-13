///|
using @js {type Value}

///|
fn[T] arg(x : T) -> Value {
  Value::cast_from(x)
}

///|
fn prop(obj : Value, name : String) -> Value {
  obj.get_with_string(name)
}

///|
fn call(obj : Value, name : String, args : FixedArray[Value]) -> Value {
  obj.apply_with_string(name, args)
}

///|
fn absent(value : Value) -> Bool {
  value.is_null() || value.is_undefined()
}

///|
fn text(value : Value) -> String {
  if value.is_string() {
    value.cast()
  } else {
    ""
  }
}

///|
fn each(list : Value, f : (Value) -> Unit) -> Unit {
  let n : Int32 = list.get_with_string("length")
  for i in 0..<n {
    f(list.get_with_index(i))
  }
}

///|
fn obj() -> Value {
  @js.Object::new().to_value()
}

///|
fn own(obj : Value, key : String) -> Bool {
  !absent(obj) &&
  call(prop(@js.globalThis, "Object"), "hasOwn", [obj, arg(key)]).cast()
}

///|
fn global(name : String) -> Value {
  prop(@js.globalThis, name)
}

///|
fn attr(element : Value, name : String) -> String {
  text(call(element, "getAttribute", [arg(name)]))
}

///|
fn set_attr(element : Value, name : String, value : String) -> Unit {
  if attr(element, name) != value {
    ignore(call(element, "setAttribute", [arg(name), arg(value)]))
  }
}

///|
fn listen(target : Value, event : String, f : () -> Unit) -> Unit {
  ignore(call(target, "addEventListener", [arg(event), arg(f)]))
}
