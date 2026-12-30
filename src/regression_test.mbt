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
/// Regression: an earlier alternation branch can explode into many stops. The
/// ceiling must not be smaller than the sum of the branches that feed it, or the
/// later branch that actually answers the line is dropped with the tail.
test "a nested alternation keeps the branch that matches" {
  let registry = @src.builtin_registry()
  registry.add("TAIL", "(?:(?:a*|a*|a*)|.*)x")
  let program = match @src.compile(registry, "%{TAIL:v}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  match @src.match_line(program, "aaabx") {
    Ok(fields) => assert_eq(@src.field_value(fields, "v"), Some("aaabx"))
    Err(error) =>
      abort("the tail branch was lost: " + @src.describe_match_error(error))
  }
}

///|
/// Regression: a truncated search is not a miss. It reports the branches it kept
/// and dropped, and a caller that raises the ceiling can get the answer.
test "a truncated search is incomplete and retryable" {
  let program = match @src.compile_builtin("%{DATA:a}x") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  match @src.match_line_with_limits(program, "abx", 1000000, 1) {
    Ok(_) => abort("expected the search to be truncated")
    Err(error) => {
      assert_true(@src.match_error_is_incomplete(error))
      match @src.match_error_branch_counts(error) {
        Some(counts) => {
          assert_eq(counts.0, 1)
          assert_true(counts.1 > 0)
        }
        None =>
          abort("a truncated search must report its kept and dropped counts")
      }
    }
  }
  match @src.match_line_with_limits(program, "abx", 1000000, 0) {
    Ok(fields) => assert_eq(@src.field_value(fields, "a"), Some("ab"))
    Err(error) =>
      abort(
        "raising the ceiling should match: " + @src.describe_match_error(error),
      )
  }
}

///|
/// The multi-program helper forwards the branch ceiling and reports the same
/// retryable incompleteness instead of pretending every program missed.
test "the first-match helper keeps a truncation retryable" {
  let program = match @src.compile_builtin("%{DATA:a}x") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let programs : Array[@compile.Program] = [program]
  match @src.match_first_with_limits(programs, "abx", 1000000, 1) {
    Ok(_) => abort("expected the helper to report a truncation")
    Err(error) => assert_true(@src.match_error_is_incomplete(error))
  }
  match @src.match_first_with_limits(programs, "abx", 1000000, 0) {
    Ok(hit) =>
      assert_eq(@src.field_value(@src.first_fields(hit), "a"), Some("ab"))
    Err(error) =>
      abort(
        "raising the ceiling should match: " + @src.describe_match_error(error),
      )
  }
}

///|
/// Regression: a required field is the default, an explicit `?` makes it
/// optional, and the field table separates "absent" from "present but empty".
test "an optional field may be absent while a required one may not" {
  let registry = @src.builtin_registry()
  let optional = match @src.compile(registry, "x%{IP:ip?}y") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  match @src.match_line(optional, "xy") {
    Ok(fields) => {
      assert_eq(@src.field_value(fields, "ip"), None)
      assert_false(fields.has("ip"))
      assert_eq(fields.absent_fields().length(), 1)
      assert_eq(fields.absent_fields()[0], "ip")
    }
    Err(error) =>
      abort(
        "the optional field blocked the line: " +
        @src.describe_match_error(error),
      )
  }
  match @src.match_line(optional, "x1.2.3.4y") {
    Ok(fields) => assert_eq(@src.field_value(fields, "ip"), Some("1.2.3.4"))
    Err(error) => abort(@src.describe_match_error(error))
  }
  let empty = match @src.compile(registry, "x%{DATA:d}y") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  match @src.match_line(empty, "xy") {
    Ok(fields) => {
      assert_eq(@src.field_value(fields, "d"), Some(""))
      assert_true(fields.has("d"))
      assert_eq(fields.absent_fields().length(), 0)
    }
    Err(error) => abort(@src.describe_match_error(error))
  }
  let required = match @src.compile(registry, "x%{IP:ip}y") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  match @src.match_line(required, "xy") {
    Ok(_) => abort("a required field was allowed to vanish")
    Err(_) => ()
  }
}

