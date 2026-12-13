///|
fn fail(message : String) -> Unit {
  println("FAIL " + message)
  @env.exit(1)
}

///|
fn main {
  let args = @env.args()
  let mode = if args.length() > 1 { args[1] } else { "real" }
  if mode == "real" {
    check_real()
  } else if mode == "limits" {
    check_limits()
  } else if mode == "differential" {
    check_differential()
  } else if mode == "rules" {
    print_rules()
  } else if mode == "debug" {
    debug_real()
  } else {
    println("unknown mode: " + mode)
  }
}
