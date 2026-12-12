///|
/// Probe a line against a pattern that must consume it exactly, and return the
/// field total together with every named value. Comparing the whole tuple is what
/// makes the line-ending cases field-for-field instead of not-panic checks.
fn probe_exact(line : String) -> (Int32, String?, String?) {
  let program = match @src.compile_builtin("%{WORD:verb} %{NUMBER:code}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  match @src.match_line(program, line) {
    Ok(fields) =>
      (
        @src.field_total(fields),
        @src.field_value(fields, "verb"),
        @src.field_value(fields, "code"),
      )
    Err(error) => abort(@src.describe_match_error(error))
  }
}

///|
/// Probe a line against a pattern with a trailing capture, so a line that still
/// carries its LF terminator can be compared field by field instead of failing.
fn probe_with_tail(line : String) -> (Int32, String?, String?, String?) {
  let program = match
    @src.compile_builtin("%{WORD:verb} %{NUMBER:code}%{DATA:tail}") {
    Ok(ready) => ready
    Err(error) => abort(@src.describe_compile_error(error))
  }
  match @src.match_line(program, line) {
    Ok(fields) =>
      (
        @src.field_total(fields),
        @src.field_value(fields, "verb"),
        @src.field_value(fields, "code"),
        @src.field_value(fields, "tail"),
      )
    Err(error) => abort(@src.describe_match_error(error))
  }
}

///|
/// A leading UTF-8 BOM is transport framing. The same text with and without it
/// must produce the same field total and the same values, not merely both match.
test "a leading BOM leaves every field equal to the BOM-free line" {
  let plain = probe_exact("GET 200")
  let bom = probe_exact("\u{FEFF}GET 200")
  assert_eq(plain.0, 2)
  assert_eq(bom.0, plain.0)
  assert_eq(bom.1, plain.1)
  assert_eq(bom.2, plain.2)
  assert_eq(bom.1, Some("GET"))
  assert_eq(bom.2, Some("200"))
}

///|
/// A CRLF-terminated line, with the LF removed by the caller's line split, must
/// reduce to exactly the LF-terminated line with its LF removed: the CR is
/// transport and disappears, and every field including the tail is equal.
///
/// The library does not read files, so "line" always means one line already
/// separated from its terminator; this is the shape the CRLF promise applies to.
test "a CRLF line split on LF leaves every field equal to the LF line" {
  let crlf_line = probe_with_tail("GET 200\u{D}")
  let lf_line = probe_with_tail("GET 200")
  assert_eq(crlf_line.0, 3)
  assert_eq(crlf_line.0, lf_line.0)
  assert_eq(crlf_line.1, lf_line.1)
  assert_eq(crlf_line.2, lf_line.2)
  assert_eq(crlf_line.3, lf_line.3)
  assert_eq(crlf_line.1, Some("GET"))
  assert_eq(crlf_line.2, Some("200"))
  assert_eq(crlf_line.3, Some(""))
}

///|
/// A lone trailing CR is transport as well, so the line matches the CR-free line
/// field for field. This is the CR-only case, separate from CRLF above.
test "a lone trailing CR leaves every field equal to the CR-free line" {
  let plain = probe_exact("GET 200")
  let cr = probe_exact("GET 200\u{D}")
  assert_eq(cr.0, plain.0)
  assert_eq(cr.1, plain.1)
  assert_eq(cr.2, plain.2)
  assert_eq(cr.1, Some("GET"))
  assert_eq(cr.2, Some("200"))
}

///|
/// The combination a Windows UTF-8 file actually produces, in the shape the
/// caller sees after splitting on LF: the BOM is gone and the CR is gone, so the
/// fields equal the plain line's fields exactly.
test "a leading BOM with a CRLF line leaves every field equal to the plain line" {
  let bom_crlf = probe_with_tail("\u{FEFF}GET 200\u{D}")
  let plain = probe_with_tail("GET 200")
  assert_eq(bom_crlf.0, plain.0)
  assert_eq(bom_crlf.1, plain.1)
  assert_eq(bom_crlf.2, plain.2)
  assert_eq(bom_crlf.3, plain.3)
  assert_eq(bom_crlf.1, Some("GET"))
  assert_eq(bom_crlf.2, Some("200"))
  assert_eq(bom_crlf.3, Some(""))
}
