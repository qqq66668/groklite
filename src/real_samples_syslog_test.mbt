///|
fn real_syslog_samples() -> Array[RealSample] {
  let source = "https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb"
  let with_pid = "%{SYSLOGTIMESTAMP:ts} %{HOST:host} %{NOTSPACE:prog}[%{NUMBER:pid}]: %{GREEDYDATA:msg}"
  let with_pid_fraction = "%{SYSLOGTIMESTAMP:ts}.%{NUMBER:ms} %{HOST:host} %{NOTSPACE:prog}[%{NUMBER:pid}]: %{GREEDYDATA:msg}"
  let without_pid = "%{SYSLOGTIMESTAMP:ts} %{HOST:host} %{NOTSPACE:prog}: %{GREEDYDATA:msg}"
  let without_host = "%{SYSLOGTIMESTAMP:ts} %{NOTSPACE:prog}: %{GREEDYDATA:msg}"
  [
    real_sample(
      "syslog-01",
      source,
      with_pid,
      "May 11 15:17:02 meow.soy.se CRON[10973]: pam_unix(cron:session): session opened for user root by (uid=0)",
      [
        ("ts", "May 11 15:17:02"),
        ("host", "meow.soy.se"),
        ("prog", "CRON"),
        ("pid", "10973"),
        (
          "msg", "pam_unix(cron:session): session opened for user root by (uid=0)",
        ),
      ],
    ),
    real_sample(
      "syslog-02",
      source,
      with_pid,
      "Mar 16 00:01:25 evita postfix/smtpd[1713]: connect from camomile.cloud9.net[168.100.1.3]",
      [
        ("ts", "Mar 16 00:01:25"),
        ("host", "evita"),
        ("prog", "postfix/smtpd"),
        ("pid", "1713"),
        ("msg", "connect from camomile.cloud9.net[168.100.1.3]"),
      ],
    ),
    real_sample(
      "syslog-03",
      source,
      without_pid,
      "May 11 15:40:51 meow.soy.se ansible-<stdin>: Invoked with filter=* fact_path=/etc/ansible/facts.d",
      [
        ("ts", "May 11 15:40:51"),
        ("host", "meow.soy.se"),
        ("prog", "ansible-<stdin>"),
        ("msg", "Invoked with filter=* fact_path=/etc/ansible/facts.d"),
      ],
    ),
    real_sample(
      "syslog-04",
      source,
      with_pid,
      "May 11 10:40:48 scrooge disk-health-nurse[26783]: [ID 702911 user.error] m:SY-mon-full-500 c:H : partition health measures for /var did not suffice - still using 96% of partition space",
      [
        ("ts", "May 11 10:40:48"),
        ("host", "scrooge"),
        ("prog", "disk-health-nurse"),
        ("pid", "26783"),
        (
          "msg", "[ID 702911 user.error] m:SY-mon-full-500 c:H : partition health measures for /var did not suffice - still using 96% of partition space",
        ),
      ],
    ),
    real_sample(
      "syslog-05",
      source,
      without_host,
      "Jan 11 22:33:44 su: 'su root' failed for luser on /dev/pts/8",
      [
        ("ts", "Jan 11 22:33:44"),
        ("prog", "su"),
        ("msg", "'su root' failed for luser on /dev/pts/8"),
      ],
    ),
    real_sample(
      "syslog-06",
      source,
      without_pid,
      "Jul 14 13:36:03 precision pkexec: pam_unix(polkit-1:session): session opened for user root by (uid=1001)",
      [
        ("ts", "Jul 14 13:36:03"),
        ("host", "precision"),
        ("prog", "pkexec"),
        (
          "msg", "pam_unix(polkit-1:session): session opened for user root by (uid=1001)",
        ),
      ],
    ),
    real_sample(
      "syslog-07",
      source,
      with_pid_fraction,
      "Jul 14 12:17:01.234 precision.computer CRON[869567]: pam_unix(cron:session): session closed for user root",
      [
        ("ts", "Jul 14 12:17:01"),
        ("ms", "234"),
        ("host", "precision.computer"),
        ("prog", "CRON"),
        ("pid", "869567"),
        ("msg", "pam_unix(cron:session): session closed for user root"),
      ],
    ),
    real_sample(
      "syslog-08",
      source,
      with_pid,
      "Jul 17 12:17:01 precision CRON[869568]: (root) CMD (   cd / && run-parts --report /etc/cron.hourly)",
      [
        ("ts", "Jul 17 12:17:01"),
        ("host", "precision"),
        ("prog", "CRON"),
        ("pid", "869568"),
        ("msg", "(root) CMD (   cd / && run-parts --report /etc/cron.hourly)"),
      ],
    ),
  ]
}

///|
test "real samples: RFC 3164 syslog" {
  let samples = real_syslog_samples()
  assert_eq(samples.length(), 8)
  for sample in samples {
    check_real_sample(sample)
  }
}
