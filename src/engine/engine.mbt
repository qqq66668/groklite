///|
/// One recorded capture: which slot, and the half-open character span it covers.
pub struct Span {
  slot : Int32
  start : Int32
  stop : Int32
}

///|
/// A partial match: the position it reached and the spans recorded on the way.
pub struct Branch {
  stop : Int32
  spans : Array[Span]
}

///|
/// The field table of a successful match, in pattern order.
///
/// `present` is what separates a field that never participated in the chosen
/// path from one that matched the empty string. An absent optional field has a
/// `false` entry, `get` returns `None`, and its name is listed by
/// `absent_fields`; a present empty field has `true` and `Some("")`.
pub struct Fields {
  names : Array[String]
  values : Array[String]
  present : Array[Bool]
  absent : Array[String]
  matched : Int32
  steps : Int32
}

///|
/// Number of fields in the table.
pub fn Fields::size(self : Fields) -> Int32 {
  self.names.length()
}

///|
/// The field name at one index, in pattern order.
///
/// An index outside the table returns the empty string rather than aborting the
/// host: a bounds failure here is a caller bug, but it is reported as data, not
/// as a process kill, because a log pipeline must not die on one bad index.
pub fn Fields::name_at(self : Fields, index : Int32) -> String {
  if index < 0 || index >= self.names.length() {
    ""
  } else {
    self.names[index]
  }
}

///|
/// The value captured for the field at one index, or the empty string when the
/// index is outside the table or the field is absent.
pub fn Fields::value_at(self : Fields, index : Int32) -> String {
  if index < 0 || index >= self.values.length() {
    ""
  } else {
    self.values[index]
  }
}

///|
/// The value at one index, or none when the slot is outside the table or the
/// field did not participate in this match.
pub fn Fields::value_opt_at(self : Fields, index : Int32) -> String? {
  if index < 0 || index >= self.present.length() || !self.present[index] {
    None
  } else {
    Some(self.values[index])
  }
}

///|
/// Whether the field at one index participated in this match.
pub fn Fields::has_at(self : Fields, index : Int32) -> Bool {
  index >= 0 && index < self.present.length() && self.present[index]
}

///|
/// The value of a named field, or none when the pattern does not declare it or
/// the optional field was skipped.
pub fn Fields::get(self : Fields, name : String) -> String? {
  let mut index = 0
  let mut found : String? = None
  while index < self.names.length() {
    match found {
      None =>
        if self.names[index] == name {
          if self.present[index] {
            found = Some(self.values[index])
          }
        }
      Some(_) => ()
    }
    index = index + 1
  }
  found
}

///|
/// Whether this match produced the named field.
///
/// This is about the chosen path, not about the declaration: an optional field
/// that was skipped is declared but absent, so `has` is false and `get` is none.
pub fn Fields::has(self : Fields, name : String) -> Bool {
  match self.get(name) {
    Some(_) => true
    None => false
  }
}

///|
/// Names of the declared fields that did not participate in this match.
///
/// A required field is always present on a successful path; the list therefore
/// holds the optional fields the line did not carry. A caller that wants a
/// stricter format can assert this list is empty.
pub fn Fields::absent_fields(self : Fields) -> Array[String] {
  let out : Array[String] = []
  for name in self.absent {
    out.push(name)
  }
  out
}

///|
/// How many characters of the line the chosen path consumed.
///
/// For `match_line` this equals the normalised line length; for `match_prefix`
/// it is the length of the matched prefix.
pub fn Fields::matched_length(self : Fields) -> Int32 {
  self.matched
}

///|
/// Instructions visited by the search that produced this table.
///
/// This is the measured counterpart of `Analysis::structure_steps`; both are
/// counted with the same per-instruction cost.
pub fn Fields::steps_used(self : Fields) -> Int32 {
  self.steps
}

///|
/// Why a line could not be matched.
pub struct MatchFailure {
  furthest : Int32
  line_length : Int32
  expected : String
}

///|
/// The furthest position a failed search reached, and what it was trying there.
pub fn MatchFailure::furthest(self : MatchFailure) -> Int32 {
  self.furthest
}

