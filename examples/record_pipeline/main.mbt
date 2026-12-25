///|
/// Show the four stages on one input: assemble, analyse, match, validate.
///
/// Each record is printed as one JSON object ready to feed a store: the record
/// metadata, the matched fields, and the contract problems. This example carries
/// the smallest JSON writer it needs; the library returns field tables and does
/// not serialize JSON itself.
fn json_string(text : String) -> String {
  let sb : StringBuilder = StringBuilder()
  sb.write_char('"')
  for c in text {
    let code = c.to_int()
    if code == 34 {
      sb.write_string("\\\"")
    } else if code == 92 {
      sb.write_string("\\\\")
    } else if code == 10 {
      sb.write_string("\\n")
    } else if code == 13 {
      sb.write_string("\\r")
    } else if code == 9 {
      sb.write_string("\\t")
    } else {
      sb.write_char(c)
    }
  }
  sb.write_char('"')
  sb.to_string()
}

///|
fn main {
  let lines : Array[String] = [
    "ERROR parse_failed", "    at parser.mbt:12", "Caused by: EOF", "", "WARN slow_query 1500",
  ]
  let loader = @src.assembler()
  loader.continue_on("Caused by:")
  let records = @src.assemble(loader, lines)

  let pattern = "%{WORD:level} %{WORD:event} %{NUMBER:ms}"
  match @src.compile_builtin(pattern) {
    Err(_) => println("compile failed")
    Ok(program) => {
      let report = @src.analyze(program)
      let hi = match report.max_chars() {
        Some(value) => value.to_string()
        None => "null"
      }
      let bounds = "{\"bounds\":{\"min\":" +
        report.min_chars().to_string() +
        ",\"max\":" +
        hi +
        ",\"issues\":" +
        report.issue_count().to_string() +
        "}}"
      println(bounds)

      let spec = @src.contract()
      spec.one_of("level", ["ERROR", "WARN", "INFO"])
      spec.between("ms", 0, 1000)

      let mut r = 0
      while r < records.length() {
        let record = records[r]
        let header = lines[@src.record_first_line(record) - 1]
        match @src.match_line(program, header) {
          Err(_) =>
            println(
              "{\"record\":" +
              (r + 1).to_string() +
              ",\"lines\":" +
              @src.record_line_count(record).to_string() +
              ",\"first\":" +
              @src.record_first_line(record).to_string() +
              ",\"match\":\"failed\"}",
            )
          Ok(fields) => {
            let field_parts : Array[String] = []
            let mut i = 0
            while i < @src.field_total(fields) {
              let name = @src.field_name(fields, i)
              let value = match @src.field_value(fields, name) {
                Some(text) => text
                None => ""
              }
              field_parts.push(json_string(name) + ":" + json_string(value))
              i = i + 1
            }
            let mut field_json = "{"
            let mut j = 0
            while j < field_parts.length() {
              if j > 0 {
                field_json = field_json + ","
              }
              field_json = field_json + field_parts[j]
              j = j + 1
            }
            field_json = field_json + "}"

            let problems = @src.validate(fields, spec)
            let violation_parts : Array[String] = []
            let mut p = 0
            while p < problems.length() {
              violation_parts.push(
                json_string(@src.describe_violation(problems[p])),
              )
              p = p + 1
            }
            let mut violation_json = "["
            let mut k = 0
            while k < violation_parts.length() {
              if k > 0 {
                violation_json = violation_json + ","
              }
              violation_json = violation_json + violation_parts[k]
              k = k + 1
            }
            violation_json = violation_json + "]"

            println(
              "{\"record\":" +
              (r + 1).to_string() +
              ",\"lines\":" +
              @src.record_line_count(record).to_string() +
              ",\"first\":" +
              @src.record_first_line(record).to_string() +
              ",\"fields\":" +
              field_json +
              ",\"violations\":" +
              violation_json +
              "}",
            )
          }
        }
        r = r + 1
      }
    }
  }
}
