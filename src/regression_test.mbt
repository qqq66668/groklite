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
