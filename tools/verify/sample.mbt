///|
struct Sample {
  id : String
  source : String
  license : String
  pattern : String
  line : String
  expected : Array[(String, String)]
}

///|
fn sample(
  id : String,
  source : String,
  pattern : String,
  line : String,
  expected : Array[(String, String)],
) -> Sample {
  { id, source, license: "Apache-2.0", pattern, line, expected, }
}
