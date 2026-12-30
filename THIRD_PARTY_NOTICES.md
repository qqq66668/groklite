# Third-party notices

## logstash-patterns-core

- Upstream project: logstash-patterns-core
- Repository: https://github.com/logstash-plugins/logstash-patterns-core
- License: Apache-2.0 (upstream `LICENSE`)
- Pinned reference: commit `3b0ea51b93371b52cddfad4884ff2b2b4fec5378`, file `patterns/legacy/grok-patterns` (70 rule definitions in 95 lines, of which 25 are comment or blank)
- Recompute: `curl -sL https://raw.githubusercontent.com/logstash-plugins/logstash-patterns-core/3b0ea51b93371b52cddfad4884ff2b2b4fec5378/patterns/legacy/grok-patterns -o grok-patterns` then `wc -l grok-patterns` (95), `grep -cE '^[A-Z][A-Z0-9_]+ ' grok-patterns` (70), and `grep -cE '^[[:space:]]*(#|$)' grok-patterns` (25).
- Upstream NOTICE: the repository root contains `NOTICE.TXT` (149 bytes). Its text is:

  ```text
  Elasticsearch
  Copyright 2012-2015 Elasticsearch

  This product includes software developed by The Apache Software
  Foundation (http://www.apache.org/).
  ```

- Usage: this repository reuses rule **names** as a vocabulary reference. It does not copy upstream code, rule bodies, tests or documentation. All 45 built-in rule bodies are written in this repository in the grammar documented in `docs/limits.md`; every definition is in `src/registry/builtin.mbt`.
- Real-log samples: 25 unique samples (25 sample-level checks / 177 field assertions) in `docs/fixtures/real_logs.md` are copied from the upstream specification files (`spec/patterns/httpd_spec.rb`, `syslog_spec.rb`, `java_spec.rb`) at pinned commit `74a4098582d3331a2b9b18c04d2446f2c0efb648`, under Apache-2.0. They are evidence inputs for `src/real_samples_*_test.mbt` and `tools/verify`, not copied implementation.

### Required attribution, four fields

The contest rules ask for four fields per referenced project. They are:

| Field | Value |
|---|---|
| Name | logstash-patterns-core |
| Link | https://github.com/logstash-plugins/logstash-patterns-core |
| Licence | Apache-2.0 (upstream `LICENSE`) |
| Reference scope | Rule **names** (41 of 45 exist upstream; no body, test or document copied) and **sample log lines** (25 samples, 177 field assertions, copied verbatim from `spec/patterns/*_spec.rb` as test input) |

No rule body, no engine code, no test file and no documentation text is copied from
upstream. The two items above are the whole of the reference: a vocabulary of rule
names, and sample data used as test input. The Apache-2.0 obligations that apply are
therefore attribution plus retention of the upstream `NOTICE.TXT`, both discharged in
this file; there is no derived source file to relicense.

The table below is the name-by-name check against the pinned file. `yes` means the upstream file defines a rule with the same name; it does not mean the body is the same. `no` means the name has no upstream counterpart. Of the 45 built-in names, 41 exist upstream and 4 do not.

| Built-in rule | Same name upstream? | Upstream line |
|---|---:|---:|
| `WORD` | yes | 13 |
| `NOTSPACE` | yes | 14 |
| `NUMBER` | yes | 7 |
| `INT` | yes | 5 |
| `SPACE` | yes | 15 |
| `STATUS` | no | - |
| `USER` | yes | 2 |
| `HOST` | no | - |
| `IP` | yes | 30 |
| `IPORHOST` | yes | 32 |
| `MONTH` | yes | 51 |
| `MONTHDAY` | yes | 54 |
| `TIME` | yes | 65 |
| `SYSLOGTIMESTAMP` | yes | 81 |
| `PROG` | yes | 82 |
| `SYSLOGPROG` | yes | 83 |
| `SYSLOGBASE` | yes | 92 |
| `DATA` | yes | 16 |
| `GREEDYDATA` | yes | 17 |
| `QS` | yes | 89 |
| `QUOTEDSTRING` | yes | 18 |
| `POSINT` | yes | 11 |
| `BASE10NUM` | yes | 6 |
| `FLOAT` | no | - |
| `BASE16NUM` | yes | 8 |
| `IPV4` | yes | 29 |
| `IPV6` | yes | 28 |
| `HOSTNAME` | yes | 31 |
| `HOSTPORT` | yes | 33 |
| `URIPATH` | yes | 44 |
| `TIMESTAMP_ISO8601` | yes | 71 |
| `YEAR` | yes | 60 |
| `DAY` | yes | 57 |
| `MONTHNUM` | yes | 52 |
| `HTTPDATE` | yes | 86 |
| `LOGLEVEL` | yes | 95 |
| `UUID` | yes | 19 |
| `MAC` | yes | 24 |
| `EMAILADDRESS` | yes | 4 |
| `TZ` | yes | 74 |
| `SYSLOGHOST` | yes | 84 |
| `CJK` | no | - |
| `NONNEGINT` | yes | 12 |
| `UNIXPATH` | yes | 37 |
| `URIPARAM` | yes | 46 |

Bodies differ on names that exist in both files, which shows they are independent definitions rather than translations: upstream `NUMBER` expands to `BASE10NUM` and accepts decimals, while this repository uses `[0-9]+`; upstream `SPACE` is `\s*`, while this repository uses `" +"`; upstream `DATA` is `.*?`, while this repository uses `.*`; upstream `MAC` is an alternation of three vendor formats, while this repository uses one `[:-]`-separated form. The three names added in 0.2.16 are written here too: `NONNEGINT` is `[0-9]+` (upstream wraps it in `\b` boundaries), and `UNIXPATH` / `URIPARAM` use explicit bracket classes instead of upstream's POSIX class and escaped-literal forms.

## pygrok (differential reference only)

- Upstream project: [pygrok](https://github.com/garyelephant/pygrok), pinned version `1.0.0` (`requirements-differential.txt` pins `pygrok==1.0.0`).
- License: MIT (per the PyPI 1.0.0 metadata).
- Scope: pygrok is used only as the Python-side reference implementation for the 20-case offline differential check during the test period (`tools/differential.py`, `docs/fixtures/differential_cases.tsv`). It is not a runtime dependency of this library; the shipped module has no Python code path.
- No pygrok code, rule body or test was copied into this repository. The case table repeats its own rule bodies from `src/registry/builtin.mbt`, so the two engines compare the same definitions rather than pygrok's own patterns.