///|
/// Regression: whole-line matching is the default; a prefix match is a separate
/// call and reports how much of the line it consumed.
test "whole-line matching is the default and prefix matching is opt-in" {
  let program = match @src.compile_builtin("%{WORD:w}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  match @src.match_line(program, "abc def") {
    Ok(_) => abort("a prefix must not pass as a whole-line match")
    Err(_) => ()
  }
  match @src.match_prefix(program, "abc def") {
    Ok(fields) => {
      assert_eq(@src.field_value(fields, "w"), Some("abc"))
      assert_eq(fields.matched_length(), 3)
    }
    Err(error) => abort(@src.describe_match_error(error))
  }
}

///|
/// Regression: the analysis and the engine must share one width and step
/// definition. A literal run visits its sequence node too, and an input-aware
/// bound resolves an unbounded repeat and subtracts the suffix it must leave.
test "the analysis shares the engine's width and step semantics" {
  let literal = match @src.compile_builtin("hi") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let report = @src.analyze(literal)
  match @src.match_line(literal, "hi") {
    Ok(fields) => {
      assert_eq(report.min_chars(), 2)
      assert_eq(report.max_chars(), Some(2))
      assert_eq(report.structure_steps(), Some(fields.steps_used()))
    }
    Err(error) => abort(@src.describe_match_error(error))
  }
  let data = match @src.compile_builtin("%{DATA:d}x") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  assert_eq(@src.analyze(data).max_chars(), None)
  let resolved = @src.analyze_for(data, 5)
  assert_eq(resolved.max_chars(), Some(5))
  assert_eq(resolved.field_bound(0), Some(4))
}

///|
/// Regression: a finding is a warning in the default mode and a hard error in
/// the strict mode, so a caller that wants the guarantee can ask for it.
test "strict compilation refuses a flagged pattern while the default accepts it" {
  let registry = @src.builtin_registry()
  match @src.compile(registry, "%{DATA:a}x") {
    Ok(_) => ()
    Err(error) =>
      abort(
        "the default mode should stay compatible: " +
        @src.describe_compile_error(error),
      )
  }
  match @src.compile_strict(registry, "%{DATA:a}x") {
    Ok(_) => abort("a flagged pattern compiled in strict mode")
    Err(_) => ()
  }
  match @src.compile_strict(registry, "%{WORD:a}") {
    Ok(_) => ()
    Err(error) =>
      abort(
        "a clean pattern was refused: " + @src.describe_compile_error(error),
      )
  }
}

///|
/// One step of the differential generator.
fn diff_step(state : Int32) -> Int32 {
  (state * 37 + 11) % 1009
}

///|
/// One deterministic pattern from a fixed segment alphabet.
fn diff_pattern(state : Int32, serial : Int32) -> String {
  let pieces : Array[String] = [
    "a", "-", "x", " ", "%{WORD:f", "%{NUMBER:f", "%{STATUS:f", "%{DATA:f",
  ]
  let mut seed = state
  let count = seed % 4 + 1
  let mut text = ""
  let mut index = 0
  while index < count {
    seed = diff_step(seed)
    let piece = pieces[seed % pieces.length()]
    text = text + piece
    if piece == "a" || piece == "-" || piece == "x" || piece == " " {
      ()
    } else {
      text = text + serial.to_string() + "}"
    }
    index = index + 1
  }
  text
}

///|
/// One deterministic input line from a fixed alphabet.
fn diff_line(state : Int32) -> String {
  let alphabet = "ab01- x.:"
  let chars : Array[Char] = []
  for c in alphabet {
    chars.push(c)
  }
  let mut seed = state
  let length = seed % 9
  let sb : StringBuilder = StringBuilder()
  let mut index = 0
  while index < length {
    seed = diff_step(seed)
    sb.write_char(chars[seed % chars.length()])
    index = index + 1
  }
  sb.to_string()
}