///|
/// Length of the input line, so a caller can say "3 of 12".
pub fn MatchFailure::line_length(self : MatchFailure) -> Int32 {
  self.line_length
}

///|
/// The instruction the search was trying at the furthest position.
pub fn MatchFailure::expected(self : MatchFailure) -> String {
  self.expected
}

///|
/// Why a line could not be matched.
pub enum MatchError {
  NoMatch(MatchFailure)
  StepBudget(Int32, MatchFailure)
  /// The search was cut short by the branch ceiling rather than by the step
  /// budget. A caller that sees this must not be told to raise the budget: the
  /// answer is unknown, not "too expensive". `keep` is the number of branches
  /// retained at the last truncation and `drop` the total discarded; a caller
  /// can raise the ceiling with `match_line_with_limits` and retry.
  BranchOverflow(Int32, Int32, MatchFailure)
  /// The limit the caller passed is not a usable budget. Reporting this as an
  /// exhausted budget would send the caller to raise a number that is already
  /// wrong, so it is its own failure.
  BadLimit(Int32)
}

///|
/// Whether the result is "the answer is unknown" rather than "the line does not
/// match". A branch overflow is the only incomplete outcome; a step budget is a
/// complete refusal to answer.
pub fn MatchError::is_incomplete(self : MatchError) -> Bool {
  match self {
    BranchOverflow(_, _, _) => true
    _ => false
  }
}

///|
/// The kept and dropped branch counts of a truncated search, when there was one.
pub fn MatchError::branch_counts(self : MatchError) -> (Int32, Int32)? {
  match self {
    BranchOverflow(keep, drop, _) => Some((keep, drop))
    _ => None
  }
}

///|
/// A mutable probe, so the search can report where it got stuck.
priv struct Probe {
  furthest : Array[Int32]
  expected : Array[String]
}

///|
fn note_progress(probe : Probe, pos : Int32, instr : @compile.Instr) -> Unit {
  if pos > probe.furthest[0] {
    probe.furthest[0] = pos
    probe.expected[0] = @compile.render_instr(instr)
  }
}

///|
fn failure_of(input : Array[Char], probe : Probe) -> MatchFailure {
  let reached = if probe.furthest[0] < 0 { 0 } else { probe.furthest[0] }
  {
    furthest: reached,
    line_length: input.length(),
    expected: probe.expected[0],
  }
}

///|
fn char_code(c : Char) -> Int32 {
  c.to_int()
}

///|
fn digit_char(c : Char) -> Bool {
  let code = char_code(c)
  code >= 48 && code <= 57
}

///|
fn letter_char(c : Char) -> Bool {
  let code = char_code(c)
  (code >= 65 && code <= 90) || (code >= 97 && code <= 122)
}

///|
fn word_char(c : Char) -> Bool {
  digit_char(c) || letter_char(c) || c == '_'
}

///|
fn space_char(c : Char) -> Bool {
  let code = char_code(c)
  code == 32 || code == 9 || code == 10 || code == 13
}

///|
fn shorthand_char(kind : Char, c : Char) -> Bool {
  if kind == 'd' {
    digit_char(c)
  } else if kind == 'D' {
    !digit_char(c)
  } else if kind == 'w' {
    word_char(c)
  } else if kind == 'W' {
    !word_char(c)
  } else if kind == 's' {
    space_char(c)
  } else {
    !space_char(c)
  }
}

///|
fn class_item_hit(item : @compile.ClassItem, c : Char) -> Bool {
  match item {
    @compile.Single(want) => c == want
    @compile.Range(low, high) => {
      let code = char_code(c)
      code >= char_code(low) && code <= char_code(high)
    }
    @compile.ClassShorthand(kind) => shorthand_char(kind, c)
  }
}

///|
fn class_hit(
  negated : Bool,
  items : Array[@compile.ClassItem],
  c : Char,
) -> Bool {
  let mut index = 0
  let mut hit = false
  while index < items.length() {
    if class_item_hit(items[index], c) {
      hit = true
    }
    index = index + 1
  }
  if negated {
    !hit
  } else {
    hit
  }
}

