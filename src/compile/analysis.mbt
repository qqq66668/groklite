///|
/// A static finding about a compiled program.
pub enum Issue {
  EmptyLoop
  AnchorFollowedByConsumer(Int32)
  AnchorStartAfterConsumer(Int32)
  DuplicateBranch(Int32)
  /// An unbounded repetition that can consume anything is followed by an
  /// instruction that only matches specific text. The engine has to try every
  /// stop of the repetition before the tail can match, which is the shape that
  /// once made a long line fail as if it had not matched at all.
  GreedyPrefixBeforeLiteral(Int32)
}

///|
/// Static bounds and findings for one compiled program.
///
/// Bounds are expressed in characters. `None` means the program is not bounded on
/// that axis, which happens as soon as an unbounded repetition over a body that
/// consumes at least one character appears. `analyze_for` resolves such a bound
/// against a concrete input length; `analyze` keeps it open.
pub struct Analysis {
  min_length : Int32
  max_length : Int32?
  structure : Int32?
  field_max : Array[Int32?]
  issues : Array[Issue]
}

///|
/// Minimum number of characters the program must consume.
pub fn Analysis::min_chars(self : Analysis) -> Int32 {
  self.min_length
}

///|
/// Maximum number of characters the program may consume, or none when unbounded.
pub fn Analysis::max_chars(self : Analysis) -> Int32? {
  self.max_length
}

///|
/// Instruction visits in the compiled tree, or none when unbounded.
///
/// This counts every node the engine visits, including sequence, alternation,
/// repetition and capture nodes. It is produced by the same `instr_steps`
/// function the engine's per-visit cost comes from, so a measured run and this
/// figure are the same quantity, not two independent estimates.
pub fn Analysis::structure_steps(self : Analysis) -> Int32? {
  self.structure
}

///|
/// Whether the program declares a field at this slot.
///
/// `field_bound` returns none both for an unbounded slot and for a slot that is
/// not in the table, so a caller that must tell the two apart asks this first.
pub fn Analysis::has_slot(self : Analysis, slot : Int32) -> Bool {
  slot >= 0 && slot < self.field_max.length()
}

///|
/// Maximum capture length of one field slot, or none when unbounded.
/// An out-of-range slot is reported as none, not as a fatal index.
pub fn Analysis::field_bound(self : Analysis, slot : Int32) -> Int32? {
  if slot < 0 || slot >= self.field_max.length() {
    None
  } else {
    self.field_max[slot]
  }
}

///|
/// Number of findings.
pub fn Analysis::issue_count(self : Analysis) -> Int32 {
  self.issues.length()
}

///|
/// The finding at one index.
pub fn Analysis::issue_at(self : Analysis, index : Int32) -> Issue {
  // An index outside the list is a caller bug, but reporting it as data keeps a
  // log pipeline from aborting the host on one bad index.
  if index < 0 || index >= self.issues.length() {
    EmptyLoop
  } else {
    self.issues[index]
  }
}

///|
fn pick_max(left : Int32?, right : Int32?) -> Int32? {
  match left {
    None => None
    Some(l) =>
      match right {
        None => None
        Some(r) => Some(if l > r { l } else { r })
      }
  }
}

///|
fn add_clamped(left : Int32, right : Int32) -> Int32 {
  if right > 0 && left > 2147483647 - right {
    2147483647
  } else {
    left + right
  }
}

///|
/// Whether an instruction can match without consuming a character.
fn nullable(instr : Instr) -> Bool {
  match instr {
    Char(_) => false
    AnyChar => false
    Shorthand(_) => false
    Class(_, _) => false
    AnchorStart => true
    AnchorEnd => true
    Capture(_, inner) => nullable(inner)
    Seq(items) => {
      let mut all = true
      for item in items {
        if !nullable(item) {
          all = false
        }
      }
      all
    }
    Alt(items) => {
      let mut any = false
      for item in items {
        if nullable(item) {
          any = true
        }
      }
      any
    }
    Repeat(inner, low, _) => low == 0 || nullable(inner)
  }
}