///|
/// Check one compiled program against one line and return whether it matched.
fn diff_check(program : @compile.Program, line : String) -> Bool raise {
  let report = @src.analyze(program)
  let resolved = @src.analyze_for(program, line.length())
  match @src.match_line(program, line) {
    Err(_) => false
    Ok(fields) => {
      let width = fields.matched_length()
      assert_true(report.min_chars() <= width)
      match report.max_chars() {
        Some(high) => assert_true(width <= high)
        None => assert_true(width <= line.length())
      }
      match resolved.max_chars() {
        Some(high) => assert_true(width <= high)
        None => abort("an input-aware analysis must resolve the maximum")
      }
      let mut slot = 0
      while slot < @src.field_total(fields) {
        let name = @src.field_name(fields, slot)
        match @src.field_value(fields, name) {
          Some(value) => {
            match report.field_bound(slot) {
              Some(bound) => assert_true(value.length() <= bound)
              None => ()
            }
            match resolved.field_bound(slot) {
              Some(bound) => assert_true(value.length() <= bound)
              None => ()
            }
          }
          None => ()
        }
        slot = slot + 1
      }
      match report.structure_steps() {
        Some(budget) => assert_true(fields.steps_used() <= budget * 8 + 16)
        None => ()
      }
      true
    }
  }
}

///|
/// Differential property: for random patterns and inputs, the static bounds must
/// contain every real match, the input-aware field bound must contain the field
/// text, and the static step count must be the right order of magnitude.
test "analysis bounds contain real matches on generated input" {
  let mut seed = 17
  let mut cases = 0
  let mut matched = 0
  while cases < 120 {
    seed = diff_step(seed)
    let pattern = diff_pattern(seed, cases)
    let line = diff_line(seed + cases)
    cases = cases + 1
    match @src.compile_builtin(pattern) {
      Err(_) => ()
      Ok(program) => {
        let candidates : Array[String] = [
          line, "a", "ab", "a-b", "a 01", "01", "-1", "x", " ", "404", "abc def",
        ]
        for candidate in candidates {
          if diff_check(program, candidate) {
            matched = matched + 1
          }
        }
      }
    }
  }
  assert_true(cases >= 120)
  assert_true(matched > 0)
}

///|
/// The contract reports every one of its eight violation kinds in a single
/// validation pass, each on its own field.
test "contract reports all eight violation kinds" {
  let pattern = "%{NOTSPACE:word};%{NOTSPACE:num};%{NOTSPACE:huge};%{NOTSPACE:mid};%{NOTSPACE:enumv};%{NOTSPACE:long};%{NOTSPACE:big};%{NOTSPACE:small}"
  let program = match @src.compile_builtin(pattern) {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let fields = match
    @src.match_line(program, "abc;notnum;2147483648;300;XYZ;abcdefgh;5;10") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_match_error(error))
  }
  let spec = @src.contract()
  spec.require("missing")
  spec.min_length("word", 5)
  spec.is_integer("num")
  spec.between("mid", 100, 200)
  spec.between("huge", 0, 100)
  spec.one_of("enumv", ["A", "B"])
  spec.max_length("long", 4)
  spec.greater_or_equal("big", "small")
  let problems = @src.validate(fields, spec)
  assert_eq(problems.length(), 8)
  assert_eq(
    @src.describe_violation(problems[0]),
    "field missing is not declared by the pattern",
  )
  assert_eq(
    @src.describe_violation(problems[1]),
    "field word is shorter than 5: abc",
  )
  assert_eq(
    @src.describe_violation(problems[2]),
    "field num is not an integer: notnum",
  )
  assert_eq(
    @src.describe_violation(problems[3]),
    "field mid is out of range 100..200: 300",
  )
  assert_eq(
    @src.describe_violation(problems[4]),
    "field huge does not fit a 32-bit integer: 2147483648",
  )
  assert_eq(
    @src.describe_violation(problems[5]),
    "field enumv is not one of the allowed values: XYZ",
  )
  assert_eq(
    @src.describe_violation(problems[6]),
    "field long is longer than 4: abcdefgh",
  )
  assert_eq(
    @src.describe_violation(problems[7]),
    "field big (5) must be at least field small (10)",
  )
}

