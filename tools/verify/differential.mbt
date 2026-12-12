///|
struct DiffCase {
  id : String
  pattern : String
  line : String
}

///|
/// Emit a machine-readable field table for tools/differential.py. One line per
/// field, then an END marker per case; a non-match is a single NO_MATCH line.
fn check_differential() -> Unit {
  for case in differential_cases() {
    match @src.compile_builtin(case.pattern) {
      Err(_) => {
        println(case.id + "\tNO_MATCH")
        println(case.id + "\tEND")
      }
      Ok(program) =>
        match @src.match_line(program, case.line) {
          Err(_) => {
            println(case.id + "\tNO_MATCH")
            println(case.id + "\tEND")
          }
          Ok(fields) => {
            let total = @src.field_total(fields)
            let mut index = 0
            while index < total {
              let name = @src.field_name(fields, index)
              let value = match @src.field_value(fields, name) {
                Some(text) => text
                None => ""
              }
              println(case.id + "\t" + name + "\t" + value)
              index = index + 1
            }
            println(case.id + "\tEND")
          }
        }
    }
  }
}
