///|
/// The facade hands back the curated registry the patterns compile against.
test "builtin_registry returns the curated set" {
  let registry = @src.builtin_registry()
  assert_eq(registry.size(), 42)
}

///|
/// A known rule expands to a body; an unknown one is an error rather than a crash.
test "resolve_pattern expands a known rule and rejects an unknown one" {
  let registry = @src.builtin_registry()
  match @src.resolve_pattern(registry, "WORD") {
    Ok(body) => assert_eq(body.length() > 0, true)
    Err(error) => abort(@src.describe_registry_error(error))
  }
  match @src.resolve_pattern(registry, "NO_SUCH_RULE") {
    Ok(_) => abort("an unknown rule resolved")
    Err(_) => ()
  }
}

///|
/// The record accessors report what the assembler decided.
test "record accessors agree with the assembled record" {
  let records = @src.assemble(@src.assembler(), ["head", "  tail"])
  assert_eq(records.length(), 1)
  assert_eq(@src.record_line_count(records[0]), 2)
  assert_eq(@src.record_first_line(records[0]), 1)
  assert_eq(@src.record_text(records[0]).length(), 11)
}

///|
/// A truncated reference is a parse error, not a panic.
test "a truncated pattern is a parse error" {
  match @src.parse("%{WORD:name") {
    Ok(_) => abort("a truncated pattern parsed")
    Err(_) => ()
  }
}

///|
/// An empty pattern is answered, whichever way the parser decides.
test "an empty pattern is answered without a panic" {
  match @src.parse("") {
    Ok(_) => ()
    Err(_) => ()
  }
}

///|
/// An unknown rule name is a compile error, not a panic.
test "an unknown rule is a compile error" {
  match @src.compile_builtin("%{NO_SUCH_RULE:x}") {
    Ok(_) => abort("an unknown rule compiled")
    Err(_) => ()
  }
}

///|
/// Strict compilation is wired through the built-in facade as well.
test "strict builtin compilation refuses a flagged pattern" {
  match @src.compile_builtin_strict("%{DATA:a}x") {
    Ok(_) => abort("a flagged pattern compiled in strict mode")
    Err(_) => ()
  }
  match @src.compile_builtin_strict("%{WORD:a}") {
    Ok(_) => ()
    Err(error) =>
      abort(
        "a clean pattern was refused: " + @src.describe_compile_error(error),
      )
  }
}

///|
/// An oversized line is answered with a result, never with a crash.
test "an oversized line is answered without a panic" {
  let sb : StringBuilder = StringBuilder()
  let mut index = 0
  while index < 300000 {
    sb.write_char('a')
    index = index + 1
  }
  match @src.compile_builtin("%{WORD:w}") {
    Err(_) => abort("the setup pattern did not compile")
    Ok(program) =>
      match @src.match_line(program, sb.to_string()) {
        Ok(_) => ()
        Err(_) => ()
      }
  }
}

///|
test "double percent emits a literal percent, not a reference" {
  let escaped = match @src.compile_builtin("%%{WORD}") {
    Ok(program) => program
    Err(error) => abort(@src.describe_compile_error(error))
  }
  assert_eq(escaped.field_count(), 0)
}

///|
test "the CJK rule matches ideographs and mixes with literal text" {
  let program = match @src.compile_builtin("%{CJK:w}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  match @src.match_line(program, "中文日志") {
    Ok(fields) => assert_eq(fields.get("w"), Some("中文日志"))
    Err(error) => abort(@src.describe_failure(error))
  }
  let mixed = match @src.compile_builtin("状态:%{CJK:s}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  match @src.match_line(mixed, "状态:异常") {
    Ok(fields) => assert_eq(fields.get("s"), Some("异常"))
    Err(error) => abort(@src.describe_failure(error))
  }
}
