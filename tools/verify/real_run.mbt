///|
fn all_samples() -> Array[Sample] {
  let out = []
  for sample in httpd_samples() {
    out.push(sample)
  }
  for sample in syslog_samples() {
    out.push(sample)
  }
  for sample in rfc5424_samples() {
    out.push(sample)
  }
  for sample in java_samples() {
    out.push(sample)
  }
  for sample in httpd_error_samples() {
    out.push(sample)
  }
  out
}

///|
fn check_sample(sample : Sample) -> Unit {
  match @src.compile_builtin(sample.pattern) {
    Err(error) =>
      fail(sample.id + " compile: " + @src.describe_compile_error(error))
    Ok(program) =>
      match @src.match_line(program, sample.line) {
        Err(error) =>
          fail(sample.id + " match: " + @src.describe_match_error(error))
        Ok(fields) => {
          let total = @src.field_total(fields)
          if total != sample.expected.length() {
            fail(
              sample.id +
              " field count: want " +
              sample.expected.length().to_string() +
              " got " +
              total.to_string(),
            )
          }
          for pair in sample.expected {
            let name = pair.0
            let want = pair.1
            match @src.field_value(fields, name) {
              Some(got) =>
                if got != want {
                  fail(
                    sample.id +
                    " " +
                    name +
                    ": want [" +
                    want +
                    "] got [" +
                    got +
                    "]",
                  )
                }
              None => fail(sample.id + " " + name + ": missing")
            }
          }
          println(
            "PASS " +
            sample.id +
            " fields=" +
            total.to_string() +
            " source=" +
            sample.source +
            " license=" +
            sample.license,
          )
        }
      }
  }
}

///|
fn check_real() -> Unit {
  let samples = all_samples()
  let mut field_assertions = 0
  for sample in samples {
    field_assertions = field_assertions + sample.expected.length()
    check_sample(sample)
  }
  println(
    "PASS samples=" +
    samples.length().to_string() +
    " field_assertions=" +
    field_assertions.to_string(),
  )
}

///|
fn debug_real() -> Unit {
  for sample in all_samples() {
    println(sample.id + " expected=" + sample.expected.length().to_string())
  }
}
