///|
/// One element of a parsed pattern.
///
/// A pattern is a sequence of segments that must match in order. Literal text
/// matches itself; a reference matches one named rule and contributes the matched
/// text to the result when it carries a field name.
pub enum Segment {
  Literal(String)
  Ref(PatternRef)
}

///|
/// A reference to a named rule, written `%{NAME}` or `%{NAME:field}`.
///
/// A field is required by default. Writing `%{NAME:field?}` marks it optional:
/// the reference may be skipped when the rule does not match here, and the field
/// table then reports the field as absent rather than as an empty value.
pub struct PatternRef {
  name : String
  field : String?
  optional : Bool
}

///|
/// A pattern parsed into its ordered segments.
pub struct Pattern {
  segments : Array[Segment]
}

///|
/// Number of top-level segments in the pattern.
pub fn Pattern::segment_count(self : Pattern) -> Int32 {
  self.segments.length()
}
