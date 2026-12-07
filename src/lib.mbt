///|
/// Public facade of the module. Every caller-visible name is re-exported here.

///|
/// Parse pattern text into ordered segments.
pub fn parse(text : String) -> Result[@syntax.Pattern, @syntax.ParseError] {
  @syntax.parse(text)
}

///|
/// Render a parsed pattern in its stable one-line form.
pub fn render_pattern(pattern : @syntax.Pattern) -> String {
  @syntax.render_pattern(pattern)
}

///|
/// Render a parse failure as a headline and a caret line.
pub fn describe_error(error : @syntax.ParseError) -> String {
  @syntax.describe_error(error)
}

///|
/// Number of top-level segments in a parsed pattern.
pub fn segment_count(pattern : @syntax.Pattern) -> Int32 {
  pattern.segment_count()
}

///|
/// The curated built-in registry.
pub fn builtin_registry() -> @registry.Registry {
  @registry.builtin()
}

///|
/// Expand one named pattern into a body with no remaining references.
pub fn resolve_pattern(
  registry : @registry.Registry,
  name : String,
) -> Result[String, @registry.RegistryError] {
  @registry.resolve(registry, name)
}

///|
/// Render a registry failure as one stable line.
pub fn describe_registry_error(error : @registry.RegistryError) -> String {
  @registry.describe_registry_error(error)
}

///|
/// Compile pattern text into a program and its field table.
pub fn compile(
  registry : @registry.Registry,
  pattern_text : String,
) -> Result[@compile.Program, @compile.CompileError] {
  @compile.compile(registry, pattern_text)
}

///|
/// Compile pattern text and refuse any construct the static analysis flags.
///
/// The default `compile` stays lenient for compatibility; this entry point is the
/// opt-in strict mode.
pub fn compile_strict(
  registry : @registry.Registry,
  pattern_text : String,
) -> Result[@compile.Program, @compile.CompileError] {
  @compile.compile_strict(registry, pattern_text)
}

///|
/// Render a compile failure as one stable line.
pub fn describe_compile_error(error : @compile.CompileError) -> String {
  @compile.describe_compile_error(error)
}

///|
/// Render a compiled program, field table included.
pub fn render_program(program : @compile.Program) -> String {
  @compile.render_program(program)
}

///|
/// Compile pattern text against the curated built-in registry.
pub fn compile_builtin(
  pattern_text : String,
) -> Result[@compile.Program, @compile.CompileError] {
  @engine.compile_builtin(pattern_text)
}

///|
/// Compile pattern text against the curated registry in strict mode.
pub fn compile_builtin_strict(
  pattern_text : String,
) -> Result[@compile.Program, @compile.CompileError] {
  @engine.compile_builtin_strict(pattern_text)
}

///|
/// Match one line against a compiled program.
pub fn match_line(
  program : @compile.Program,
  line : String,
) -> Result[@engine.Fields, @engine.MatchError] {
  @engine.match_line(program, line)
}

///|
/// Match one line against a compiled program with an explicit step budget.
pub fn match_line_with_limit(
  program : @compile.Program,
  line : String,
  step_limit : Int32,
) -> Result[@engine.Fields, @engine.MatchError] {
  @engine.match_line_with_limit(program, line, step_limit)
}

///|
/// Match one line with an explicit step budget and branch ceiling.
pub fn match_line_with_limits(
  program : @compile.Program,
  line : String,
  step_limit : Int32,
  branch_cap : Int32,
) -> Result[@engine.Fields, @engine.MatchError] {
  @engine.match_line_with_limits(program, line, step_limit, branch_cap)
}

///|
/// Match one line with an explicit branch ceiling and the default step budget.
pub fn match_line_with_branch_limit(
  program : @compile.Program,
  line : String,
  branch_cap : Int32,
) -> Result[@engine.Fields, @engine.MatchError] {
  @engine.match_line_with_branch_limit(program, line, branch_cap)
}

///|
/// Match the longest prefix of one line against a compiled program.
pub fn match_prefix(
  program : @compile.Program,
  line : String,
) -> Result[@engine.Fields, @engine.MatchError] {
  @engine.match_prefix(program, line)
}

///|
/// Match the longest prefix with an explicit step budget.
pub fn match_prefix_with_limit(
  program : @compile.Program,
  line : String,
  step_limit : Int32,
) -> Result[@engine.Fields, @engine.MatchError] {
  @engine.match_prefix_with_limit(program, line, step_limit)
}

///|
/// Match the longest prefix with an explicit branch ceiling and the default step
/// budget.
pub fn match_prefix_with_branch_limit(
  program : @compile.Program,
  line : String,
  branch_cap : Int32,
) -> Result[@engine.Fields, @engine.MatchError] {
  @engine.match_prefix_with_branch_limit(program, line, branch_cap)
}

///|
/// Match the longest prefix with explicit step and branch ceilings.
pub fn match_prefix_with_limits(
  program : @compile.Program,
  line : String,
  step_limit : Int32,
  branch_cap : Int32,
) -> Result[@engine.Fields, @engine.MatchError] {
  @engine.match_prefix_with_limits(program, line, step_limit, branch_cap)
}

///|
/// The value of a named field, or none when the pattern does not declare it.
pub fn field_value(fields : @engine.Fields, name : String) -> String? {
  fields.get(name)
}

