///|
test "the first program that matches wins" {
  let three = compile_of(@registry.builtin(), "%{STATUS:code}")
  let plain = compile_of(@registry.builtin(), "%{NUMBER:num}")
  let programs : Array[@compile.Program] = [three, plain]
  match match_first(programs, "404") {
    Ok(hit) => {
      assert_eq(hit.first_pattern_index(), 0)
      assert_eq(hit.first_matched_fields().value_at(0), "404")
    }
    Err(error) => abort(describe_match_error(error))
  }
}

///|
test "a later program matches when earlier ones miss" {
  let three = compile_of(@registry.builtin(), "%{STATUS:code}")
  let plain = compile_of(@registry.builtin(), "%{NUMBER:num}")
  let programs : Array[@compile.Program] = [three, plain]
  match match_first(programs, "42") {
    Ok(hit) => {
      assert_eq(hit.first_pattern_index(), 1)
      assert_eq(hit.first_matched_fields().value_at(0), "42")
    }
    Err(error) => abort(describe_match_error(error))
  }
}

///|
test "no program matching is reported once for the whole list" {
  let three = compile_of(@registry.builtin(), "%{STATUS:code}")
  let plain = compile_of(@registry.builtin(), "%{NUMBER:num}")
  let programs : Array[@compile.Program] = [three, plain]
  match match_first(programs, "GET /index") {
    Ok(_) => abort("expected no match")
    Err(error) =>
      assert_eq(describe_match_error(error), "line does not match the pattern")
  }
}

///|
test "an empty program list matches nothing" {
  let programs : Array[@compile.Program] = []
  match match_first(programs, "anything") {
    Ok(_) => abort("expected no match")
    Err(error) =>
      assert_eq(describe_match_error(error), "line does not match the pattern")
  }
}

///|
test "a budget failure stops the search instead of counting as a miss" {
  let plain = compile_of(@registry.builtin(), "%{NUMBER:num}")
  let programs : Array[@compile.Program] = [plain]
  match match_first_with_limit(programs, "123", 1) {
    Ok(_) => abort("expected the budget to run out")
    Err(error) =>
      assert_eq(
        describe_match_error(error),
        "pattern exceeded the step budget of 1 steps",
      )
  }
}

///|
/// The branch ceiling multiplies the line length by the number of branches. The
/// product can exceed the 32-bit range, and a wrapped negative ceiling would
/// truncate every branch and leave the search with nothing to work on.
test "the branch ceiling never wraps negative" {
  // 30000 characters times 100000 branches exceeds the 32-bit range.
  let input : Array[Char] = []
  let mut index = 0
  while index < 30000 {
    input.push('a')
    index = index + 1
  }
  let width = 100000
  let per_source = input.length() + 1
  assert_true(width > 2147483646 / per_source)
  let ceiling = branch_capacity(width, per_source)
  assert_true(ceiling > 0)
  assert_eq(ceiling, 2147483647)
}

///|
/// A ceiling that fits stays exact.
test "the branch ceiling is exact when it fits" {
  let input : Array[Char] = []
  input.push('a')
  input.push('b')
  let stops = input.length() + 1
  assert_eq(branch_capacity(0, stops), 1)
  assert_eq(branch_capacity(1, stops), 4)
  assert_eq(branch_capacity(10, stops), 31)
}
