///|
/// Generated from docs/fixtures/differential_cases.tsv by tools/differential.py.
/// Do not edit by hand; run `python tools/differential.py --emit`.
fn differential_cases() -> Array[DiffCase] {
  [
    {
      id: "diff-01",
      pattern: "%{IP:client} %{WORD:method} %{STATUS:status} %{POSINT:bytes}",
      line: "10.0.0.7 GET 404 1234",
    },
    {
      id: "diff-02",
      pattern: "%{IP:client} %{WORD:method} %{STATUS:status} %{POSINT:bytes}",
      line: "10.0.0.7 GET 999 1234",
    },
    {
      id: "diff-03",
      pattern: "%{WORD:method} %{NOTSPACE:path}",
      line: "GET /a/b?x=1&y=2",
    },
    {
      id: "diff-04",
      pattern: "%{HOST:host} %{NUMBER:port}",
      line: "example.com 8080",
    },
    {
      id: "diff-05",
      pattern: "%{SYSLOGTIMESTAMP:ts} %{HOST:host} %{WORD:prog}",
      line: "May 11 15:17:02 meow.soy.se CRON",
    },
    {
      id: "diff-06",
      pattern: "%{HTTPDATE:ts} %{TZ:tz}",
      line: "24/Feb/2015:23:13:42 +0000",
    },
    { id: "diff-07", pattern: "%{QS:quoted}", line: "\"hello world\"", },
    { id: "diff-08", pattern: "%{GREEDYDATA:msg}", line: "anything goes here", },
    {
      id: "diff-09",
      pattern: "%{IP:client} %{NOTSPACE:user}",
      line: "192.168.1.1 a.user",
    },
    {
      id: "diff-10",
      pattern: "%{WORD:a} %{WORD:b} %{WORD:c}",
      line: "alpha beta gamma",
    },
    { id: "diff-11", pattern: "%{NUMBER:n}", line: "00123", },
    { id: "diff-12", pattern: "%{INT:i}", line: "-42", },
    { id: "diff-13", pattern: "%{STATUS:s}", line: "200", },
    { id: "diff-14", pattern: "%{HOST:h}", line: "a-b.c_d", },
    { id: "diff-15", pattern: "%{NOTSPACE:x}", line: "a|b", },
    { id: "diff-16", pattern: "%{GREEDYDATA:msg}", line: "", },
    {
      id: "diff-17",
      pattern: "%{IP:client} %{WORD:method} %{STATUS:status} %{POSINT:bytes}",
      line: "10.0.0.7 GET 404 0",
    },
    { id: "diff-18", pattern: "%{WORD:method} %{WORD:path}", line: "GET /a", },
    { id: "diff-19", pattern: "%{HOST:host}", line: "bad host", },
    { id: "diff-20", pattern: "%{NUMBER:n}", line: "12x", },
  ]
}
