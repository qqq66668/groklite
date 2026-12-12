///|
fn real_java_samples() -> Array[RealSample] {
  let source = "https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/java_spec.rb"
  let frame = "  at %{NOTSPACE:class}.%{WORD:method}(%{NOTSPACE:file}:%{NUMBER:line})"
  let frame_no_line = "  at %{NOTSPACE:class}.%{WORD:method}(%{NOTSPACE:file})"
  let catalina = "%{NOTSPACE:date} %{NOTSPACE:time} %{WORD:level} [%{NOTSPACE:thread}] %{NOTSPACE:class}.%{WORD:method} %{GREEDYDATA:msg}"
  let tomcat6 = "%{MONTH:month} %{MONTHDAY:daynum}, %{YEAR:year} %{NOTSPACE:time} %{WORD:ampm} %{NOTSPACE:class} %{WORD:method}"
  [
    real_sample(
      "java-01",
      source,
      frame,
      "  at com.sample.stacktrace.StackTraceExample.aMethod(StackTraceExample.java:42)",
      [
        ("class", "com.sample.stacktrace.StackTraceExample"),
        ("method", "aMethod"),
        ("file", "StackTraceExample.java"),
        ("line", "42"),
      ],
    ),
    real_sample(
      "java-02",
      source,
      frame_no_line,
      "  at org.jruby.RubyMethod$INVOKER$i$call.call(RubyMethod$INVOKER$i$call.gen)",
      [
        ("class", "org.jruby.RubyMethod$INVOKER$i$call"),
        ("method", "call"),
        ("file", "RubyMethod$INVOKER$i$call.gen"),
      ],
    ),
    real_sample(
      "tomcat-01",
      source,
      catalina,
      "31-Jul-2020 16:40:38.505 INFO [localhost-startStop-1] org.apache.catalina.startup.HostConfig.deployDirectory Deployment of web application directory [/opt/temp/apache-tomcat-8.5.57/webapps/ROOT] has finished in [40] ms",
      [
        ("date", "31-Jul-2020"),
        ("time", "16:40:38.505"),
        ("level", "INFO"),
        ("thread", "localhost-startStop-1"),
        ("class", "org.apache.catalina.startup.HostConfig"),
        ("method", "deployDirectory"),
        (
          "msg", "Deployment of web application directory [/opt/temp/apache-tomcat-8.5.57/webapps/ROOT] has finished in [40] ms",
        ),
      ],
    ),
    real_sample(
      "tomcat-02",
      source,
      catalina,
      "30-Dec-2020 11:44:31.277 SEVERE [main] org.apache.catalina.util.LifecycleBase.handleSubClassException Failed to initialize component [Connector[HTTP/1.1-8080]]",
      [
        ("date", "30-Dec-2020"),
        ("time", "11:44:31.277"),
        ("level", "SEVERE"),
        ("thread", "main"),
        ("class", "org.apache.catalina.util.LifecycleBase"),
        ("method", "handleSubClassException"),
        ("msg", "Failed to initialize component [Connector[HTTP/1.1-8080]]"),
      ],
    ),
    real_sample(
      "tomcat-03",
      source,
      tomcat6,
      "Jul 30, 2020 3:00:21 PM org.apache.coyote.http11.Http11Protocol init",
      [
        ("month", "Jul"),
        ("daynum", "30"),
        ("year", "2020"),
        ("time", "3:00:21"),
        ("ampm", "PM"),
        ("class", "org.apache.coyote.http11.Http11Protocol"),
        ("method", "init"),
      ],
    ),
    real_sample(
      "java-03",
      source,
      frame,
      "  at java.lang.reflect.Method.invoke(Method.java:498)",
      [
        ("class", "java.lang.reflect.Method"),
        ("method", "invoke"),
        ("file", "Method.java"),
        ("line", "498"),
      ],
    ),
  ]
}

///|
fn real_httpd_error_samples() -> Array[RealSample] {
  let source = "https://github.com/logstash-plugins/logstash-patterns-core/blob/74a4098582d3331a2b9b18c04d2446f2c0efb648/spec/patterns/httpd_spec.rb"
  let without_tid = "[%{DAY:day} %{MONTH:month} %{MONTHDAY:daynum} %{TIME:time} %{YEAR:year}] [%{WORD:level}] [client %{IP:client}] %{GREEDYDATA:msg}"
  let notice = "[%{DAY:day} %{MONTH:month} %{MONTHDAY:daynum} %{TIME:time}.%{NUMBER:us} %{YEAR:year}] [%{NOTSPACE:module}:%{WORD:level}] [pid %{NUMBER:pid}] [client %{IP:client}:%{NUMBER:clientport}] %{GREEDYDATA:msg}"
  [
    real_sample(
      "httpd-error-02",
      source,
      without_tid,
      "[Mon Aug 31 16:27:04 2015] [error] [client 10.17.42.3] Premature end of script headers: example.com",
      [
        ("day", "Mon"),
        ("month", "Aug"),
        ("daynum", "31"),
        ("time", "16:27:04"),
        ("year", "2015"),
        ("level", "error"),
        ("client", "10.17.42.3"),
        ("msg", "Premature end of script headers: example.com"),
      ],
    ),
    real_sample(
      "httpd-error-04",
      source,
      notice,
      "[Thu Apr 27 10:39:46.719636 2017] [php7:notice] [pid 17] [client 10.255.0.3:49580] Test error log record",
      [
        ("day", "Thu"),
        ("month", "Apr"),
        ("daynum", "27"),
        ("time", "10:39:46"),
        ("us", "719636"),
        ("year", "2017"),
        ("module", "php7"),
        ("level", "notice"),
        ("pid", "17"),
        ("client", "10.255.0.3"),
        ("clientport", "49580"),
        ("msg", "Test error log record"),
      ],
    ),
  ]
}

///|
test "real samples: java and Tomcat" {
  let samples = real_java_samples()
  assert_eq(samples.length(), 6)
  for sample in samples {
    check_real_sample(sample)
  }
}

///|
test "real samples: httpd error log" {
  let samples = real_httpd_error_samples()
  assert_eq(samples.length(), 2)
  for sample in samples {
    check_real_sample(sample)
  }
}