///|
fn copy_spans(spans : Array[Span]) -> Array[Span] {
  let out : Array[Span] = []
  for span in spans {
    out.push(span)
  }
  out
}

///|
fn join_spans(left : Array[Span], right : Array[Span]) -> Array[Span] {
  let out = copy_spans(left)
  for span in right {
    out.push(span)
  }
  out
}

///|
fn push_span(spans : Array[Span], span : Span) -> Array[Span] {
  let out = copy_spans(spans)
  out.push(span)
  out
}

///|
fn single_branch(stop : Int32) -> Array[Branch] {
  let out : Array[Branch] = []
  out.push({ stop, spans: [], })
  out
}

///|
fn spend(budget : Array[Int32], instr : @compile.Instr) -> Unit {
  budget[0] = budget[0] + @compile.instr_step_cost(instr)
}

///|
/// The branch ceiling for a set fed by `sources` branches, each of which can
/// produce at most `per_source` partial matches.
///
/// The product is checked with a division first: a multiplication that exceeds
/// the 32-bit range wraps to a negative number, and a negative ceiling would
/// truncate every branch and leave the search with nothing to work on.
fn branch_capacity(sources : Int32, per_source : Int32) -> Int32 {
  if sources <= 0 || per_source <= 0 {
    1
  } else if sources > 2147483646 / per_source {
    2147483647
  } else {
    sources * per_source + 1
  }
}

///|
/// Truncate a branch set to a ceiling and remember what happened.
///
/// `tally` holds, in order: total dropped, kept at the last truncation, whether
/// any truncation happened, and an optional caller-supplied global ceiling.
/// Truncation is recorded separately from step exhaustion so a caller is never
/// told to raise a budget that cannot help.
fn cap_branches(
  branches : Array[Branch],
  tally : Array[Int32],
  limit : Int32,
) -> Array[Branch] {
  let mut effective = if limit <= 0 { 1 } else { limit }
  if tally[3] > 0 && tally[3] < effective {
    effective = tally[3]
  }
  if branches.length() > effective {
    tally[2] = 1
    tally[0] = tally[0] + (branches.length() - effective)
    tally[1] = effective
    let kept : Array[Branch] = []
    let mut index = 0
    while index < effective {
      kept.push(branches[index])
      index = index + 1
    }
    kept
  } else {
    branches
  }
}

///|
fn slice_text(input : Array[Char], start : Int32, stop : Int32) -> String {
  let sb : StringBuilder = StringBuilder()
  let mut index = start
  while index < stop && index < input.length() {
    sb.write_char(input[index])
    index = index + 1
  }
  sb.to_string()
}

///|
fn ends_of(
  instr : @compile.Instr,
  input : Array[Char],
  pos : Int32,
  budget : Array[Int32],
  tally : Array[Int32],
  probe : Probe,
) -> Array[Branch] {
  spend(budget, instr)
  note_progress(probe, pos, instr)
  let nothing : Array[Branch] = []
  if budget[0] > budget[1] {
    return nothing
  }
  let len = input.length()
  match instr {
    @compile.Char(want) =>
      if pos < len && input[pos] == want {
        single_branch(pos + 1)
      } else {
        nothing
      }
    @compile.AnyChar => if pos < len { single_branch(pos + 1) } else { nothing }
    @compile.AnchorStart => if pos == 0 { single_branch(pos) } else { nothing }
    @compile.AnchorEnd => if pos == len { single_branch(pos) } else { nothing }
    @compile.Shorthand(kind) =>
      if pos < len && shorthand_char(kind, input[pos]) {
        single_branch(pos + 1)
      } else {
        nothing
      }
    @compile.Class(negated, items) =>
      if pos < len && class_hit(negated, items, input[pos]) {
        single_branch(pos + 1)
      } else {
        nothing
      }
    @compile.Seq(items) => seq_ends(items, input, pos, budget, tally, probe)
    @compile.Alt(items) => alt_ends(items, input, pos, budget, tally, probe)
    @compile.Repeat(inner, low, high) =>
      repeat_ends(inner, low, high, input, pos, budget, tally, probe)
    @compile.Capture(slot, inner) =>
      capture_ends(slot, inner, input, pos, budget, tally, probe)
  }
}

