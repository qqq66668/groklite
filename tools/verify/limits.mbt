///|
/// The five PCRE-shaped constructs that docs/limits.md says are accepted at
/// compile time but never match. Each case is checked on a line that would
/// match if the construct had its PCRE meaning.
fn check_limits() -> Unit {
  let cases : Array[(String, String)] = [
    ("[z-a]", "z"),
    ("[]", ""),
    ("[^]", "x"),
    ("(?=x)", "x"),
    ("a*?", "aaa"),
  ]
  for pair in cases {
    let pattern = pair.0
    let line = pair.1
    match @src.compile_builtin(pattern) {
      Err(error) =>
        fail(pattern + " compile: " + @src.describe_compile_error(error))
      Ok(program) =>
        match @src.match_line(program, line) {
          Ok(_) => fail(pattern + " unexpectedly matched [" + line + "]")
          Err(_) =>
            println(
              "PASS limits pattern=[" +
              pattern +
              "] line=[" +
              line +
              "] compile=ok match=refused",
            )
        }
    }
  }
  println("PASS limits 5/5")
}
