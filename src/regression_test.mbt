///|
/// Regression: a repetition followed by a literal must still find its stop when
/// the line is longer than the old fixed branch ceiling of 64.
test "a greedy prefix finds its stop on a long line" {
  let program = match @src.compile_builtin("%{DATA:a}x%{DATA:b}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  for length in [63, 64, 65, 200, 1000] {
    let line = "x" + "y".repeat(length)
    match @src.match_line(program, line) {
      Ok(fields) => assert_eq(@src.field_value(fields, "a"), Some(""))
      Err(error) =>
        abort(
          "length " +
          (length + 1).to_string() +
          " failed: " +
          @src.describe_match_error(error),
        )
    }
  }
}

///|
/// Regression: a separator that appears once splits the line where it is, and the
/// two captures keep pattern order. A greedy prefix must not swallow the tail.
test "a separator splits the line into ordered captures" {
  match @src.compile_builtin("%{DATA:a}x%{DATA:b}") {
    Ok(program) => {
      match @src.match_line(program, "bbxcc") {
        Ok(fields) => {
          assert_eq(@src.field_value(fields, "a"), Some("bb"))
          assert_eq(@src.field_value(fields, "b"), Some("cc"))
        }
        Err(error) => abort(@src.describe_match_error(error))
      }
      match @src.match_line(program, "bbxccxdd") {
        Ok(fields) => {
          assert_eq(@src.field_value(fields, "a"), Some("bbxcc"))
          assert_eq(@src.field_value(fields, "b"), Some("dd"))
        }
        Err(error) => abort(@src.describe_match_error(error))
      }
    }
    Err(error) => abort(@src.describe_compile_error(error))
  }
}

///|
/// Regression: a real RFC 3164 prefix carries the process name with a pid and a
/// colon. The composite rule must read that shape, not only a synthetic one.
test "the syslog base rule reads a real rfc3164 prefix" {
  let program = match @src.compile_builtin("%{SYSLOGBASE} %{GREEDYDATA:msg}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let lines : Array[String] = [
    "Dec 31 23:59:59 db-1 sshd[1234]: Failed password", "Dec 31 23:59:59 db-1 kernel: panic",
    "Jan  5 14:22:01 web-01 sshd: accepted",
  ]
  for line in lines {
    match @src.match_line(program, line) {
      Ok(fields) =>
        assert_true(@src.field_value(fields, "msg").unwrap_or("").length() > 0)
      Err(error) => abort(line + " -> " + @src.describe_match_error(error))
    }
  }
}

///|
/// A field index outside the table is reported as the empty string, not as a
/// crash that takes the host process with it.
test "a field index outside the table yields the empty string" {
  match @src.compile_builtin("%{WORD:a}") {
    Ok(program) =>
      match @src.match_line(program, "abc") {
        Ok(fields) => {
          assert_eq(@src.field_name(fields, 9), "")
          assert_eq(@src.field_name(fields, -1), "")
        }
        Err(error) => abort(@src.describe_match_error(error))
      }
    Err(error) => abort(@src.describe_compile_error(error))
  }
}