///|
/// Whether an instruction is an unbounded repetition over something that can
/// consume any character. Such a prefix is the one whose every stop the engine
/// must try before a following literal can be checked.
fn consumes_anything(instr : Instr) -> Bool {
  match instr {
    Repeat(inner, _, high) =>
      if high < 0 {
        match inner {
          AnyChar => true
          // A negated class that excludes at least one character is not
          // "anything": a following literal made of an excluded character stops
          // the repetition immediately, which is the cheapest case there is.
          // Only an empty negated class really matches every character.
          Class(negated, items) => negated && items.length() == 0
          Repeat(_, _, _) => consumes_anything(inner)
          Capture(_, within) => consumes_anything(within)
          _ => false
        }
      } else {
        false
      }
    Capture(_, inner) => consumes_anything(inner)
    _ => false
  }
}

///|
/// Whether an instruction can only match one particular text, which is what makes
/// a greedy prefix expensive: the tail cannot narrow the stop it needs.
fn demands_literal(instr : Instr) -> Bool {
  match instr {
    Char(_) => true
    Class(false, items) => {
      let mut index = 0
      let mut single = false
      while index < items.length() {
        match items[index] {
          Single(_) => single = true
          Range(_, _) => single = false
          ClassShorthand(_) => single = false
        }
        index = index + 1
      }
      single && items.length() == 1
    }
    Seq(items) => {
      let mut index = 0
      let mut found = false
      while index < items.length() {
        if demands_literal(items[index]) {
          found = true
        }
        index = index + 1
      }
      found
    }
    Capture(_, inner) => demands_literal(inner)
    _ => false
  }
}

///|
fn collect_issues(instr : Instr, issues : Array[Issue]) -> Unit {
  match instr {
    Char(_) => ()
    AnyChar => ()
    Shorthand(_) => ()
    Class(_, _) => ()
    AnchorStart => ()
    AnchorEnd => ()
    Capture(_, inner) => collect_issues(inner, issues)
    Seq(items) => {
      let mut consumed_before = false
      let mut index = 0
      while index < items.length() {
        let item = items[index]
        let (item_low, _) = instr_width(item)
        match item {
          AnchorStart =>
            if consumed_before {
              issues.push(AnchorStartAfterConsumer(index))
            }
          AnchorEnd => {
            let mut later = index + 1
            let mut bad = false
            while later < items.length() {
              let (later_low, _) = instr_width(items[later])
              if later_low > 0 {
                bad = true
              }
              later = later + 1
            }
            if bad {
              issues.push(AnchorFollowedByConsumer(index))
            }
          }
          _ => ()
        }
        if consumes_anything(item) {
          let mut later = index + 1
          let mut fixed = false
          while later < items.length() {
            if demands_literal(items[later]) {
              fixed = true
            }
            later = later + 1
          }
          if fixed {
            issues.push(GreedyPrefixBeforeLiteral(index))
          }
        }
        if item_low > 0 {
          consumed_before = true
        }
        collect_issues(item, issues)
        index = index + 1
      }
    }
    Alt(items) => {
      let mut index = 0
      while index < items.length() {
        let rendered = render_instr(items[index])
        let mut earlier = 0
        let mut duplicate = false
        while earlier < index {
          if render_instr(items[earlier]) == rendered {
            duplicate = true
          }
          earlier = earlier + 1
        }
        if duplicate {
          issues.push(DuplicateBranch(index))
        }
        collect_issues(items[index], issues)
        index = index + 1
      }
    }
    Repeat(inner, _, high) => {
      if high < 0 && nullable(inner) {
        issues.push(EmptyLoop)
      }
      collect_issues(inner, issues)
    }
  }
}

///|
/// Static per-slot maximum capture width.
fn collect_field_max(instr : Instr, bounds : Array[Int32?]) -> Unit {
  match instr {
    Char(_) => ()
    AnyChar => ()
    Shorthand(_) => ()
    Class(_, _) => ()
    AnchorStart => ()
    AnchorEnd => ()
    Capture(slot, inner) => {
      let (_, inner_high) = instr_width(inner)
      bounds[slot] = pick_max(bounds[slot], inner_high)
      collect_field_max(inner, bounds)
    }
    Seq(items) =>
      for item in items {
        collect_field_max(item, bounds)
      }
    Alt(items) =>
      for item in items {
        collect_field_max(item, bounds)
      }
    Repeat(inner, _, _) => collect_field_max(inner, bounds)
  }
}

