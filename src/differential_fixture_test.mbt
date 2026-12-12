///|
/// Fixed offline fixture for the 20 differential cases. The Python runner is
/// only used to regenerate the report; this test does not import pygrok.
struct DifferentialCase {
  id : String
  pattern : String
  line : String
  expected : Array[(String, String)]
  matches : Bool
}

///|
fn differential_cases() -> Array[DifferentialCase] {
  [
    {
      id: "diff-01",
      pattern: "%{IP:client} %{WORD:method} %{STATUS:status} %{POSINT:bytes}",
      line: "10.0.0.7 GET 404 1234",
      expected: [
        ("client", "10.0.0.7"),
        ("method", "GET"),
        ("status", "404"),
        ("bytes", "1234"),
      ],
      matches: true,
    },
    {
      id: "diff-02",
      pattern: "%{IP:client} %{WORD:method} %{STATUS:status} %{POSINT:bytes}",
      line: "10.0.0.7 GET 999 1234",
      expected: [
        ("client", "10.0.0.7"),
        ("method", "GET"),
        ("status", "999"),
        ("bytes", "1234"),
      ],
      matches: true,
    },
    {
      id: "diff-03",
      pattern: "%{WORD:method} %{NOTSPACE:path}",
      line: "GET /a/b?x=1&y=2",
      expected: [("method", "GET"), ("path", "/a/b?x=1&y=2")],
      matches: true,
    },
    {
      id: "diff-04",
      pattern: "%{HOST:host} %{NUMBER:port}",
      line: "example.com 8080",
      expected: [("host", "example.com"), ("port", "8080")],
      matches: true,
    },
    {
      id: "diff-05",
      pattern: "%{SYSLOGTIMESTAMP:ts} %{HOST:host} %{WORD:prog}",
      line: "May 11 15:17:02 meow.soy.se CRON",
      expected: [
        ("ts", "May 11 15:17:02"),
        ("host", "meow.soy.se"),
        ("prog", "CRON"),
      ],
      matches: true,
    },
    {
      id: "diff-06",
      pattern: "%{HTTPDATE:ts} %{TZ:tz}",
      line: "24/Feb/2015:23:13:42 +0000",
      expected: [("ts", "24/Feb/2015:23:13:42"), ("tz", "+0000")],
      matches: true,
    },
    {
      id: "diff-07",
      pattern: "%{QS:quoted}",
      line: "\"hello world\"",
      expected: [("quoted", "\"hello world\"")],
      matches: true,
    },
    {
      id: "diff-08",
      pattern: "%{GREEDYDATA:msg}",
      line: "anything goes here",
      expected: [("msg", "anything goes here")],
      matches: true,
    },
    {
      id: "diff-09",
      pattern: "%{IP:client} %{NOTSPACE:user}",
      line: "192.168.1.1 a.user",
      expected: [("client", "192.168.1.1"), ("user", "a.user")],
      matches: true,
    },
    {
      id: "diff-10",
      pattern: "%{WORD:a} %{WORD:b} %{WORD:c}",
      line: "alpha beta gamma",
      expected: [("a", "alpha"), ("b", "beta"), ("c", "gamma")],
      matches: true,
    },
    {
      id: "diff-11",
      pattern: "%{NUMBER:n}",
      line: "00123",
      expected: [("n", "00123")],
      matches: true,
    },
    {
      id: "diff-12",
      pattern: "%{INT:i}",
      line: "-42",
      expected: [("i", "-42")],
      matches: true,
    },
    {
      id: "diff-13",
      pattern: "%{STATUS:s}",
      line: "200",
      expected: [("s", "200")],
      matches: true,
    },
    {
      id: "diff-14",
      pattern: "%{HOST:h}",
      line: "a-b.c_d",
      expected: [("h", "a-b.c_d")],
      matches: true,
    },
    {
      id: "diff-15",
      pattern: "%{NOTSPACE:x}",
      line: "a|b",
      expected: [("x", "a|b")],
      matches: true,
    },
    {
      id: "diff-16",
      pattern: "%{GREEDYDATA:msg}",
      line: "",
      expected: [("msg", "")],
      matches: true,
    },
    {
      id: "diff-17",
      pattern: "%{IP:client} %{WORD:method} %{STATUS:status} %{POSINT:bytes}",
      line: "10.0.0.7 GET 404 0",
      expected: [],
      matches: false,
    },
    {
      id: "diff-18",
      pattern: "%{WORD:method} %{WORD:path}",
      line: "GET /a",
      expected: [],
      matches: false,
    },
    {
      id: "diff-19",
      pattern: "%{HOST:host}",
      line: "bad host",
      expected: [],
      matches: false,
    },
    {
      id: "diff-20",
      pattern: "%{NUMBER:n}",
      line: "12x",
      expected: [],
      matches: false,
    },
  ]
}

///|
fn check_differential_case(case : DifferentialCase) -> Unit raise {
  let program = match @src.compile_builtin(case.pattern) {
    Ok(program) => program
    Err(_) => abort("differential " + case.id + ": pattern did not compile")
  }
  if case.matches {
    check_real_sample({
      id: case.id,
      source: "docs/fixtures/differential_cases.tsv",
      pattern: case.pattern,
      line: case.line,
      expected: case.expected,
    })
  } else {
    match @src.match_line(program, case.line) {
      Ok(_) => abort("differential " + case.id + ": expected no match")
      Err(error) =>
        assert_eq(
          @src.describe_match_error(error),
          "line does not match the pattern",
        )
    }
  }
}

///|
test "differential fixtures keep their recorded field maps" {
  let cases = differential_cases()
  assert_eq(cases.length(), 20)
  for case in cases {
    check_differential_case(case)
  }
}