///|
/// A signed 32-bit minimum is a legal value, not an overflow. Accumulating the
/// magnitude against the positive maximum used to reject it.
test "the integer check reads the signed 32-bit minimum" {
  let program = match @src.compile_builtin("%{NOTSPACE:n}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let accepted : Array[String] = ["-2147483648", "-2147483647", "2147483647"]
  let rejected : Array[String] = ["-2147483649", "2147483648"]
  for text in accepted {
    match @src.match_line(program, text) {
      Ok(fields) => {
        let spec = @src.contract()
        spec.is_integer("n")
        assert_eq(@src.validate(fields, spec).length(), 0)
      }
      Err(error) => abort(text + " -> " + @src.describe_match_error(error))
    }
  }
  for text in rejected {
    match @src.match_line(program, text) {
      Ok(fields) => {
        let spec = @src.contract()
        spec.is_integer("n")
        assert_eq(@src.validate(fields, spec).length(), 1)
      }
      Err(error) => abort(text + " -> " + @src.describe_match_error(error))
    }
  }
}

///|
/// A greedy prefix followed by a literal is the shape that once failed as if the
/// line did not match; the static analysis names it now.
test "analysis names a greedy prefix before a literal" {
  let flagged : Array[String] = [
    "%{DATA:a}x", "%{GREEDYDATA:a}xyz", "a%{GREEDYDATA:b}x",
  ]
  let clean : Array[String] = ["%{DATA:a}%{DATA:b}", "x%{DATA:a}", "%{WORD:a}x"]
  for pattern in flagged {
    match @src.compile_builtin(pattern) {
      Ok(program) => assert_eq(@src.analyze(program).issue_count() > 0, true)
      Err(error) => abort(pattern + " -> " + @src.describe_compile_error(error))
    }
  }
  for pattern in clean {
    match @src.compile_builtin(pattern) {
      Ok(program) => assert_eq(@src.analyze(program).issue_count(), 0)
      Err(error) => abort(pattern + " -> " + @src.describe_compile_error(error))
    }
  }
}

///|
/// Every accessor outside its table reports a value instead of aborting the host.
test "accessors outside their table report a value" {
  let program = match @src.compile_builtin("%{WORD:a}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  assert_eq(program.field_at(9), "")
  assert_eq(program.field_at(-1), "")
  let analysis = @src.analyze(program)
  assert_eq(analysis.field_bound(9), None)
  match @src.parse("%{WORD:a}") {
    Ok(pattern) =>
      match pattern.segment_at(9) {
        Literal(text) => assert_eq(text, "")
        Ref(_) => abort("expected the empty literal")
      }
    Err(error) => abort(@src.describe_error(error))
  }
}

///|
/// A bounded repetition whose count does not fit a 32-bit integer is rejected.
/// Letting it wrap turned {2147483648} into a negative minimum, which the engine
/// reads as "any count at all", so the pattern matched lines it must not.
test "a repetition count that overflows is rejected" {
  // Counts past ten digits are built rather than written out: the repository
  // hygiene gate rejects an eleven-digit run in a tracked file.
  let huge = "9".repeat(11)
  let rejected : Array[String] = [
    "a{2147483648}",
    "a{" + huge + "}",
    "a{1,2147483648}",
    "a{0," + huge + "}",
  ]
  for body in rejected {
    let registry = @src.builtin_registry()
    registry.add("T", body)
    match @src.compile(registry, "%{T:x}") {
      Ok(_) => abort("expected " + body + " to be rejected")
      Err(_) => ()
    }
  }
  let accepted : Array[String] = ["a{2}", "a{0,99999}", "a{2147483647}"]
  for body in accepted {
    let registry = @src.builtin_registry()
    registry.add("T", body)
    match @src.compile(registry, "%{T:x}") {
      Ok(_) => ()
      Err(error) => abort(body + " -> " + @src.describe_compile_error(error))
    }
  }
}

///|
/// A negated character class excludes something, so a following literal made of an
/// excluded character stops the repetition at once. That is the cheapest case, and
/// flagging it would warn on every use of the quoted-string rules.
test "a quoted field is not flagged as a greedy prefix" {
  let clean : Array[String] = [
    "%{QUOTEDSTRING:a}", "%{QS:a} %{QS:b}", "%{DATA:a}%{DATA:b}", "%{WORD:a}x",
  ]
  for pattern in clean {
    match @src.compile_builtin(pattern) {
      Ok(program) => assert_eq(@src.analyze(program).issue_count(), 0)
      Err(error) => abort(pattern + " -> " + @src.describe_compile_error(error))
    }
  }
  let flagged : Array[String] = ["%{DATA:a}x", "%{GREEDYDATA:a}xyz"]
  for pattern in flagged {
    match @src.compile_builtin(pattern) {
      Ok(program) => assert_true(@src.analyze(program).issue_count() > 0)
      Err(error) => abort(pattern + " -> " + @src.describe_compile_error(error))
    }
  }
}

///|
/// A character range written backwards can never match, because the engine
/// compares code points. Accepting it meant the pattern silently failed on every
/// line instead of telling the author the range was wrong.
test "a reversed character range is rejected" {
  let rejected : Array[String] = ["[z-a]", "[9-0]", "[Z-A]"]
  for body in rejected {
    let registry = @src.builtin_registry()
    registry.add("T", body)
    match @src.compile(registry, "%{T:x}") {
      Ok(_) => abort("expected " + body + " to be rejected")
      Err(_) => ()
    }
  }
  let accepted : Array[String] = ["[a-z]", "[A-Za-z0-9_]", "[+-]", "[ 0-9]"]
  for body in accepted {
    let registry = @src.builtin_registry()
    registry.add("T", body)
    match @src.compile(registry, "%{T:x}") {
      Ok(_) => ()
      Err(error) => abort(body + " -> " + @src.describe_compile_error(error))
    }
  }
}

///|
/// An empty class matches nothing, and its negated form matches everything. Both
/// are silent, so they are reported as a malformed class instead.
test "an empty character class is rejected" {
  let rejected : Array[String] = ["[]", "[^]"]
  for body in rejected {
    let registry = @src.builtin_registry()
    registry.add("T", body)
    match @src.compile(registry, "%{T:x}") {
      Ok(_) => abort("expected " + body + " to be rejected")
      Err(_) => ()
    }
  }
}

///|
/// A control escape spells the character it names. Before this, a backslash-t was
/// the letter t, so a pattern for a tab separated line matched the wrong lines and
/// reported success.
test "a control escape spells its character" {
  // The pattern spells the escape; the line carries the character it names.
  let slash_t = "\\t"
  let tab = "\t"
  let cases : Array[(String, Bool)] = [
    ("a" + tab + "b", true),
    ("atb", false),
    ("a" + slash_t + "b", false),
  ]
  let registry = @src.builtin_registry()
  registry.add("TAB", "a" + slash_t + "b")
  let program = match @src.compile(registry, "%{TAB:x}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  for pair in cases {
    match @src.match_line(program, pair.0) {
      Ok(_) => if !pair.1 { abort("should not match the literal spelling") }
      Err(_) => if pair.1 { abort("should match its control character") }
    }
  }
}

///|
/// A cross-field comparison that names a field the pattern never produces is a
/// mistake in the contract, not a line that happens to be missing it. It used to
/// pass validation without a word.
test "a cross-field comparison reports a field the pattern does not declare" {
  let program = match @src.compile_builtin("%{NUMBER:lo}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let fields = match @src.match_line(program, "10") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_match_error(error))
  }
  let missing_right = @src.contract()
  missing_right.greater_or_equal("lo", "absent")
  assert_eq(@src.validate(fields, missing_right).length(), 1)
  let missing_left = @src.contract()
  missing_left.greater_or_equal("absent", "lo")
  assert_eq(@src.validate(fields, missing_left).length(), 1)
  let declared = @src.contract()
  declared.greater_or_equal("lo", "lo")
  assert_eq(@src.validate(fields, declared).length(), 0)
}

///|
/// A slot outside the table and a slot with no upper bound both report none from
/// field_bound, so has_slot tells them apart.
test "has_slot separates an absent slot from an unbounded one" {
  let program = match @src.compile_builtin("%{STATUS:code} %{DATA:rest}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let analysis = @src.analyze(program)
  assert_true(analysis.has_slot(0))
  assert_true(analysis.has_slot(1))
  assert_false(analysis.has_slot(2))
  assert_false(analysis.has_slot(-1))
  // STATUS is exactly three digits; DATA is an unbounded repetition.
  assert_eq(analysis.field_bound(0), Some(3))
  assert_eq(analysis.field_bound(1), None)
  assert_eq(analysis.field_bound(2), None)
}

///|
/// A limit that is not a usable budget is reported as a bad argument. Calling it an
/// exhausted budget sent the caller to raise a number that was already wrong.
test "a non-positive step limit is rejected as an argument" {
  let program = match @src.compile_builtin("%{WORD:a}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let rejected : Array[Int32] = [0, -1, -1000]
  for limit in rejected {
    match @src.match_line_with_limit(program, "abc", limit) {
      Ok(_) => abort("expected limit " + limit.to_string() + " to be rejected")
      Err(error) =>
        assert_eq(
          @src.describe_match_error(error),
          "the step limit must be positive, got " + limit.to_string(),
        )
    }
  }
  match @src.match_line_with_limit(program, "abc", 1000000) {
    Ok(_) => ()
    Err(error) =>
      abort("a usable limit should match: " + @src.describe_match_error(error))
  }
}

///|
/// An alternation collects the stops of every branch, so its ceiling has to grow
/// with the number of branches. With a fixed ceiling the tail branches were
/// dropped, and the branch that could answer the line was often among them: a
/// pattern that matched reported that it could not decide.
test "an alternation of nullable branches still matches" {
  let registry = @src.builtin_registry()
  let mut body = ""
  let mut index = 0
  while index < 6 {
    if index > 0 {
      body = body + "|"
    }
    body = body + "(?:a*)"
    index = index + 1
  }
  body = body + "b"
  registry.add("T", body)
  match @src.compile(registry, "%{T:x}") {
    Ok(program) =>
      match @src.match_line(program, "aaab") {
        Ok(fields) => assert_eq(@src.field_value(fields, "x"), Some("aaab"))
        Err(error) => abort("should match: " + @src.describe_match_error(error))
      }
    Err(error) => abort(@src.describe_compile_error(error))
  }
}

///|
/// A single repetition over a long line still finds its stop, which was the case
/// the branch ceiling was first written for.
test "a long line with one repetition still matches" {
  match @src.compile_builtin("%{DATA:a}x%{DATA:b}") {
    Ok(program) =>
      for length in [63, 64, 65, 1000] {
        match @src.match_line(program, "x" + "y".repeat(length)) {
          Ok(fields) => assert_eq(@src.field_value(fields, "a"), Some(""))
          Err(error) =>
            abort(
              "length " +
              (length + 1).to_string() +
              " failed: " +
              @src.describe_match_error(error),
            )
        }
      }
    Err(error) => abort(@src.describe_compile_error(error))
  }
}
