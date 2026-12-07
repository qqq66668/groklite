///|
/// One shared semantic definition for a compiled instruction.
///
/// Both the engine and the static analysis call these functions. Keeping the
/// width, the visit cost and the branch multiplicity in one place is what stops
/// `analyze` from drifting away from what `seq_ends`, `alt_ends` and
/// `repeat_ends` actually do.

///|
fn sat_add(left : Int32, right : Int32) -> Int32 {
  if right > 0 && left > 2147483647 - right {
    2147483647
  } else {
    left + right
  }
}

///|
fn sat_mul(left : Int32, right : Int32) -> Int32 {
  if left <= 0 || right <= 0 {
    0
  } else if left > 2147483647 / right {
    2147483647
  } else {
    left * right
  }
}

///|
fn sat_pow(base : Int32, exponent : Int32) -> Int32 {
  if exponent <= 0 {
    1
  } else {
    let mut result = 1
    let mut factor = base
    let mut power = exponent
    while power > 0 {
      if power % 2 == 1 {
        result = sat_mul(result, factor)
      }
      power = power / 2
      if power > 0 {
        factor = sat_mul(factor, factor)
      }
    }
    result
  }
}

///|
fn add_high(left : Int32?, right : Int32?) -> Int32? {
  match left {
    None => None
    Some(l) =>
      match right {
        None => None
        Some(r) => Some(sat_add(l, r))
      }
  }
}

///|
fn max_high(left : Int32?, right : Int32?) -> Int32? {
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
/// Minimum and maximum characters one instruction can consume.
///
/// `None` on the maximum side means the instruction is not bounded; over an
/// input of length L the engine's own upper bound is L, which is what an
/// input-aware analysis resolves it to.
pub fn instr_width(instr : Instr) -> (Int32, Int32?) {
  match instr {
    Char(_) => (1, Some(1))
    AnyChar => (1, Some(1))
    Shorthand(_) => (1, Some(1))
    Class(_, _) => (1, Some(1))
    AnchorStart => (0, Some(0))
    AnchorEnd => (0, Some(0))
    Capture(_, inner) => instr_width(inner)
    Seq(items) => {
      let mut low = 0
      let mut high : Int32? = Some(0)
      for item in items {
        let (item_low, item_high) = instr_width(item)
        low = sat_add(low, item_low)
        high = add_high(high, item_high)
      }
      (low, high)
    }
    Alt(items) =>
      if items.length() == 0 {
        (0, Some(0))
      } else {
        let mut low = 0
        let mut high : Int32? = Some(0)
        let mut first = true
        for item in items {
          let (item_low, item_high) = instr_width(item)
          if first {
            low = item_low
            high = item_high
            first = false
          } else {
            if item_low < low {
              low = item_low
            }
            high = max_high(high, item_high)
          }
        }
        (low, high)
      }
    Repeat(inner, low, high) => {
      let (inner_low, inner_high) = instr_width(inner)
      let least = sat_mul(low, inner_low)
      match inner_high {
        None => (least, None)
        Some(width) =>
          if width == 0 {
            (least, Some(0))
          } else if high < 0 {
            (least, None)
          } else {
            (least, Some(sat_mul(high, width)))
          }
      }
    }
  }
}

///|
fn add_steps(left : Int32?, right : Int32?) -> Int32? {
  match left {
    None => None
    Some(l) =>
      match right {
        None => None
        Some(r) => Some(sat_add(l, r))
      }
  }
}

///|
/// Instructions one execution of the tree can visit, or none when a repetition
/// has no bound.
///
/// Every node counts as one visit, including a sequence, an alternation, a
/// capture and the repetition node itself. That is exactly what the engine
/// spends per `ends_of` call, so the static figure and the measured figure are
/// the same quantity rather than two estimates.
pub fn instr_steps(instr : Instr) -> Int32? {
  match instr {
    Char(_) => Some(instr_step_cost(instr))
    AnyChar => Some(instr_step_cost(instr))
    Shorthand(_) => Some(instr_step_cost(instr))
    Class(_, _) => Some(instr_step_cost(instr))
    AnchorStart => Some(instr_step_cost(instr))
    AnchorEnd => Some(instr_step_cost(instr))
    Capture(_, inner) =>
      add_steps(Some(instr_step_cost(instr)), instr_steps(inner))
    Seq(items) => {
      let mut total : Int32? = Some(instr_step_cost(instr))
      for item in items {
        total = add_steps(total, instr_steps(item))
      }
      total
    }
    Alt(items) => {
      let mut total : Int32? = Some(instr_step_cost(instr))
      for item in items {
        total = add_steps(total, instr_steps(item))
      }
      total
    }
    Repeat(inner, _, high) =>
      match instr_steps(inner) {
        None => None
        Some(inner_steps) =>
          if high < 0 {
            None
          } else {
            add_steps(
              Some(instr_step_cost(instr)),
              Some(sat_mul(high, inner_steps)),
            )
          }
      }
  }
}

///|
/// The step cost of visiting one instruction.
///
/// The engine spends this once per `ends_of` call. It is a function rather than
/// a literal so a future instruction with a different cost changes in one place
/// for both the engine and the analysis.
pub fn instr_step_cost(_instr : Instr) -> Int32 {
  1
}

///|
/// The largest number of partial matches one execution of `instr` can produce
/// over an input of `input_length` characters.
///
/// This is the "maximum stop positions per source" factor of the branch ceiling.
/// A repetition can stop once per input position, a sequence multiplies the
/// branch sets of its items, and an alternation adds them. Saturating arithmetic
/// keeps the product from wrapping negative.
pub fn instr_stop_bound(instr : Instr, input_length : Int32) -> Int32 {
  match instr {
    Char(_) => 1
    AnyChar => 1
    Shorthand(_) => 1
    Class(_, _) => 1
    AnchorStart => 1
    AnchorEnd => 1
    Capture(_, inner) => instr_stop_bound(inner, input_length)
    Seq(items) => {
      let mut total = 1
      for item in items {
        total = sat_mul(total, instr_stop_bound(item, input_length))
      }
      total
    }
    Alt(items) => {
      let mut total = 0
      for item in items {
        total = sat_add(total, instr_stop_bound(item, input_length))
      }
      if total == 0 {
        1
      } else {
        total
      }
    }
    Repeat(inner, low, high) => {
      let per_iteration = instr_stop_bound(inner, input_length)
      let iterations = if high < 0 { sat_add(input_length, 1) } else { high }
      if per_iteration == 0 {
        if low == 0 {
          1
        } else {
          0
        }
      } else if per_iteration == 1 {
        if low == 0 {
          sat_add(iterations, 1)
        } else {
          iterations
        }
      } else if low > iterations {
        0
      } else {
        // A repetition over a branching body grows geometrically, not linearly:
        // the frontier after k iterations is per^k. Sum the contributing terms
        // with saturating arithmetic; after a few terms the sum is already the
        // 32-bit ceiling, so the loop is bounded.
        let mut total = if low == 0 { 1 } else { 0 }
        let start = if low == 0 { 1 } else { low }
        let mut term = sat_pow(per_iteration, start)
        let mut index = start
        let mut contributed = 0
        while index <= iterations && contributed < 32 && total < 2147483647 {
          total = sat_add(total, term)
          term = sat_mul(term, per_iteration)
          index = index + 1
          contributed = contributed + 1
        }
        if index <= iterations {
          2147483647
        } else {
          total
        }
      }
    }
  }
}
