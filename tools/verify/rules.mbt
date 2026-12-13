///|
/// Count and name the built-in rules, so the number quoted in the README and the
/// proposal can be checked against the registry the library actually ships.
///
/// The count comes from `Registry::size`, not from a grep over the source file:
/// a rule added in `builtin()` appears here without any change to this tool.
fn print_rules() -> Unit {
  let registry = @registry.builtin()
  let names = registry.names
  for i = 0; i < names.length(); i = i + 1 {
    println(names[i])
  }
  println("builtin_rules=" + registry.size().to_string())
}
