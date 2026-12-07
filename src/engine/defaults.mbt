///|
/// Compile pattern text against the curated built-in registry.
///
/// A caller that holds pattern text and wants a program uses this entry point;
/// the curated subset is what the text resolves against.
pub fn compile_builtin(
  pattern_text : String,
) -> Result[@compile.Program, @compile.CompileError] {
  @compile.compile(@registry.builtin(), pattern_text)
}

///|
/// Compile pattern text against the curated registry in strict mode.
///
/// A finding such as a greedy prefix before a literal is a hard error here; the
/// default `compile_builtin` keeps accepting it and reports it through `analyze`.
pub fn compile_builtin_strict(
  pattern_text : String,
) -> Result[@compile.Program, @compile.CompileError] {
  @compile.compile_strict(@registry.builtin(), pattern_text)
}
