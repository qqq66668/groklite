///|
/// Real access-log lines copied from the Apache-2.0 logstash-patterns-core
/// specifications. The expected values are the fields this project's pattern
/// text asks for, checked one by one rather than merely checking that a match
/// happened.
fn httpd_samples() -> Array[Sample] {
  let source = "https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/httpd_spec.rb"
  let pattern = "%{IP:client} %{NOTSPACE:ident} %{NOTSPACE:user} [%{HTTPDATE:ts} %{TZ:tz}] \"%{WORD:method} %{NOTSPACE:path} HTTP/%{BASE10NUM:http_version}\" %{NOTSPACE:status} %{NOTSPACE:bytes} %{QS:referrer} %{QS:agent}"
  [
    sample(
      "httpd-01",
      source,
      pattern,
      "83.149.9.216 - - [24/Feb/2015:23:13:42 +0000] \"GET /presentations/logstash-monitorama-2013/images/kibana-search.png HTTP/1.1\" 200 203023 \"http://semicomplete.com/presentations/logstash-monitorama-2013/\" \"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_9_1) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/32.0.1700.77 Safari/537.36\"",
      [
        ("client", "83.149.9.216"),
        ("ident", "-"),
        ("user", "-"),
        ("ts", "24/Feb/2015:23:13:42"),
        ("tz", "+0000"),
        ("method", "GET"),
        (
          "path", "/presentations/logstash-monitorama-2013/images/kibana-search.png",
        ),
        ("http_version", "1.1"),
        ("status", "200"),
        ("bytes", "203023"),
        (
          "referrer", "\"http://semicomplete.com/presentations/logstash-monitorama-2013/\"",
        ),
        (
          "agent", "\"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_9_1) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/32.0.1700.77 Safari/537.36\"",
        ),
      ],
    ),
    sample(
      "httpd-03",
      source,
      pattern,
      "83.149.9.216 - a.user [11/Jan/2020:23:05:27 +0100] \"OPTIONS /remote.php/ HTTP/1.1\" - 7908 \"-\" \"monitoring-client (v2.2)\"",
      [
        ("client", "83.149.9.216"),
        ("ident", "-"),
        ("user", "a.user"),
        ("ts", "11/Jan/2020:23:05:27"),
        ("tz", "+0100"),
        ("method", "OPTIONS"),
        ("path", "/remote.php/"),
        ("http_version", "1.1"),
        ("status", "-"),
        ("bytes", "7908"),
        ("referrer", "\"-\""),
        ("agent", "\"monitoring-client (v2.2)\""),
      ],
    ),
  ]
}
