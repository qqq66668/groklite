///|
/// Turn a syslog stream into key=value lines on standard output.
///
/// Lines arrive one at a time, as a shipper sees them: `feed` returns the record a
/// line completes, and `finish` flushes the last one still open. Two patterns are
/// compiled and tried in order, and the first that matches the whole record wins,
/// which is what happens when one stream mixes formats.
fn main {
  let lines = ["Jan  5 14:22:01 web-01 sshd panic"]
  let syslog_pattern = "%{SYSLOGTIMESTAMP:ts} %{HOST:host} %{PROG:prog} %{GREEDYDATA:msg}"
  let access_pattern = "%{IP:client} %{WORD:method} %{STATUS:status}"
  match @src.compile_builtin(syslog_pattern) {
    Err(error) =>
      println("compile error: " + @src.describe_compile_error(error))
    Ok(syslog_program) =>
      match @src.compile_builtin(access_pattern) {
        Err(error) =>
          println("compile error: " + @src.describe_compile_error(error))
        Ok(access_program) => {
          let programs = [syslog_program, access_program]
          // Push lines as they arrive; the assembler decides where a record ends.
          let state = @src.stream(@src.assembler())
          let records = []
          for line in lines {
            for record in @src.feed(state, line) {
              records.push(record)
            }
          }
          for record in @src.finish(state) {
            records.push(record)
          }
          for record in records {
            match @src.match_first(programs, @src.record_text(record)) {
              Err(error) =>
                println("match error: " + @src.describe_match_error(error))
              Ok(hit) => {
                println("pattern=" + @src.first_pattern_index(hit).to_string())
                let fields = @src.first_fields(hit)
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
              }
            }
          }
        }
      }
  }
}