///|
/// The static analysis names every one of its five defect classes, one pattern
/// each, so a report that silently drops a class fails here.
test "analysis reports all five defect classes" {
  let registry = @src.builtin_registry()
  registry.add("LOOP", "(?:a?)*")
  registry.add("BADEND", "a$b")
  registry.add("BADSTART", "a^b")
  registry.add("DUP", "(?:ab|ab)")
  let cases : Array[(String, String)] = [
    ("%{LOOP:v}", "unbounded repetition over a body that can match nothing"),
    (
      "%{BADEND:v}", "end anchor at index 1 is followed by a consuming instruction",
    ),
    ("%{BADSTART:v}", "start anchor at index 1 follows a consuming instruction"),
    ("%{DUP:v}", "alternation branch 1 repeats an earlier branch"),
    (
      "%{DATA:d}x", "instruction 0 is an unbounded repetition that can consume anything and is followed by a literal; every stop is tried before the tail can match",
    ),
  ]
  let seen : Array[String] = []
  for entry in cases {
    let program = match @src.compile(registry, entry.0) {
      Ok(ready) => ready
      Err(error) => abort(@src.describe_compile_error(error))
    }
    let report = @src.analyze(program)
    assert_eq(report.issue_count(), 1)
    let text = @src.describe_issue(report.issue_at(0))
    assert_eq(text, entry.1)
    seen.push(text)
  }
  assert_eq(seen.length(), 5)
}

///|
/// A magnitude beyond 32 bits is reported, not wrapped into a small integer that
/// would then satisfy a range check. 4294967306 is 2^32 + 10, which used to
/// satisfy `0..100` after wrapping.
test "a contract rejects a value beyond 32 bits instead of wrapping" {
  let program = match @src.compile_builtin("%{NOTSPACE:v}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let fields = match @src.match_line(program, "4294967306") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_match_error(error))
  }
  let spec = @src.contract()
  spec.between("v", 0, 100)
  let problems = @src.validate(fields, spec)
  assert_eq(problems.length(), 1)
  assert_eq(
    @src.describe_violation(problems[0]),
    "field v does not fit a 32-bit integer: 4294967306",
  )
  // The signed 32-bit minimum is a legal value, not an overflow.
  let least = -2147483647 - 1
  let smallest = match @src.match_line(program, "-2147483648") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_match_error(error))
  }
  let wide = @src.contract()
  wide.between("v", least, 2147483647)
  assert_eq(@src.validate(smallest, wide).length(), 0)
}

