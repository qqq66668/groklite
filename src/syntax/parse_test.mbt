///|
fn expect_pattern(text : String) -> @syntax.Pattern {
  match @syntax.parse(text) {
    Ok(pattern) => pattern
    Err(error) =>
      abort("unexpected pattern error: " + @syntax.describe_error(error))
  }
}

///|
fn expect_error(text : String) -> @syntax.ParseError {
  match @syntax.parse(text) {
    Ok(_) => abort("expected a pattern error for: " + text)
    Err(error) => error
  }
}

///|
test "literal text only" {
  let pattern = expect_pattern("hello world")
  assert_eq(pattern.segment_count(), 1)
  assert_eq(@syntax.render_pattern(pattern), "literal(hello world)")
}

///|
test "reference with a field" {
  let pattern = expect_pattern("%{IP:client}")
  assert_eq(pattern.segment_count(), 1)
  assert_eq(@syntax.render_pattern(pattern), "ref(IP:client)")
}

///|
test "reference without a field" {
  assert_eq(@syntax.render_pattern(expect_pattern("%{SPACE}")), "ref(SPACE)")
}

///|
test "a trailing question mark marks a field optional" {
  let pattern = expect_pattern("%{WORD:word?}")
  assert_eq(@syntax.render_pattern(pattern), "ref(WORD:word?)")
  match pattern.segment_at(0) {
    Ref(reference) => {
      assert_eq(reference.ref_field(), Some("word"))
      assert_true(reference.ref_optional())
    }
    Literal(_) => abort("expected a reference")
  }
}

///|
test "only the closing brace may follow an optional marker" {
  let error = expect_error("%{WORD:word?x}")
  assert_eq(
    @syntax.describe_error(error),
    "pattern error at offset 12: field name contains a character outside A-Z a-z 0-9 _\n  %{WORD:word?x}\n              ^",
  )
}

///|
test "literals and references keep their order" {
  let pattern = expect_pattern("from %{IP:client} took %{NUMBER:ms}ms")
  assert_eq(pattern.segment_count(), 5)
  assert_eq(
    @syntax.render_pattern(pattern),
    "literal(from ) ref(IP:client) literal( took ) ref(NUMBER:ms) literal(ms)",
  )
}

///|
test "unterminated reference points at its start" {
  let error = expect_error("%{WORD")
  assert_eq(
    @syntax.describe_error(error),
    "pattern error at offset 0: unterminated pattern reference\n  %{WORD\n  ^",
  )
}

///|
test "empty name points inside the braces" {
  let error = expect_error("%{}")
  assert_eq(
    @syntax.describe_error(error),
    "pattern error at offset 2: empty pattern name\n  %{}\n    ^",
  )
}

///|
test "empty field points at the colon" {
  let error = expect_error("%{IP:}")
  assert_eq(
    @syntax.describe_error(error),
    "pattern error at offset 4: empty field name\n  %{IP:}\n      ^",
  )
}

///|
test "a character outside the name set is reported where it appears" {
  let error = expect_error("%{LIVES-9}")
  assert_eq(
    @syntax.describe_error(error),
    "pattern error at offset 7: pattern name contains a character outside A-Z a-z 0-9 _\n  %{LIVES-9}\n         ^",
  )
}

///|
test "an empty pattern text is refused by the parser, not by the compiler" {
  match @syntax.parse("") {
    Ok(_) => abort("an empty pattern parsed")
    Err(error) =>
      assert_eq(
        @syntax.describe_error(error),
        "pattern error at offset 0: empty pattern\n  \n  ^",
      )
  }
}

///|
test "the same field twice is refused by the parser" {
  match @syntax.parse("%{WORD:s} %{WORD:s}") {
    Ok(_) => abort("a duplicate field parsed")
    Err(error) =>
      assert_eq(
        @syntax.describe_error(error),
        "pattern error at offset 0: duplicate field: s\n  %{WORD:s} %{WORD:s}\n  ^",
      )
  }
}

///|
test "the same field twice across different rules is still refused" {
  match @syntax.parse("%{IP:client} %{WORD:client}") {
    Ok(_) => abort("a duplicate field parsed")
    Err(_) => ()
  }
}