///|
/// Number of fields in one match result.
pub fn field_total(fields : @engine.Fields) -> Int32 {
  fields.size()
}

///|
/// Whether this match produced the named field.
pub fn field_present(fields : @engine.Fields, name : String) -> Bool {
  fields.has(name)
}

///|
/// Names of the declared fields that did not participate in this match.
pub fn absent_fields(fields : @engine.Fields) -> Array[String] {
  fields.absent_fields()
}

///|
/// How many characters of the line the match consumed.
pub fn matched_length(fields : @engine.Fields) -> Int32 {
  fields.matched_length()
}

///|
/// Instructions visited by the search that produced this table.
pub fn steps_used(fields : @engine.Fields) -> Int32 {
  fields.steps_used()
}

///|
/// Whether a match error means "the answer is unknown" rather than a miss.
pub fn match_error_is_incomplete(error : @engine.MatchError) -> Bool {
  error.is_incomplete()
}

///|
/// Kept and dropped branch counts of a truncated search, if it was truncated.
pub fn match_error_branch_counts(error : @engine.MatchError) -> (Int32, Int32)? {
  error.branch_counts()
}

///|
/// Render a match failure as one stable line.
pub fn describe_match_error(error : @engine.MatchError) -> String {
  @engine.describe_match_error(error)
}

///|
/// The field name at one index, in pattern order.
pub fn field_name(fields : @engine.Fields, index : Int32) -> String {
  fields.name_at(index)
}

///|
/// Try compiled programs in order and return the first one that matches.
pub fn match_first(
  programs : Array[@compile.Program],
  line : String,
) -> Result[@engine.FirstMatch, @engine.MatchError] {
  @engine.match_first(programs, line)
}

///|
/// Try compiled programs in order, with explicit step and branch ceilings.
pub fn match_first_with_limits(
  programs : Array[@compile.Program],
  line : String,
  step_limit : Int32,
  branch_cap : Int32,
) -> Result[@engine.FirstMatch, @engine.MatchError] {
  @engine.match_first_with_limits(programs, line, step_limit, branch_cap)
}

///|
/// Try compiled programs in order, with an explicit step budget per program.
pub fn match_first_with_limit(
  programs : Array[@compile.Program],
  line : String,
  step_limit : Int32,
) -> Result[@engine.FirstMatch, @engine.MatchError] {
  @engine.match_first_with_limit(programs, line, step_limit)
}

///|
/// Which program matched, counted from zero in the order it was tried.
pub fn first_pattern_index(hit : @engine.FirstMatch) -> Int32 {
  hit.first_pattern_index()
}

///|
/// The field table produced by the matching program.
pub fn first_fields(hit : @engine.FirstMatch) -> @engine.Fields {
  hit.first_matched_fields()
}

///|
/// Analyse a compiled program without running it.
pub fn analyze(program : @compile.Program) -> @compile.Analysis {
  @compile.analyze(program)
}

///|
/// Analyse a compiled program for an input of a known length.
pub fn analyze_for(
  program : @compile.Program,
  input_length : Int32,
) -> @compile.Analysis {
  @compile.analyze_for(program, input_length)
}

///|
/// Render a static finding as one stable line.
pub fn describe_issue(issue : @compile.Issue) -> String {
  @compile.describe_issue(issue)
}

///|
/// An empty field contract.
pub fn contract() -> @contract.Contract {
  @contract.contract()
}

///|
/// Validate a matched field table against a contract.
pub fn validate(
  fields : @engine.Fields,
  spec : @contract.Contract,
) -> Array[@contract.Violation] {
  @contract.validate(fields, spec)
}

///|
/// Render a contract violation as one stable line.
pub fn describe_violation(violation : @contract.Violation) -> String {
  @contract.describe_violation(violation)
}

///|
/// An assembler that treats an indented line as a continuation.
pub fn assembler() -> @record.Assembler {
  @record.assembler()
}

///|
/// Assemble physical lines into logical records.
pub fn assemble(
  loader : @record.Assembler,
  lines : Array[String],
) -> Array[@record.Record] {
  @record.assemble(loader, lines)
}

///|
/// The record text, physical lines joined with a newline.
pub fn record_text(record : @record.Record) -> String {
  record.text()
}

///|
/// The 1-based line number where the record starts.
pub fn record_first_line(record : @record.Record) -> Int32 {
  record.first_line()
}

///|
/// How many physical lines the record covers.
pub fn record_line_count(record : @record.Record) -> Int32 {
  record.line_count()
}

///|
/// Start a push-based record assembly for streams.
pub fn stream(loader : @record.Assembler) -> @record.StreamAssembler {
  @record.stream(loader)
}

///|
/// Feed one physical line; returns the record it completes, if any.
pub fn feed(
  state : @record.StreamAssembler,
  line : String,
) -> Array[@record.Record] {
  state.feed(line)
}

///|
/// Close the open record at the end of a stream.
pub fn finish(state : @record.StreamAssembler) -> Array[@record.Record] {
  state.finish()
}

///|
/// Render why a line failed, with the position the search reached.
pub fn describe_failure(error : @engine.MatchError) -> String {
  @engine.describe_failure(error)
}
