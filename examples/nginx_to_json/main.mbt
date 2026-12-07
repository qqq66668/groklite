///|
/// Turn access-log lines into key=value output, then hold them to a contract.
///
/// The first line is clean and passes. The second carries a status no real server
/// sends, and the contract rejects it before it can reach a warehouse. The output
/// is what continuous integration compares against the README snippet, so the
/// documented result cannot drift away from the real one.
fn show(line : String) -> Unit {
  let pattern = "%{IP:client} %{WORD:method} %{STATUS:status} %{POSINT:bytes}"
  match @src.compile_builtin(pattern) {
    Err(error) =>
      println("compile error: " + @src.describe_compile_error(error))
    Ok(program) =>
      match @src.match_line(program, line) {
        Err(error) =>
          println("match error: " + @src.describe_match_error(error))
        Ok(fields) => {
          let total = @src.field_total(fields)
          let mut index = 0
          while index < total {
            let name = @src.field_name(fields, index)
            let value = match @src.field_value(fields, name) {
              Some(text) => text
              None => ""
            }
            println(name + "=" + value)
            index = index + 1
          }
          let spec = @src.contract()
          spec.between("status", 100, 599)
          spec.between("bytes", 0, 2147483647)
          let problems = @src.validate(fields, spec)
          if problems.length() == 0 {
            println("violations=0")
          } else {
            let mut p = 0
            while p < problems.length() {
              println("violation=" + @src.describe_violation(problems[p]))
              p = p + 1
            }
          }
        }
      }
  }
}

///|
fn main {
  show("10.0.0.7 GET 404 1234")
  show("10.0.0.7 GET 999 1234")
}
