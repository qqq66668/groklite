///|
/// The segment at an index.
///
/// An index outside the pattern yields an empty literal, which matches the empty
/// string. Reporting it as data keeps a caller that walked past the end from
/// aborting the host process.
pub fn Pattern::segment_at(self : Pattern, index : Int32) -> Segment {
  if index < 0 || index >= self.segments.length() {
    Literal("")
  } else {
    self.segments[index]
  }
}

///|
/// The rule name a reference points at.
pub fn PatternRef::ref_name(self : PatternRef) -> String {
  self.name
}

///|
/// The field name a reference carries, when it carries one.
pub fn PatternRef::ref_field(self : PatternRef) -> String? {
  self.field
}

///|
/// Whether the field a reference carries may be absent from a match.
///
/// Only an explicit trailing `?` on the field name makes it optional; a plain
/// field is required, which is the safe default for a log format.
pub fn PatternRef::ref_optional(self : PatternRef) -> Bool {
  self.optional
}