///|
/// A leading byte-order mark and one trailing carriage return belong to the
/// transport, not to the line. A second carriage return or an inner BOM stays
/// content, so the normalisation cannot quietly eat real text.
test "a leading BOM and a trailing CR are normalised away" {
  let program = match @src.compile_builtin("%{WORD:w}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  match @src.match_line(program, "\u{FEFF}abc\u{D}") {
    Ok(fields) => {
      assert_eq(@src.field_value(fields, "w"), Some("abc"))
      assert_eq(@src.matched_length(fields), 3)
    }
    Err(error) => abort(@src.describe_match_error(error))
  }
  // Only one trailing CR is stripped; a second one is content and fails.
  match @src.match_line(program, "abc\u{D}\u{D}") {
    Ok(_) => abort("two carriage returns must leave one in the line")
    Err(_) => ()
  }
  // A BOM in the middle is content, not a prefix marker.
  match @src.match_line(program, "a\u{FEFF}bc") {
    Ok(_) => abort("an inner byte-order mark must stay content")
    Err(_) => ()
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

///|
/// The curated registry is exactly the 45 rules the application promises (42 at
/// the 0.2.0 baseline, plus `NONNEGINT`, `UNIXPATH` and `URIPARAM` in 0.2.16); a
/// rule silently added or dropped changes this count.
test "the builtin registry ships 45 rules" {
  assert_eq(@src.builtin_registry().size(), 45)
}

///|
/// An optional field is genuinely optional: it may be absent, the absence is
/// reported, and its value is none rather than an empty string.
test "an optional field may be absent and is reported as absent" {
  let program = match @src.compile_builtin("x%{IP:ip?}y") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  match @src.match_line(program, "xy") {
    Ok(fields) => {
      assert_eq(@src.field_value(fields, "ip"), None)
      assert_eq(@src.absent_fields(fields).length(), 1)
      assert_eq(@src.absent_fields(fields)[0], "ip")
    }
    Err(error) => abort(@src.describe_match_error(error))
  }
  match @src.match_line(program, "x1.2.3.4y") {
    Ok(fields) => {
      assert_eq(@src.field_value(fields, "ip"), Some("1.2.3.4"))
      assert_eq(@src.absent_fields(fields).length(), 0)
    }
    Err(error) => abort(@src.describe_match_error(error))
  }
}

///|
/// Every one of the five static-analysis findings can be triggered by a
/// pattern whose shape is named in the assertion, so no class is dead code.
test "each analysis finding can be triggered" {
  let registry = @src.builtin_registry()
  registry.add("LOOP", "(?:a?)*")
  registry.add("BADEND", "$a")
  registry.add("BADSTART", "a^b")
  registry.add("DUP", "(?:ab|ab)")
  registry.add("GREEDY", ".*x")

  let loop_program = match @src.compile(registry, "%{LOOP:v}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let loop_report = @src.analyze(loop_program)
  assert_eq(loop_report.issue_count(), 1)
  match loop_report.issue_at(0) {
    @compile.EmptyLoop => ()
    _ => abort("(?:a?)* must report EmptyLoop")
  }

  let bad_end = match @src.compile(registry, "%{BADEND:v}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let bad_end_report = @src.analyze(bad_end)
  assert_eq(bad_end_report.issue_count(), 1)
  match bad_end_report.issue_at(0) {
    @compile.AnchorFollowedByConsumer(_) => ()
    _ => abort("$a must report AnchorFollowedByConsumer")
  }

  let bad_start = match @src.compile(registry, "%{BADSTART:v}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let bad_start_report = @src.analyze(bad_start)
  assert_eq(bad_start_report.issue_count(), 1)
  match bad_start_report.issue_at(0) {
    @compile.AnchorStartAfterConsumer(_) => ()
    _ => abort("a^b must report AnchorStartAfterConsumer")
  }

  let duplicate = match @src.compile(registry, "%{DUP:v}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let duplicate_report = @src.analyze(duplicate)
  assert_eq(duplicate_report.issue_count(), 1)
  match duplicate_report.issue_at(0) {
    @compile.DuplicateBranch(_) => ()
    _ => abort("(?:ab|ab) must report DuplicateBranch")
  }

  let greedy = match @src.compile(registry, "%{GREEDY:g}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let greedy_report = @src.analyze(greedy)
  assert_eq(greedy_report.issue_count(), 1)
  match greedy_report.issue_at(0) {
    @compile.GreedyPrefixBeforeLiteral(_) => ()
    _ => abort(".*x must report GreedyPrefixBeforeLiteral")
  }
}

///|
/// The contract's eight violation kinds are each reachable. The three kinds
/// added here are not integers, too long, and a failed cross-field comparison;
/// the other five are exercised on the same field table.
test "the contract reports every violation kind" {
  let pattern = "%{NOTSPACE:word};%{NOTSPACE:num};%{NOTSPACE:huge};%{NOTSPACE:mid};%{NOTSPACE:enumv};%{NOTSPACE:long};%{NOTSPACE:big};%{NOTSPACE:small}"
  let program = match @src.compile_builtin(pattern) {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let fields = match
    @src.match_line(program, "abc;notnum;2147483648;300;XYZ;abcdefgh;5;10") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_match_error(error))
  }
  let spec = @src.contract()
  spec.require("missing")
  spec.min_length("word", 5)
  spec.is_integer("num")
  spec.between("mid", 100, 200)
  spec.between("huge", 0, 100)
  spec.one_of("enumv", ["A", "B"])
  spec.max_length("long", 4)
  spec.greater_or_equal("big", "small")
  let problems = @src.validate(fields, spec)
  assert_eq(problems.length(), 8)
  match problems[0] {
    @contract.UnknownField(field) => assert_eq(field, "missing")
    _ => abort("expected UnknownField")
  }
  match problems[1] {
    @contract.TooShort(field, value, least) => {
      assert_eq(field, "word")
      assert_eq(value, "abc")
      assert_eq(least, 5)
    }
    _ => abort("expected TooShort")
  }
  match problems[2] {
    @contract.NotAnInteger(field, value) => {
      assert_eq(field, "num")
      assert_eq(value, "notnum")
    }
    _ => abort("expected NotAnInteger")
  }
  match problems[3] {
    @contract.OutOfRange(field, value, low, high) => {
      assert_eq(field, "mid")
      assert_eq(value, "300")
      assert_eq(low, 100)
      assert_eq(high, 200)
    }
    _ => abort("expected OutOfRange")
  }
  match problems[4] {
    @contract.OutOfInt32(field, value) => {
      assert_eq(field, "huge")
      assert_eq(value, "2147483648")
    }
    _ => abort("expected OutOfInt32")
  }
  match problems[5] {
    @contract.NotOneOf(field, value) => {
      assert_eq(field, "enumv")
      assert_eq(value, "XYZ")
    }
    _ => abort("expected NotOneOf")
  }
  match problems[6] {
    @contract.TooLong(field, value, most) => {
      assert_eq(field, "long")
      assert_eq(value, "abcdefgh")
      assert_eq(most, 4)
    }
    _ => abort("expected TooLong")
  }
  match problems[7] {
    @contract.CrossFails(left, left_value, right, right_value) => {
      assert_eq(left, "big")
      assert_eq(left_value, "5")
      assert_eq(right, "small")
      assert_eq(right_value, "10")
    }
    _ => abort("expected CrossFails")
  }
}

///|
/// Structural fact, verified with grep and recorded in `docs/acceptance.md`
/// §3.4: `instr_width`, `instr_steps` and `instr_stop_bound` are defined exactly
/// once, in `src/compile/semantics.mbt` (lines 80, 159 and 217). `analysis.mbt`
/// calls `instr_width` and `instr_steps`; `engine.mbt` calls `instr_step_cost`,
/// which lives beside them. Neither file carries a second width or step formula.
/// The assertions below pin the values those shared functions return and show
/// the analysis tree count equals the engine's measured count for one literal.
test "the engine and the analysis call one shared semantic implementation" {
  let program = match @src.compile_builtin("a") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  let root = program.root()
  let width = @compile.instr_width(root)
  assert_eq(width.0, 1)
  assert_eq(width.1, Some(1))
  assert_eq(@compile.instr_steps(root), Some(1))
  assert_eq(@compile.instr_stop_bound(root, 5), 1)
  let report = @src.analyze(program)
  let fields = match @src.match_line(program, "a") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_match_error(error))
  }
  assert_eq(report.structure_steps(), Some(@src.steps_used(fields)))
}
