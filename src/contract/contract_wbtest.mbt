///|
fn fields_of(pattern : String, line : String) -> @engine.Fields {
  match @engine.compile_builtin(pattern) {
    Err(_) => abort("compile failed for " + pattern)
    Ok(program) =>
      match @engine.match_line(program, line) {
        Err(_) => abort("match failed for " + line)
        Ok(fields) => fields
      }
  }
}

///|
fn messages(violations : Array[Violation]) -> Array[String] {
  let out : Array[String] = []
  for violation in violations {
    out.push(describe_violation(violation))
  }
  out
}

///|
test "a required field that is absent is reported" {
  let spec = contract()
  spec.require("status")
  let found = validate(fields_of("%{WORD:method}", "GET"), spec)
  assert_eq(found.length(), 1)
  assert_eq(
    describe_violation(found[0]),
    "field status is not declared by the pattern",
  )
}

///|
test "a clean contract reports nothing" {
  let spec = contract()
  spec.require("status")
  spec.between("status", 100, 599)
  assert_eq(validate(fields_of("%{STATUS:status}", "404"), spec).length(), 0)
}

///|
test "an out-of-range status is reported with the range" {
  let spec = contract()
  spec.between("status", 100, 599)
  let found = validate(fields_of("%{STATUS:status}", "999"), spec)
  assert_eq(
    describe_violation(found[0]),
    "field status is out of range 100..599: 999",
  )
}

///|
test "a non-integer value is reported as such, not as out of range" {
  let spec = contract()
  spec.between("code", 1, 9)
  let found = validate(fields_of("%{WORD:code}", "OK"), spec)
  assert_eq(found.length(), 1)
  assert_eq(describe_violation(found[0]), "field code is not an integer: OK")
}

///|
test "an enum rejects a value outside the set" {
  let spec = contract()
  spec.one_of("method", ["GET", "POST", "PUT", "DELETE"])
  let found = validate(fields_of("%{WORD:method}", "TRACE"), spec)
  assert_eq(
    describe_violation(found[0]),
    "field method is not one of the allowed values: TRACE",
  )
}

///|
test "length bounds are enforced on both sides" {
  let spec = contract()
  spec.min_length("token", 5)
  spec.max_length("token", 1)
  let found = messages(validate(fields_of("%{WORD:token}", "ab"), spec))
  assert_eq(found.length(), 2)
  assert_eq(found[0], "field token is shorter than 5: ab")
  assert_eq(found[1], "field token is longer than 1: ab")
}

///|
test "a cross-field comparison passes when the order holds" {
  let spec = contract()
  spec.greater_or_equal("stop", "start")
  assert_eq(
    validate(fields_of("%{NUMBER:start}-%{NUMBER:stop}", "5-9"), spec).length(),
    0,
  )
}

///|
test "a cross-field comparison fails when the order is inverted" {
  let spec = contract()
  spec.greater_or_equal("stop", "start")
  let found = validate(fields_of("%{NUMBER:start}-%{NUMBER:stop}", "9-5"), spec)
  assert_eq(
    describe_violation(found[0]),
    "field stop (5) must be at least field start (9)",
  )
}

///|
test "several declared fields accumulate their violations in order" {
  let spec = contract()
  spec.between("status", 100, 599)
  spec.one_of("method", ["POST"])
  spec.min_length("client", 20)
  let found = messages(
    validate(
      fields_of(
        "%{IP:client} %{WORD:method} %{STATUS:status}", "10.0.0.7 GET 999",
      ),
      spec,
    ),
  )
  assert_eq(found.length(), 3)
  assert_eq(found[0], "field status is out of range 100..599: 999")
  assert_eq(found[1], "field method is not one of the allowed values: GET")
  assert_eq(found[2], "field client is shorter than 20: 10.0.0.7")
}

///|
test "a negative byte count violates a non-negative range" {
  let spec = contract()
  spec.between("bytes", 0, 2147483647)
  let found = validate(fields_of("%{INT:bytes}", "-5"), spec)
  assert_eq(
    describe_violation(found[0]),
    "field bytes is out of range 0..2147483647: -5",
  )
}

///|
/// The field table holds exactly the fields the pattern declares, so a name
/// outside it is a mistake in the contract. Every check reports it, not only the
/// ones that mark a field required.
test "a check that names a field the pattern does not declare is reported" {
  let spec = contract()
  spec.min_length("absent", 10)
  let found = validate(fields_of("%{WORD:method}", "GET"), spec)
  assert_eq(found.length(), 1)
  assert_eq(
    describe_violation(found[0]),
    "field absent is not declared by the pattern",
  )
}