///|
fn seq_ends(
  items : Array[@compile.Instr],
  input : Array[Char],
  pos : Int32,
  budget : Array[Int32],
  tally : Array[Int32],
  probe : Probe,
) -> Array[Branch] {
  let mut current : Array[Branch] = []
  current.push({ stop: pos, spans: [], })
  for item in items {
    let limit = branch_capacity(
      current.length(),
      @compile.instr_stop_bound(item, input.length()),
    )
    let next : Array[Branch] = []
    for branch in current {
      let pieces = ends_of(item, input, branch.stop, budget, tally, probe)
      for piece in pieces {
        next.push({
          stop: piece.stop,
          spans: join_spans(branch.spans, piece.spans),
        })
      }
    }
    current = cap_branches(next, tally, limit)
  }
  current
}

///|
fn alt_ends(
  items : Array[@compile.Instr],
  input : Array[Char],
  pos : Int32,
  budget : Array[Int32],
  tally : Array[Int32],
  probe : Probe,
) -> Array[Branch] {
  let len = input.length()
  let mut widest = 1
  for item in items {
    let bound = @compile.instr_stop_bound(item, len)
    if bound > widest {
      widest = bound
    }
  }
  let out : Array[Branch] = []
  for item in items {
    let pieces = ends_of(item, input, pos, budget, tally, probe)
    for piece in pieces {
      out.push(piece)
    }
  }
  cap_branches(out, tally, branch_capacity(items.length(), widest))
}

///|
fn repeat_ends(
  inner : @compile.Instr,
  low : Int32,
  high : Int32,
  input : Array[Char],
  pos : Int32,
  budget : Array[Int32],
  tally : Array[Int32],
  probe : Probe,
) -> Array[Branch] {
  let len = input.length()
  let cap = if high < 0 { len + 1 } else { high }
  let results : Array[Branch] = []
  if low == 0 {
    results.push({ stop: pos, spans: [], })
  }
  let mut frontier : Array[Branch] = []
  frontier.push({ stop: pos, spans: [], })
  let mut count = 0
  let mut going = true
  while going && count < cap {
    let next : Array[Branch] = []
    for branch in frontier {
      let pieces = ends_of(inner, input, branch.stop, budget, tally, probe)
      for piece in pieces {
        if piece.stop > branch.stop {
          next.push({
            stop: piece.stop,
            spans: join_spans(branch.spans, piece.spans),
          })
        }
      }
    }
    count = count + 1
    if next.length() == 0 {
      going = false
    } else {
      frontier = cap_branches(
        next,
        tally,
        branch_capacity(
          frontier.length(),
          @compile.instr_stop_bound(inner, len),
        ),
      )
      if count >= low {
        for branch in frontier {
          results.push(branch)
        }
      }
    }
  }
  let ordered : Array[Branch] = []
  let mut index = results.length() - 1
  while index >= 0 {
    ordered.push(results[index])
    index = index - 1
  }
  ordered
}

///|
fn capture_ends(
  slot : Int32,
  inner : @compile.Instr,
  input : Array[Char],
  pos : Int32,
  budget : Array[Int32],
  tally : Array[Int32],
  probe : Probe,
) -> Array[Branch] {
  let pieces = ends_of(inner, input, pos, budget, tally, probe)
  let out : Array[Branch] = []
  for piece in pieces {
    out.push({
      stop: piece.stop,
      spans: push_span(piece.spans, { slot, start: pos, stop: piece.stop, }),
    })
  }
  out
}

///|
/// Strip a leading byte-order mark and one trailing carriage return.
///
/// A log line arrives with its terminator still attached: Windows input ends with a
/// carriage return, and the first line of a file can start with a byte-order mark.
/// Both would otherwise count as content and make a pattern fail at the end of the
/// line for a reason that has nothing to do with the pattern.
fn normalize_text(line : String) -> String {
  let raw : Array[Char] = []
  for c in line {
    raw.push(c)
  }
  let mut start = 0
  if raw.length() > 0 && raw[0].to_int() == 0xFEFF {
    start = 1
  }
  let mut stop = raw.length()
  if stop > start && raw[stop - 1].to_int() == 13 {
    stop = stop - 1
  }
  let sb : StringBuilder = StringBuilder()
  let mut index = start
  while index < stop {
    sb.write_char(raw[index])
    index = index + 1
  }
  sb.to_string()
}

