set -u
echo PWD=$(pwd)
echo modv=$(grep -E "^version" moon.mod)
gh auth switch --user qqq66668 > /dev/null 2>&1 || true
echo ==gates==
moon fmt > /dev/null 2>&1; echo fmt=$?
moon check --deny-warn > /tmp/s1.log 2>&1; echo check=$?
moon test > /tmp/s2.log 2>&1; echo test_default=$?
moon test --target wasm-gc > /tmp/s3.log 2>&1; echo test_wasmgc=$?
moon test --target js > /tmp/s4.log 2>&1; echo test_js=$?
grep -F 'Total tests' /tmp/s2.log | head -1
for ex in nginx_to_json syslog_to_json record_pipeline; do moon run examples/$ex > /dev/null 2>&1; echo ex_$ex=$?; done
bash tools/check_no_pii.sh > /dev/null 2>&1; echo hygiene=$?
echo ==commit==
git add -A
git status --short | head -4
git commit -q -m "release: cut 0.1.6 with percent escape, CJK rule and a larger budget"; echo commit=$?
git log --oneline -1
echo commits=$(git rev-list --count HEAD)
echo ==push==
pushed=0
for i in 1 2 3; do if timeout 45 git push -u origin main > /tmp/s5.log 2>&1; then pushed=$i; echo push_ok=$i; break; fi; echo push_fail=$i; sleep 8; done
echo ==publish==
who=$(moon whoami 2>&1 | head -1)
echo whoami=$who
case "$who" in
  *qqq66668*)
    moon publish > /tmp/s6.log 2>&1; echo publish=$?
    tail -6 /tmp/s6.log
    moon update > /tmp/s7.log 2>&1; echo update=$?
    grep -o "version[^,]*[0-9.]*" /c/Users/1510/.moon/registry/index/user/qqq66668/groklite.index | tail -3
    ;;
  *) echo GATE=blocked ;;
esac
echo ==final==
echo head=$(git rev-parse --short HEAD)
echo commits=$(git rev-list --count HEAD)
echo dirty=$(git status --short | wc -l)
echo modv=$(grep -E "^version" moon.mod)