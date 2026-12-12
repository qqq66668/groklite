///|
/// RFC 5424 lines copied from the Apache-2.0 logstash-patterns-core syslog
/// specification.
fn rfc5424_samples() -> Array[Sample] {
  let source = "https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb"
  let simple = "<%{NUMBER:pri}>%{NUMBER:ver} %{NOTSPACE:ts} %{NOTSPACE:host} %{NOTSPACE:app} %{NOTSPACE:proc} %{NOTSPACE:msgid} %{NOTSPACE:sd}%{SPACE}%{GREEDYDATA:msg}"
  let no_proc = "<%{NUMBER:pri}>%{NUMBER:ver} %{NOTSPACE:ts} %{NOTSPACE:host} %{NOTSPACE:app} %{NOTSPACE:msgid} %{NOTSPACE:sd}%{SPACE}%{GREEDYDATA:msg}"
  let structured = "<%{NUMBER:pri}>%{NUMBER:ver} %{NOTSPACE:ts} %{NOTSPACE:host} %{NOTSPACE:app} %{NOTSPACE:proc} %{NOTSPACE:msgid} [%{WORD:sdname} %{WORD:sdkey}=%{NUMBER:sdval}] %{GREEDYDATA:msg}"
  let simple_no_sd = "<%{NUMBER:pri}>%{NUMBER:ver} %{NOTSPACE:ts} %{NOTSPACE:host} %{NOTSPACE:app} %{NOTSPACE:proc} %{NOTSPACE:msgid} %{GREEDYDATA:msg}"
  [
    sample(
      "rfc5424-01",
      source,
      simple,
      "<174>1 2016-11-14T09:49:23+01:00 10.23.16.6 named 2255 - -  info: client 10.23.56.93#63295 (i1.tmg.com): query: i1.tmg.com IN A + (10.23.4.13)",
      [
        ("pri", "174"),
        ("ver", "1"),
        ("ts", "2016-11-14T09:49:23+01:00"),
        ("host", "10.23.16.6"),
        ("app", "named"),
        ("proc", "2255"),
        ("msgid", "-"),
        ("sd", "-"),
        (
          "msg", "info: client 10.23.56.93#63295 (i1.tmg.com): query: i1.tmg.com IN A + (10.23.4.13)",
        ),
      ],
    ),
    sample(
      "rfc5424-02",
      source,
      simple,
      "<174>1 1995-04-12T23:20:50.52Z 2000:6a0:b:315:10:23:4:13 named 2255 - -  info: client 10.23.56.9#63295 (i1.tmg.com): query: i1.tmg.com IN A + (10.23.4.13)",
      [
        ("pri", "174"),
        ("ver", "1"),
        ("ts", "1995-04-12T23:20:50.52Z"),
        ("host", "2000:6a0:b:315:10:23:4:13"),
        ("app", "named"),
        ("proc", "2255"),
        ("msgid", "-"),
        ("sd", "-"),
        (
          "msg", "info: client 10.23.56.9#63295 (i1.tmg.com): query: i1.tmg.com IN A + (10.23.4.13)",
        ),
      ],
    ),
    sample(
      "rfc5424-03",
      source,
      no_proc,
      "<174>1 2016-12-31T23:59:60-04:00 resolver.se prg00000[1234] - -  info: client 10.23.53.22#63252: query: googlehosted.l.googleusercontent.com IN A + (10.23.16.6)",
      [
        ("pri", "174"),
        ("ver", "1"),
        ("ts", "2016-12-31T23:59:60-04:00"),
        ("host", "resolver.se"),
        ("app", "prg00000[1234]"),
        ("msgid", "-"),
        ("sd", "-"),
        (
          "msg", "info: client 10.23.53.22#63252: query: googlehosted.l.googleusercontent.com IN A + (10.23.16.6)",
        ),
      ],
    ),
    sample(
      "rfc5424-04",
      source,
      simple,
      "<174>1 2003-08-24T05:14:15+00:00 - - - - - IN=enx503f560021dc OUT= MAC=01:00:5e:00:00:01:88:f8:c7:8b:1a:b4:04:00 SRC=192.168.81.1 DST=224.0.0.1 LEN=32 TOS=0x00 PREC=0xC0 TTL=1 ID=0 PROTO=2",
      [
        ("pri", "174"),
        ("ver", "1"),
        ("ts", "2003-08-24T05:14:15+00:00"),
        ("host", "-"),
        ("app", "-"),
        ("proc", "-"),
        ("msgid", "-"),
        ("sd", "-"),
        (
          "msg", "IN=enx503f560021dc OUT= MAC=01:00:5e:00:00:01:88:f8:c7:8b:1a:b4:04:00 SRC=192.168.81.1 DST=224.0.0.1 LEN=32 TOS=0x00 PREC=0xC0 TTL=1 ID=0 PROTO=2",
        ),
      ],
    ),
    sample(
      "rfc5424-05",
      source,
      simple,
      "<34>1 2030-10-11T22:14:15.003Z the.borg.com su - m:WR-ID47 - BOM'su root' failed for borg on /dev/pts/7",
      [
        ("pri", "34"),
        ("ver", "1"),
        ("ts", "2030-10-11T22:14:15.003Z"),
        ("host", "the.borg.com"),
        ("app", "su"),
        ("proc", "-"),
        ("msgid", "m:WR-ID47"),
        ("sd", "-"),
        ("msg", "BOM'su root' failed for borg on /dev/pts/7"),
      ],
    ),
    sample(
      "rfc5424-06",
      source,
      structured,
      "<34>1 2012-12-19T01:45:54.001234Z rufus - - - [meta sequenceId=10] BOMStack unit 3 Power supply 2 is down",
      [
        ("pri", "34"),
        ("ver", "1"),
        ("ts", "2012-12-19T01:45:54.001234Z"),
        ("host", "rufus"),
        ("app", "-"),
        ("proc", "-"),
        ("msgid", "-"),
        ("sdname", "meta"),
        ("sdkey", "sequenceId"),
        ("sdval", "10"),
        ("msg", "BOMStack unit 3 Power supply 2 is down"),
      ],
    ),
    sample(
      "rfc5424-07",
      source,
      simple_no_sd,
      "<34>1 2012-12-19T01:45:54.001234+11:30 rufus - - - [exampleSDID@32473 iut=\"3\" eventSource=\"Application\" eventID=\"1011\"][examplePriority@32473 class=\"high\"] [down]",
      [
        ("pri", "34"),
        ("ver", "1"),
        ("ts", "2012-12-19T01:45:54.001234+11:30"),
        ("host", "rufus"),
        ("app", "-"),
        ("proc", "-"),
        ("msgid", "-"),
        (
          "msg", "[exampleSDID@32473 iut=\"3\" eventSource=\"Application\" eventID=\"1011\"][examplePriority@32473 class=\"high\"] [down]",
        ),
      ],
    ),
  ]
}