///|
fn missing_required(program : @compile.Program, branch : Branch) -> String {
  let names = program.field_names()
  let mut slot = 0
  while slot < names.length() {
    if !program.is_optional_field(slot) {
      let mut found = false
      for span in branch.spans {
        if span.slot == slot {
          found = true
        }
      }
      if !found {
        return names[slot]
      }
    }
    slot = slot + 1
  }
  ""
}

///|
fn build_fields(
  program : @compile.Program,
  branch : Branch,
  input : Array[Char],
  steps : Int32,
) -> Fields {
  let names = program.field_names()
  let values : Array[String] = []
  let present : Array[Bool] = []
  let absent : Array[String] = []
  let mut slot = 0
  while slot < names.length() {
    let mut text = ""
    let mut found = false
    for span in branch.spans {
      if span.slot == slot {
        text = slice_text(input, span.start, span.stop)
        found = true
      }
    }
    values.push(text)
    present.push(found)
    if !found {
      absent.push(names[slot])
    }
    slot = slot + 1
  }
  { names, values, present, absent, matched: branch.stop, steps, }
}

///|
/// One search over one already-normalised line.
///
/// `prefix` chooses between whole-line matching (the default, equivalent to an
/// implicit `^...$`) and the longest prefix match. `cap_limit` is a caller
/// ceiling on branch retention; zero or less means the engine's derived ceiling.
fn match_impl(
  program : @compile.Program,
  line : String,
  step_limit : Int32,
  cap_limit : Int32,
  prefix : Bool,
) -> Result[Fields, MatchError] {
  let input : Array[Char] = []
  for c in line {
    input.push(c)
  }
  let probe : Probe = { furthest: [-1], expected: [""], }
  let budget : Array[Int32] = [0, step_limit]
  let tally : Array[Int32] = [0, 0, 0, cap_limit]
  let branches = ends_of(program.root(), input, 0, budget, tally, probe)
  let len = input.length()
  let mut chosen : Branch? = None
  let mut best = -1
  let mut first_missing = ""
  for branch in branches {
    let missing = missing_required(program, branch)
    if missing == "" {
      if prefix {
        if branch.stop > best {
          best = branch.stop
          chosen = Some(branch)
        }
      } else if branch.stop == len {
        match chosen {
          None => chosen = Some(branch)
          Some(_) => ()
        }
      }
    } else if first_missing == "" {
      first_missing = missing
    }
  }
  match chosen {
    Some(branch) => Ok(build_fields(program, branch, input, budget[0]))
    None => {
      let failure = failure_of(input, probe)
      if budget[0] > budget[1] {
        Err(StepBudget(step_limit, failure))
      } else if tally[2] > 0 {
        Err(BranchOverflow(tally[1], tally[0], failure))
      } else if first_missing != "" {
        Err(
          NoMatch({
            furthest: len,
            line_length: len,
            expected: "required field " + first_missing,
          }),
        )
      } else {
        Err(NoMatch(failure))
      }
    }
  }
}

///|
/// Match one line with an explicit step budget and branch ceiling.
///
/// A `branch_cap` of zero or less leaves the ceiling to the engine, which derives
/// it from the number of source branches and the most stops one source can
/// produce. A positive value is a caller ceiling: when it truncates the search,
/// the result is `BranchOverflow` with the kept and dropped counts, and the
/// caller can raise it and retry.
pub fn match_line_with_limits(
  program : @compile.Program,
  line : String,
  step_limit : Int32,
  branch_cap : Int32,
) -> Result[Fields, MatchError] {
  if step_limit <= 0 {
    Err(BadLimit(step_limit))
  } else {
    match_impl(program, normalize_text(line), step_limit, branch_cap, false)
  }
}

