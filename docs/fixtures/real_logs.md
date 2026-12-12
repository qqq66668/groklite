# Real log samples used by the verifier

25 unique samples / 177 field assertions. Provenance is checked byte for byte
against the Apache-2.0 `logstash-patterns-core` specification at commit
`74a4098582d3331a2b9b18c04d2446f2c0efb648` by `tools/verify_samples_upstream.sh`,
which is a CI step. The executable copy and the per-field expected values live in
`src/real_samples_*_test.mbt` (the `moon test` gate) and
`tools/verify/real_samples_*.mbt` (per-sample detail). The assertion commands are:

```sh
moon test
moon run tools/verify -- real
bash tools/verify_samples_upstream.sh
```

The copy is not uniform, and the script reports which form each line takes:

- 22 lines appear verbatim in the pinned file (`PASS ... bytes=N`).
- `tomcat-01` is one runtime line assembled by the upstream spec from two
  adjacent Ruby string literals (`java_spec.rb` lines 106-107); the script joins
  adjacent literals and matches the result.
- `tomcat-03` is the first line of an upstream literal that spans two lines
  (`java_spec.rb` line 85, which continues after a `\n`); the script accepts it
  only as a prefix that ends exactly at that `\n` and prints
  `PASS ... prefix-of-multiline`.
- `java-03` is a declared copy difference, not a copy: upstream
  (`java_spec.rb` line 143) indents the frame with two TABs, this repository's
  built-in `SPACE` rule is `[ ]+`, so the sample uses two spaces. The script
  prints `DIFF java-03 ... tabs-vs-spaces` and counts it separately instead of
  reporting a pass. Changing the sample to TABs without widening `SPACE` would
  make the sample stop matching, which is why the difference is declared rather
  than silently fixed.

| id | source | license | line |
|---|---|---|---|
| `httpd-01` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/httpd_spec.rb | Apache-2.0 | `83.149.9.216 - - [24/Feb/2015:23:13:42 +0000] "GET /presentations/logstash-monitorama-2013/images/kibana-search.png HTTP/1.1" 200 203023 "http://semicomplete.com/presentations/logstash-monitorama-2013/" "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_9_1) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/32.0.1700.77 Safari/537.36"` |
| `httpd-03` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/httpd_spec.rb | Apache-2.0 | `83.149.9.216 - a.user [11/Jan/2020:23:05:27 +0100] "OPTIONS /remote.php/ HTTP/1.1" - 7908 "-" "monitoring-client (v2.2)"` |
| `java-01` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/java_spec.rb | Apache-2.0 | `  at com.sample.stacktrace.StackTraceExample.aMethod(StackTraceExample.java:42)` |
| `java-02` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/java_spec.rb | Apache-2.0 | `  at org.jruby.RubyMethod$INVOKER$i$call.call(RubyMethod$INVOKER$i$call.gen)` |
| `java-03` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/java_spec.rb | Apache-2.0 | `  at java.lang.reflect.Method.invoke(Method.java:498)` |
| `tomcat-01` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/java_spec.rb | Apache-2.0 | `31-Jul-2020 16:40:38.505 INFO [localhost-startStop-1] org.apache.catalina.startup.HostConfig.deployDirectory Deployment of web application directory [/opt/temp/apache-tomcat-8.5.57/webapps/ROOT] has finished in [40] ms` |
| `tomcat-02` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/java_spec.rb | Apache-2.0 | `30-Dec-2020 11:44:31.277 SEVERE [main] org.apache.catalina.util.LifecycleBase.handleSubClassException Failed to initialize component [Connector[HTTP/1.1-8080]]` |
| `tomcat-03` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/java_spec.rb | Apache-2.0 | `Jul 30, 2020 3:00:21 PM org.apache.coyote.http11.Http11Protocol init` |
| `httpd-error-02` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/httpd_spec.rb | Apache-2.0 | `[Mon Aug 31 16:27:04 2015] [error] [client 10.17.42.3] Premature end of script headers: example.com` |
| `httpd-error-04` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/httpd_spec.rb | Apache-2.0 | `[Thu Apr 27 10:39:46.719636 2017] [php7:notice] [pid 17] [client 10.255.0.3:49580] Test error log record` |
| `rfc5424-01` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `<174>1 2016-11-14T09:49:23+01:00 10.23.16.6 named 2255 - -  info: client 10.23.56.93#63295 (i1.tmg.com): query: i1.tmg.com IN A + (10.23.4.13)` |
| `rfc5424-02` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `<174>1 1995-04-12T23:20:50.52Z 2000:6a0:b:315:10:23:4:13 named 2255 - -  info: client 10.23.56.9#63295 (i1.tmg.com): query: i1.tmg.com IN A + (10.23.4.13)` |
| `rfc5424-03` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `<174>1 2016-12-31T23:59:60-04:00 resolver.se prg00000[1234] - -  info: client 10.23.53.22#63252: query: googlehosted.l.googleusercontent.com IN A + (10.23.16.6)` |
| `rfc5424-04` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `<174>1 2003-08-24T05:14:15+00:00 - - - - - IN=enx503f560021dc OUT= MAC=01:00:5e:00:00:01:88:f8:c7:8b:1a:b4:04:00 SRC=192.168.81.1 DST=224.0.0.1 LEN=32 TOS=0x00 PREC=0xC0 TTL=1 ID=0 PROTO=2` |
| `rfc5424-05` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `<34>1 2030-10-11T22:14:15.003Z the.borg.com su - m:WR-ID47 - BOM'su root' failed for borg on /dev/pts/7` |
| `rfc5424-06` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `<34>1 2012-12-19T01:45:54.001234Z rufus - - - [meta sequenceId=10] BOMStack unit 3 Power supply 2 is down` |
| `rfc5424-07` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `<34>1 2003-08-24T05:14:15.123-07:00 the.borg.com su - ID47 - BOM'su root' failed for borg on /dev/pts/7` |
| `syslog-01` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `May 11 15:17:02 meow.soy.se CRON[10973]: pam_unix(cron:session): session opened for user root by (uid=0)` |
| `syslog-02` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `Mar 16 00:01:25 evita postfix/smtpd[1713]: connect from camomile.cloud9.net[168.100.1.3]` |
| `syslog-03` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `May 11 15:40:51 meow.soy.se ansible-<stdin>: Invoked with filter=* fact_path=/etc/ansible/facts.d` |
| `syslog-04` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `May 11 10:40:48 scrooge disk-health-nurse[26783]: [ID 702911 user.error] m:SY-mon-full-500 c:H : partition health measures for /var did not suffice - still using 96% of partition space` |
| `syslog-05` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `Jan 11 22:33:44 su: 'su root' failed for luser on /dev/pts/8` |
| `syslog-06` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `Jul 14 13:36:03 precision pkexec: pam_unix(polkit-1:session): session opened for user root by (uid=1001)` |
| `syslog-07` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `Jul 14 12:17:01.234 precision.computer CRON[869567]: pam_unix(cron:session): session closed for user root` |
| `syslog-08` | https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/syslog_spec.rb | Apache-2.0 | `Jul 17 12:17:01 precision CRON[869568]: (root) CMD (   cd / && run-parts --report /etc/cron.hourly)` |

## What the test asserts

For every row the verifier compiles the pattern, runs `match_line`, checks the
exact number of fields, and compares every `name=value` pair to the expected
pair in the MoonBit table. It does not assert merely that a match happened or
that the result is non-empty.