///|
/// Per-slot maximum width for a concrete input length.
///
/// A capture cannot consume characters that the rest of its sequence must still
/// match. The caller passes how many characters remain for the whole subtree;
/// a sequence subtracts the minimum widths before and after each item, and an
/// unbounded capture is capped by what is left instead of staying `None`.
fn collect_field_available(
  instr : Instr,
  available : Int32,
  bounds : Array[Int32?],
) -> Unit {
  match instr {
    Char(_) => ()
    AnyChar => ()
    Shorthand(_) => ()
    Class(_, _) => ()
    AnchorStart => ()
    AnchorEnd => ()
    Capture(slot, inner) => {
      let (_, inner_high) = instr_width(inner)
      let resolved = match inner_high {
        None => available
        Some(width) => if width > available { available } else { width }
      }
      bounds[slot] = pick_max(bounds[slot], Some(resolved))
      collect_field_available(inner, resolved, bounds)
    }
    Seq(items) => {
      let mut index = 0
      while index < items.length() {
        let mut before = 0
        let mut cursor = 0
        while cursor < index {
          before = add_clamped(before, instr_width(items[cursor]).0)
          cursor = cursor + 1
        }
        let mut after = 0
        cursor = index + 1
        while cursor < items.length() {
          after = add_clamped(after, instr_width(items[cursor]).0)
          cursor = cursor + 1
        }
        let used = add_clamped(before, after)
        let room = if used >= available { 0 } else { available - used }
        collect_field_available(items[index], room, bounds)
        index = index + 1
      }
    }
    Alt(items) =>
      for item in items {
        collect_field_available(item, available, bounds)
      }
    Repeat(inner, _, _) => collect_field_available(inner, available, bounds)
  }
}

///|
fn initial_bounds(program : Program) -> Array[Int32?] {
  let bounds : Array[Int32?] = []
  let mut slot = 0
  while slot < program.fields.length() {
    bounds.push(Some(0))
    slot = slot + 1
  }
  bounds
}

///|
fn analyse_with(
  program : Program,
  max_length : Int32?,
  field_max : Array[Int32?],
) -> Analysis {
  let (low, _) = instr_width(program.instr)
  let issues : Array[Issue] = []
  collect_issues(program.instr, issues)
  {
    min_length: low,
    max_length,
    structure: instr_steps(program.instr),
    field_max,
    issues,
  }
}

///|
/// Analyse a compiled program without running it.
///
/// The report answers questions a caller cannot ask a regular-expression engine:
/// how long a match can be, how large the compiled structure is, how long each field
/// can be, and whether the pattern contains a construct that cannot do what it looks
/// like it does.
///
/// These are necessary conditions, not a guarantee that a line matches: see
/// `docs/limits.md`. A caller that needs input-aware bounds calls `analyze_for`.
pub fn analyze(program : Program) -> Analysis {
  let bounds = initial_bounds(program)
  collect_field_max(program.instr, bounds)
  let (_, high) = instr_width(program.instr)
  analyse_with(program, high, bounds)
}

///|
/// Analyse a compiled program for an input of a known length.
///
/// An unbounded maximum resolves to the input length, and a field bound subtracts
/// what the rest of its sequence must still consume. The result still describes
/// what is possible, not what this particular line does: a pattern can be
/// satisfiable by the bounds and still reject the line.
pub fn analyze_for(program : Program, input_length : Int32) -> Analysis {
  let length = if input_length < 0 { 0 } else { input_length }
  let bounds = initial_bounds(program)
  collect_field_available(program.instr, length, bounds)
  let (_, high) = instr_width(program.instr)
  let resolved = match high {
    None => Some(length)
    Some(width) => Some(if width > length { length } else { width })
  }
  analyse_with(program, resolved, bounds)
}

///|
/// Render a finding as one stable line.
pub fn describe_issue(issue : Issue) -> String {
  match issue {
    EmptyLoop => "unbounded repetition over a body that can match nothing"
    AnchorFollowedByConsumer(at) =>
      "end anchor at index " +
      at.to_string() +
      " is followed by a consuming instruction"
    AnchorStartAfterConsumer(at) =>
      "start anchor at index " +
      at.to_string() +
      " follows a consuming instruction"
    DuplicateBranch(at) =>
      "alternation branch " + at.to_string() + " repeats an earlier branch"
    GreedyPrefixBeforeLiteral(at) =>
      "instruction " +
      at.to_string() +
      " is an unbounded repetition that can consume anything and is followed by a literal; every stop is tried before the tail can match"
  }
}