///|
/// The same name is reported whichever check mentions it.
test "every check reports a field the pattern does not declare" {
  let cases : Array[(Contract, String)] = []
  let _ = cases
  let integer_spec = contract()
  integer_spec.is_integer("absent")
  let range_spec = contract()
  range_spec.between("absent", 0, 10)
  let set_spec = contract()
  set_spec.one_of("absent", ["x"])
  let short_spec = contract()
  short_spec.min_length("absent", 1)
  let long_spec = contract()
  long_spec.max_length("absent", 1)
  let fields = fields_of("%{WORD:method}", "GET")
  assert_eq(validate(fields, integer_spec).length(), 1)
  assert_eq(validate(fields, range_spec).length(), 1)
  assert_eq(validate(fields, set_spec).length(), 1)
  assert_eq(validate(fields, short_spec).length(), 1)
  assert_eq(validate(fields, long_spec).length(), 1)
}

///|
/// A field the pattern does declare is checked against its value, even when that
/// value is empty. An empty capture is present, not absent.
test "a declared field with an empty value is checked, not reported as unknown" {
  let spec = contract()
  spec.min_length("a", 3)
  let found = validate(fields_of("%{DATA:a}", ""), spec)
  assert_eq(found.length(), 1)
  assert_eq(describe_violation(found[0]), "field a is shorter than 3: ")
}

///|
/// One contract is often shared by several patterns of a stream, and the narrower
/// ones leave fields out. A field marked optional is skipped when the pattern does
/// not produce it, and checked normally when it does.
test "an optional field is skipped when the pattern does not produce it" {
  let spec = contract()
  spec.one_of("method", ["GET"])
  spec.between("status", 100, 599)
  spec.optional("status")
  assert_eq(validate(fields_of("%{WORD:method}", "GET"), spec).length(), 0)
  let found = validate(
    fields_of("%{WORD:method} %{NUMBER:status}", "GET 900"),
    spec,
  )
  assert_eq(found.length(), 1)
  assert_eq(
    describe_violation(found[0]),
    "field status is out of range 100..599: 900",
  )
}

///|
/// A cross-field comparison honours the same declaration.
test "a cross-field comparison skips an optional field the pattern omits" {
  let spec = contract()
  spec.greater_or_equal("lo", "absent")
  spec.optional("absent")
  assert_eq(validate(fields_of("%{NUMBER:lo}", "10"), spec).length(), 0)
  let strict = contract()
  strict.greater_or_equal("lo", "absent")
  let found = validate(fields_of("%{NUMBER:lo}", "10"), strict)
  assert_eq(found.length(), 1)
  assert_eq(
    describe_violation(found[0]),
    "field absent is not declared by the pattern",
  )
}

///|
/// One fact, one message: a field the pattern does not produce is reported the
/// same way whether a bound or a comparison named it.
test "a field the pattern does not produce is reported the same way everywhere" {
  let bound = contract()
  bound.min_length("absent", 1)
  let cross = contract()
  cross.greater_or_equal("absent", "other")
  let required = contract()
  required.require("absent")
  let fields = fields_of("%{WORD:method}", "GET")
  assert_eq(
    describe_violation(validate(fields, bound)[0]),
    "field absent is not declared by the pattern",
  )
  assert_eq(
    describe_violation(validate(fields, cross)[0]),
    "field absent is not declared by the pattern",
  )
  assert_eq(
    describe_violation(validate(fields, required)[0]),
    "field absent is not declared by the pattern",
  )
}

///|
test "a value beyond 32 bits is rejected instead of wrapping" {
  let spec = contract()
  spec.between("bytes", 0, 100)
  let found = validate(fields_of("%{NUMBER:bytes}", "4294967306"), spec)
  assert_eq(found.length(), 1)
  assert_eq(
    describe_violation(found[0]),
    "field bytes does not fit a 32-bit integer: 4294967306",
  )
}

///|
test "a moderately large value still parses" {
  let spec = contract()
  spec.between("bytes", 0, 2147483647)
  assert_eq(
    validate(fields_of("%{NUMBER:bytes}", "2147483647"), spec).length(),
    0,
  )
}