///|
/// Match one line with an explicit branch ceiling and the default step budget.
///
/// This is the convenience form of `match_line_with_limits` for a caller that
/// only wants to raise the branch ceiling after a `BranchOverflow`.
pub fn match_line_with_branch_limit(
  program : @compile.Program,
  line : String,
  branch_cap : Int32,
) -> Result[Fields, MatchError] {
  match_line_with_limits(program, line, 1000000, branch_cap)
}

///|
/// Match one line with an explicit step budget.
pub fn match_line_with_limit(
  program : @compile.Program,
  line : String,
  limit : Int32,
) -> Result[Fields, MatchError] {
  match_line_with_limits(program, line, limit, 0)
}

///|
/// Match one line against a compiled program with the default step budget.
///
/// The whole line must match: the entry point is equivalent to wrapping the
/// pattern in `^...$`. A caller that wants the old prefix behaviour uses
/// `match_prefix` explicitly.
pub fn match_line(
  program : @compile.Program,
  line : String,
) -> Result[Fields, MatchError] {
  match_line_with_limit(program, line, 1000000)
}

///|
/// Match the longest prefix of one line with an explicit step budget and branch
/// ceiling.
pub fn match_prefix_with_limits(
  program : @compile.Program,
  line : String,
  step_limit : Int32,
  branch_cap : Int32,
) -> Result[Fields, MatchError] {
  if step_limit <= 0 {
    Err(BadLimit(step_limit))
  } else {
    match_impl(program, normalize_text(line), step_limit, branch_cap, true)
  }
}

///|
/// Match the longest prefix of one line with an explicit step budget.
pub fn match_prefix_with_limit(
  program : @compile.Program,
  line : String,
  limit : Int32,
) -> Result[Fields, MatchError] {
  match_prefix_with_limits(program, line, limit, 0)
}

///|
/// Match the longest prefix with an explicit branch ceiling and the default step
/// budget.
pub fn match_prefix_with_branch_limit(
  program : @compile.Program,
  line : String,
  branch_cap : Int32,
) -> Result[Fields, MatchError] {
  match_prefix_with_limits(program, line, 1000000, branch_cap)
}

///|
/// Match the longest prefix of one line with the default step budget.
///
/// This is the opt-in alternative to the whole-line `match_line`. The returned
/// table reports how many characters the prefix covered.
pub fn match_prefix(
  program : @compile.Program,
  line : String,
) -> Result[Fields, MatchError] {
  match_prefix_with_limit(program, line, 1000000)
}

///|
/// Render a match failure as one stable line.
pub fn describe_match_error(error : MatchError) -> String {
  match error {
    NoMatch(_) => "line does not match the pattern"
    StepBudget(limit, _) =>
      "pattern exceeded the step budget of " + limit.to_string() + " steps"
    BranchOverflow(keep, drop, _) =>
      "search was truncated: kept " +
      keep.to_string() +
      " branches and dropped " +
      drop.to_string() +
      "; the line may match a pattern this engine cannot decide"
    BadLimit(limit) =>
      "the step limit must be positive, got " + limit.to_string()
  }
}

///|
/// Render why a line failed, with the position the search reached.
///
/// The summary stays stable for callers that only branch on success; this detail is
/// what a person needs while writing a pattern.
pub fn describe_failure(error : MatchError) -> String {
  match error {
    NoMatch(failure) =>
      "no match: reached position " +
      failure.furthest.to_string() +
      " of " +
      failure.line_length.to_string() +
      " while trying " +
      failure.expected
    StepBudget(limit, failure) =>
      "step budget of " +
      limit.to_string() +
      " exhausted at position " +
      failure.furthest.to_string() +
      " of " +
      failure.line_length.to_string() +
      " while trying " +
      failure.expected
    BranchOverflow(keep, drop, failure) =>
      "search truncated after keeping " +
      keep.to_string() +
      " branches and dropping " +
      drop.to_string() +
      " near position " +
      failure.furthest.to_string() +
      " of " +
      failure.line_length.to_string() +
      " while trying " +
      failure.expected
    BadLimit(limit) =>
      "the step limit must be positive, got " + limit.to_string()
  }
}
