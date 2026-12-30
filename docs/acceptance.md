# groklite 验收证据链

本文件是验收现场的唯一索引：申报书 §5 的每个功能点，都能在这里找到**源码位置**、一条**可复现命令**和该命令的**实际输出**。本文件不修改申报书；申报书只作为承诺清单引用。

> 版本对应：申报时版本 0.2.0；当前版本 0.2.17。0.2.0 之后按语义化版本继续发布，**均无 API 变更**（0.2.16 新增三条内置规则名，0.2.17 只补测试覆盖与文档，公开函数签名不变），实际能力是申报承诺的超集；逐版增量见 §0 的表。当前版本的 sha 不写死在这里：它以 annotated tag `v0.2.17` 为准（`git rev-parse v0.2.17^{}`），因为写死在包内的 HEAD 会随下一次提交过期。
>
> - 0.2.1 示例与文档改进；0.2.2 修正「发布产物与 main 不同源」；0.2.3 补干净副本回退与 `tools/verify_clean.sh`。
> - 0.2.4 修正 `docs/limits.md` 中「反向区间与空字符类在编译期被拒绝」的错误承诺、补齐 `moon.mod` 末尾换行、修正 `THIRD_PARTY_NOTICES.md` 的上游 NOTICE 事实、对齐版本与数量。
> - 0.2.5 并入 0.2.4 之后的五个纯证据提交，新增 25 个真实样本与 20 例差分门禁，补 Python 依赖锁定与赛期来源。
> - 0.2.6 差分脚本改为默认只读，补 0.2.5 的干净环境记录与身份绑定证据。
> - 0.2.7 提交表脚本改为默认只读，CI 增加「脚本默认不写盘」一步。
> - 0.2.8 补 4 条行尾归一化逐字段用例、真实样本上游逐字核验脚本、差分期望值独立性说明，身份证据分两档标注。
> - 0.2.9 把验收期补的文档与工具改动落库（六条边界回链、`docs/demo.md`、第三方四要素表、`tools/verify_all.sh` 与规则计数）。
> - 0.2.10 记录 0.2.9 的 CI 运行与发布状态；0.2.11 对齐示例版本号与 CI 证据标题，并把提交表重生成到发布提交；0.2.12 修正 0.2.11 的 `moon.mod` 版本行未入提交的问题，使 tag、`HEAD` 与发布包重新指向同一棵树；0.2.13 把 0.2.12 之后落地的示例（`Caused by:` 续行 + JSON 输出）、重录 demo 与文档随版本发布，库 API 与测试未变；0.2.14 修正 0.2.13 包内验收文档仍把 0.2.12 写成最新发布的过期描述，并同步版本引用，库 API 与测试未变；0.2.15 把 CI 证据改为按发布 tag 锚定（不再写「最新 run / 最新 HEAD」这类每次提交都会过期的措辞），补记 0.2.13、0.2.14 两段可在 GitHub API 上复核的运行事实，并用 `moonc v1.0.0-rc3+59b6157b9` 重跑本机验证，库 API 与测试未变。
> - 0.2.16 恢复代码增量：在 `src/registry/builtin.mbt` 新增 `NONNEGINT`、`UNIXPATH`、`URIPARAM` 三条上游同名规则（42 → 45），在 `src/corpus_test.mbt` 为每条补样本行与两个字段表用例（178 → 180），同步三个断言规则数的单元测试；同一提交内把 README 的规则表与证据叙述压进本文件 §8 / §9 并给 README 加首屏速览。版本号随该 `feat:` 提交进入 git，避免 0.2.9 / 0.2.11 的 manifest 缺陷重演；`v0.2.16` 的 CI run 为 success（§0、`docs/ci-evidence.md`）。
> - 0.2.17 修正 0.2.16 的 README 代码围栏：0.2.16 的首屏摘录漏了闭合标记，导致该文件从第 23 行起所有围栏错位、后半段渲染成代码；同一提交把 `src/corpus_test.mbt` 的样本表从 27 条补到覆盖全部 45 条规则，并加「表长 == registry 规则数」断言（测试数仍 180、规则数仍 45）。版本号随提交进入 git。

- 验收对象：https://github.com/qqq66668/groklite
- 证据生成日期：2026-12-17
- 代码提交：提交表基线为当前 tag `v0.2.17` → `58073af`（113 条提交，`git rev-list --count v0.2.17` = 113，表见 `docs/commits-by-period.md`，113 行，由 `python tools/commits_by_period.py` 生成）；基线之后的提交不计入该表。发布版本以 annotated tag 为准：其发布提交用 `git rev-parse v0.2.17^{}` 解析（包内不写死，避免下一次提交让它过期）；`v0.2.16` 指向 `70f7a67`，`v0.2.15` 指向 `6990f3a`，`v0.2.14` 指向 `be3a00e`，`v0.2.13` 指向 `0ef9418`，`v0.2.12` 指向 `79fa6f7`。0.2.11 对应 `cbb471a`，0.2.10 对应 `13e1920`，0.2.9 对应 `70ea4af`，0.2.8 对应 `0cdae4c`。
- 发布版本：mooncakes.io `qqq66668/groklite@0.2.17`（当前 `latest_version`，`build_status = success`；0.2.17 已发布并与 tag 树逐文件同源，`checksum = 4e1dd8dd14a7a0d40eab51dbc20ad100d70f219bf54616dceefa489646ad0218`，发布时刻 `2026-12-30T13:41:15+00:00`；其余版本的 `checksum` 与 `created_at` 以 registry API 实时返回为准，避免在包内自引用校验和导致漂移。上一版 0.2.16 的发布记录：`latest_version = 0.2.16`、`checksum = 385e2fb9a2dd609af0ad17cdab217cc036d9b69baeec66af99fea78713c8972e`，发布时刻 `2026-12-30T13:34:12+00:00`；再上一版 0.2.15 为 `checksum = 34e8ccff9bb2cc8b6ce3b7bc0c25d131287cea91df3a0953b957e5e68c6cbcf5`、`2026-12-29T13:43:00+00:00`）
- **已知缺陷（如实记录）**：0.2.9 与 0.2.11 发布时，`moon.mod` 的版本号改动没有进入提交，因此这两个版本的**已发布包与 tag 树在 `moon.mod` 一行上不一致**。逐版本对照与复现命令见 §7；本文档不把它写成「同源已核完」。

## 0. 申报书承诺与当前实际

下表说明栏统一采用同一口径：实际版本为申报版本的向前兼容增量，能力是申报承诺的超集；commit 数与测试数只增不减，无空提交、无拆分凑数。各行差异只在具体数字与载体。

| 申报书原文（申报时） | 当前实际 | 说明 |
|---|---|---|
| 「已发布 mooncakes.io qqq66668/groklite@0.2.0」 | 当前 0.2.17 | 0.2.0 至 0.2.17 共 17 次向前兼容发布，公开函数签名均未变；0.2.16 新增三条内置规则名（`NONNEGINT`、`UNIXPATH`、`URIPARAM`），0.2.17 不加规则、只补样本覆盖并修正 README 围栏。逐版做了什么见本文件顶部与 §0.2。 |
| 「55 条有效 commit」 | 55 条基线，当前 tag `v0.2.17` → `58073af` 上 113 条 | 每条对应代码、证据或发布状态的实际变化，没有空提交，也没有为凑数拆分；逐条见 `docs/commits-by-period.md`（113 行，至基线 `58073af`，由 `python tools/commits_by_period.py` 生成）。基线之后的提交不计入该表，也不再单独制造纯文档提交。 |
| 「`moon add` 后核对版本 0.2.0」 | `moon add` 会固定当前最新 0.2.17 | 0.2.0 仍在 registry 的版本列表中且未被撤回；核对到 0.2.17 属于预期，不是缺口。 |
| 「159 个测试」 | 180 个测试 | 159 → 168（0.2.4），168 → 178（0.2.5 的 25 个真实样本与 20 例差分，0.2.8 的 4 条行尾归一化逐字段用例），178 → 180（0.2.16 为三条新规则各补样本行，并加两个字段表用例）。原有测试未删，三条断言规则数的单元测试同步改为 45。0.2.17 不增测试数，只把 `src/corpus_test.mbt` 的样本表补到覆盖全部 45 条规则，并要求表长等于 registry 规则数。 |
| 「三目标（wasm/wasm-gc/js）CI 全绿」 | `v0.2.17`、`v0.2.16` 的 CI 运行三目标各 180/180（success）；`v0.2.14`、`v0.2.13`、`v0.2.15` 各 178/178；本机四目标 180/180 | 按发布 tag 锚定：`v0.2.14`（`be3a00e`）的 run https://github.com/qqq66668/groklite/actions/runs/52324560780 与 `v0.2.13`（`0ef9418`）的 run https://github.com/qqq66668/groklite/actions/runs/51785512368 均为 `success`、25 步 0 skipped，default / `wasm-gc` / `js` 各 178/178；`v0.2.15`（`6990f3a`）的 run https://github.com/qqq66668/groklite/actions/runs/52532091255 同为 `success`、25 步全 success、178/178。0.2.16 改了代码与测试（180 个），其 run https://github.com/qqq66668/groklite/actions/runs/52759886040（`v0.2.16` → `70f7a67`）为 `success`、25 步全 success、default / `wasm-gc` / `js` 各 180/180。0.2.17 只改测试与文档（测试数仍 180），其 run https://github.com/qqq66668/groklite/actions/runs/52761764458（`v0.2.17` → `58073af`）为 `success`、25 步全 success、0 skipped，default / `wasm-gc` / `js` 各 180/180，工具链 `moon 0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9`；本机 `moonc v1.0.0-rc3+59b6157b9` 上四目标 180/180 的实跑见 §5。 |
| 「42 条内置规则」 | 45 条 | 0.2.16 新增 `NONNEGINT`（`[0-9]+`）、`UNIXPATH`（绝对路径）、`URIPARAM`（`?` 起的查询串），三条在 pinned 上游文件里同名存在；可执行计数 `moon run tools/verify -- rules` 末行 `builtin_rules=45`，全表见 §8。0.2.17 未改规则数。 |
| （申报书未列 GitHub 账号，署名为黄惠欣） | GitHub 账号 qqq66668 即本申报书申请人黄惠欣 | 仓库 owner、提交作者与 mooncakes 发布账号均为 `qqq66668`；提交邮箱 `300481600+qqq66668@users.noreply.github.com` 是该账号的 GitHub noreply 地址。这是**声明**，平台侧核验见 `docs/provenance.md` 的两档标注。 |
| （申报书未列 AI 使用） | 已声明 AI 辅助工具与范围 | 工具为豆包（Doubao）；范围是本轮验证脚本、测试数据整理、文档初稿与校对；所有 AI 辅助改动经申请人审查并在本地门禁与 CI 中验证后提交。详见 `docs/provenance.md`。 |
| （申报书 §6 只写「未复制代码或规则体」） | 另含**测试样例文本**逐字复制 | `docs/fixtures/real_logs.md` 的 25 条样本 / 177 条字段断言逐字取自 logstash-patterns-core（Apache-2.0）的 `spec/patterns/{httpd,syslog,java}_spec.rb`（pinned commit `74a4098`），只作测试输入，不含实现；四要素与义务见 `THIRD_PARTY_NOTICES.md`，README 的 Provenance 段同述。 |

### 0.1 申报后增量对照（0.2.0 → 0.2.17）

| 维度 | 申报时（0.2.0） | 当前（0.2.17） | 增量与依据 |
|---|---|---|---|
| 版本 | 0.2.0 | 0.2.17 | 17 次向前兼容发布，公开函数签名未变；0.2.16 新增三条内置规则名，0.2.17 只补测试与文档；逐版见顶部清单与 §0.2 |
| 提交 | 55 | 113 | +58；在基线 `58073af`（`v0.2.17`）上 `git rev-list --count v0.2.17` = 113，`docs/commits-by-period.md` 113 行（脚本生成）。基线之后的提交不计入；0.2.16、0.2.17 的文档改动都随代码或测试提交，没有单独的纯文档提交 |
| 测试 | 159 | 180 | +21；0.2.16 与 0.2.17 本机默认 / `wasm` / `wasm-gc` / `js` 四目标各 180/180（§5.1） |
| 内置规则 | 42 | 45 | +3：`NONNEGINT`、`UNIXPATH`、`URIPARAM`；`moon run tools/verify -- rules` 末行 `builtin_rules=45`，逐条样本见 §8 |
| 示例 | 3 | 3 | 未变；CI 逐步实跑并与 README 逐字比对 |
| 能力 | 四层 + 42 规则 + 3 示例 + 七阶段基准 | 四层 + 45 规则 + 3 示例 + 七阶段基准，另加行尾归一化逐字段用例、上游样例逐字核验、差分门禁 | 超集：只增未删，公开签名未变 |

### 0.2 逐版要点

0.2.1 示例与文档；0.2.2 修正发布产物不同源；0.2.3 补 `verify_clean.sh`；0.2.4 修正 `docs/limits.md` 错误承诺与 `moon.mod` 换行、改正第三方声明；0.2.5 并入证据提交并新增样本与差分门禁；0.2.6 差分脚本只读、补干净环境与身份两档标注；0.2.7 提交表脚本只读并在 CI 守住；0.2.8 行尾归一化用例与上游逐字核验；0.2.9 文档与工具落库；0.2.10 记录 0.2.9 的 CI 与发布状态；0.2.11 对齐示例版本号与 CI 证据标题；0.2.12–0.2.14 把示例、demo 与版本引用逐次随包发布；0.2.15 把 CI 证据按发布 tag 锚定并补记 0.2.13、0.2.14 的运行事实；0.2.16 首次恢复代码增量：新增 `NONNEGINT`、`UNIXPATH`、`URIPARAM` 三条规则与对应样本测试（42 → 45 规则、178 → 180 测试），并把 README 的规则表与证据叙述移入本文件 §8 / §9、给 README 加首屏速览；0.2.17 修掉 0.2.16 首屏摘录漏掉的那条代码围栏（否则该文件后续围栏全部错位），并把样本表补到覆盖全部 45 条规则、加上「表长 == registry 规则数」的断言，测试数与规则数都不变。**0.2.9 与 0.2.11 的 manifest 提交缺陷见 §7。**

结论：申报时版本是 0.2.0，当前版本是 0.2.17；0.2.0 之后按语义化版本继续发布了 0.2.1 至 0.2.17，公开函数签名均未变；commit 数 55 → 113、测试数 159 → 180、规则数 42 → 45 都只增不减。**实际版本为申报版本的向前兼容增量，能力覆盖申报承诺。**

联系方式一致性：申报书所留联系人是黄惠欣；仓库 owner、提交作者和 mooncakes 发布账号均为 `qqq66668`，提交使用该账号的 GitHub noreply 地址，mooncakes 账号由同一人持有。仓库不公开私人电话或邮箱，验收方可按申报书联系方式直接向申请人核验。

## 1. 验收环境与获取方式

### 1.1 环境要求

| 项目 | 要求 | 说明 |
|---|---|---|
| 工具链 | `moon` + `moonc` | 无第三方库依赖；`moon.mod` 没有 `deps` 段 |
| 网络 | 仅首次下载工具链与 tarball 需要 | 之后 `check`/`test`/示例/基准均不访问网络 |
| 操作系统 | Windows / macOS / Linux | CI 在 ubuntu-latest 上运行；本地在 Windows 上运行 |
| 实测工具链 | CI：`moon 0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9`，取自 0.2.13、0.2.14 两个发布 tag 的运行日志（见 `docs/ci-evidence.md` 的运行表和这两节）；本机：同一版本 `moonc v1.0.0-rc3+59b6157b9`（0.2.15 发布树上的实跑，见同文件「Local rerun on the 0.2.15 release tree」）；历史：`moonc v0.10.20+65efd5b93`（0.2.5 空 HOME 与 0.2.12 早期本机记录，低于 `1.0.0-rc3`，不作 CI 等价） | 0.2.13、0.2.14 的 178/178 在 CI 与本机同一工具链上都成立；0.2.5 的 174/174 只在 `v0.10.20` 的空 HOME 上记录；0.2.4 的 168/168 是历史记录。CI 的 `moon version --all` 是 workflow 第 4 步，同时写进该 run 的 job summary，可从 run 页面复核。 |

安装方式（与 CI 一致，脚本不带版本参数，因此总是装 latest）：

```bash
# Linux / macOS
curl -fsSL https://cli.moonbitlang.com/install/unix.sh | bash

# Windows PowerShell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
irm https://cli.moonbitlang.com/install/powershell.ps1 | iex
```

Windows 脚本若在 `Bundling core` 步骤失败，可直接用官方归档完成同一步（本次空环境实跑即走此路径）：下载 `binaries/latest/moonbit-windows-x86_64.zip` 与 `cores/core-latest.zip`，把前者解到 `MOON_HOME`、后者解到 `MOON_HOME/lib`，再执行

```bash
cd "$MOON_HOME/lib/core"
moon bundle --warn-list -a --all
moon bundle --warn-list -a --target wasm-gc --quiet
```

这段只影响工具链自举，不改变项目依赖：项目本身没有 `deps`。

### 1.2 获取代码（受限网络下的推荐路径）

`moon add` 会先刷新 registry 索引，在受限网络下可能长时间阻塞。验收现场请优先使用 tarball：

```bash
curl -L -o groklite.tar.gz \
  https://codeload.github.com/qqq66668/groklite/tar.gz/refs/heads/main
tar -xzf groklite.tar.gz
cd groklite-main
```

tarball 不含 `.git`，因此 `tools/check_no_pii.sh` 会明确输出 `hygiene: skipped (no git metadata; ...)`；要跑真正的卫生扫描，请用 `git clone`。

### 1.3 启动命令与期望输出

在仓库根目录执行。下表是当前版本（0.2.17）的期望输出；§2 是 0.2.5 的空 HOME 记录，§2.1 是 0.2.4 的历史对照，§2.2 是 0.2.12 的干净导出记录（不是空 HOME），0.2.15 在 `moonc v1.0.0-rc3+59b6157b9` 上的同一组命令见 `docs/ci-evidence.md`，0.2.16 与 0.2.17 的本机实跑见 §5.1。

```bash
moon check --deny-warn
moon test
moon run examples/nginx_to_json
moon run examples/syslog_to_json
moon run examples/record_pipeline
bash tools/check_example_output.sh
bash tools/check_no_pii.sh
```

| 命令 | 期望输出（关键行） |
|---|---|
| `moon check --deny-warn` | 无 warning/error，最后一行 `Finished. moon: ...`，退出码 0 |
| `moon test` | `Total tests: 180, passed: 180, failed: 0.` |
| `moon run examples/nginx_to_json` | 见 §3.8，10 行，最后一行 `violation=field status is out of range 100..599: 999` |
| `moon run examples/syslog_to_json` | 见 §3.8，5 行，首行 `pattern=0` |
| `moon run examples/record_pipeline` | 见 README「Run the examples」与 docs/demo.md，3 行 JSON 对象，首行 `{"bounds":...}` |
| `bash tools/check_example_output.sh` | `example output: README matches all three examples` |
| `bash tools/check_no_pii.sh` | 有 `.git` 时为 `hygiene: clean`；tarball 上为 `hygiene: skipped (no git metadata; ...)` |

## 2. 0.2.5 的空 HOME、无 registry 缓存实跑记录

这是对「能否在其他环境完整运行」的直接回答。

**环境构造**

- HOME 与 USERPROFILE 指向一个**新建的空目录**。
- `MOON_HOME` 指向另一个**新建目录**，只从官方安装目录复制 `bin/lib/include/share`；`registry` 目录不存在。
- 代码来源：`git archive v0.2.5` 导出的无 `.git`、无 `_build` 副本；对应 annotated tag `v0.2.5`、commit `d6823f1`。
- 工具链：`moon 0.1.20261104 (940aa18)`、`moonc v0.10.20+65efd5b93`、`moonrun 0.1.20261104`。

**实跑结果（原始输出）**

```text
$ moon version --all
moon 0.1.20261104 (940aa18 2026-11-04)
moonc v0.10.20+65efd5b93 (2026-11-05)
moonrun 0.1.20261104 (940aa18 2026-11-04)

$ moon check --deny-warn
Finished. moon: ran 40 tasks, now up to date

$ moon test
Total tests: 174, passed: 174, failed: 0.

$ moon run tools/verify -- limits
PASS limits pattern=[[z-a]] line=[z] compile=ok match=refused
PASS limits pattern=[[]] line=[] compile=ok match=refused
PASS limits pattern=[[^]] line=[x] compile=ok match=refused
PASS limits pattern=[(?=x)] line=[x] compile=ok match=refused
PASS limits pattern=[a*?] line=[aaa] compile=ok match=refused
PASS limits 5/5
```

### 2.1 0.2.4 的历史记录（对照，不作为当前证据）

以下 168/168 是 0.2.4 的空 HOME 历史记录；0.2.5 的 174/174 见上一节。保留它只为对照，不再作为当前版本的干净环境证据。

一次未复现的编译器内部错误的完整记录（包括未保留的原始 stdout 说明与三目标各 3 次稳定性结果）见 `docs/compiler-crash.md`。

这是对「能否在其他环境完整运行」的直接回答。

**环境构造**

- HOME 与 USERPROFILE 指向一个**新建的空目录**。
- `MOON_HOME` 指向另一个**新建目录**，只从官方 zip 解出 `bin/lib/include/share`；`registry` 目录不存在（构造时 `Test-Path <MOON_HOME>/registry` 返回 `False`）。
- 代码来源：`https://codeload.github.com/qqq66668/groklite/tar.gz/refs/heads/main` 解包，对应 0.2.4 发布提交 `06472cc`（不含 `.git` 与 `_build`）；库 API/行为与 0.2.5 相同，0.2.5 新增的是测试、证据文件与独立验证程序。
- 工具链：`moonc v1.0.0-rc2+ca74ebe6d`（`moon 0.1.20261207`）。

**实跑结果（原始输出）**

```text
$ moon version --all
moon 0.1.20261207 (454d7df 2026-12-07)
moonc v1.0.0-rc2+ca74ebe6d (2026-12-04)
moonrun 0.1.20261207 (454d7df 2026-12-07)

$ moon check --deny-warn
Finished. moon: ran 37 tasks, now up to date

$ moon test
Total tests: 168, passed: 168, failed: 0.

$ moon test --target wasm
Total tests: 168, passed: 168, failed: 0.

$ moon test --target wasm-gc
Total tests: 168, passed: 168, failed: 0.

$ moon test --target js
Total tests: 168, passed: 168, failed: 0.

$ moon run examples/nginx_to_json
client=10.0.0.7
method=GET
status=404
bytes=1234
violations=0
client=10.0.0.7
method=GET
status=999
bytes=1234
violation=field status is out of range 100..599: 999

$ moon run examples/syslog_to_json
pattern=0
ts=Jan  5 14:22:01
host=web-01
prog=sshd
msg=panic

$ moon run examples/record_pipeline
records=2
record 1 lines=2 first=1
record 2 lines=1 first=4
bounds min=5 max=unbounded issues=0
record 1 match=failed
record 2 fields level=WARN event=slow_query ms=1500
record 2 violation field ms is out of range 0..1000: 1500

$ bash tools/check_example_output.sh
example output: README matches all three examples

$ bash tools/check_no_pii.sh
hygiene: skipped (no git metadata; run from a clone to scan tracked files)

$ moon run benchmarks -- <stage>       # 七个 stage 逐个执行
stage noop ops=0
stage parse ops=20000 iterations=20000
stage compile ops=5000 iterations=5000
stage match ops=50000 iterations=50000
stage analysis ops=0 iterations=20000
stage validate ops=0 iterations=20000
stage assemble ops=500000 iterations=500

$ moon run benchmarks -- not_a_stage
unknown benchmark stage: not_a_stage
（退出码 1，未知阶段被拒绝）
```

0.2.4 的同一套命令曾在 `moonc v0.10.20` 上得到 `168/168`；0.2.5 的空 HOME 记录也在 `moonc v0.10.20` 上得到 `174/174`。0.2.6 与 0.2.7 只改工具与文档，未改变测试结果。

### 2.2 0.2.12 的干净导出实跑（不是空 HOME）

本节只回答"干净树能否构建并测试通过"，不冒充空 HOME 记录。

```text
$ git archive HEAD | tar -x -C <新临时目录>     # 无 .git、无 _build
$ bash tools/verify_clean.sh .
Finished. moon: ran 40 tasks, now up to date
Total tests: 178, passed: 178, failed: 0.
exit=0
```

- 被测提交：0.2.12 发布提交 `79fa6f7`（导出后目录内无 `.git`，故不写死短 sha，避免本条改动本身让它过期）。
- 工具链：本机 `moon 0.1.20261104` / `moonc v0.10.20+65efd5b93`，不是 CI 的
  `0.1.20261207` / `v1.0.0-rc2`。
- `HOME` 沿用本机，registry 缓存存在。0.2.12 的空 HOME、无缓存复测见 §2.3。
- 脚本退出码取 `moon check` 与 `moon test` 的结果；Windows 上删除临时目录报
  `Device or resource busy` 只会打印，不会把绿跑改成红（见 `CHANGELOG` 0.2.12）。

### 2.3 0.2.12 的空 HOME、无 registry 缓存复测

在当前文档 HEAD（代码基线 `b5da44f`，`moon.mod` 0.2.12）上，用全新
`MOON_HOME`（仅拷贝 `bin`/`lib`/`include`/`share`，无 `registry`、无
`cache`）、全新空 `HOME` 与 `git archive HEAD` 导出树重跑：`moon check
--deny-warn`、`moon test` 与三个示例全部 `EXIT=0`，测试 `178/178`。被测提交
的具体 sha 记录在本地证据目录 `30_clean_home_0.2.12.txt`；仓库受控摘录见
`docs/ci-evidence.md` 的空 HOME 段。

## 3. 申报书 §5 功能点逐条证据

命令都在仓库根目录执行；`-f` 后的名字是 `moon test` 输出里能直接看到的测试名。

### 3.1 记录装配（缩进续行 + 前缀状态机，批量与流式同源）

| 功能点 | 源码位置 | 可复现命令 | 实际输出 |
|---|---|---|---|
| 缩进续行 | `src/record/record.mbt:141`（`is_indented`）、`:192`（`feed`） | `moon test -f "an indented stack frame joins the header"` | `Total tests: 1, passed: 1, failed: 0.` |
| 前缀状态机 | `src/record/record.mbt:45`（`continue_on`）、`:150`（`is_continuation`） | `moon test -f "a configured prefix joins the record without indentation"` | `Total tests: 1, passed: 1, failed: 0.` |
| 批量与流式同源 | `src/record/record.mbt:233`（`assemble` 直接建立在 `stream` 上） | `moon test -f "streaming and batch produce the same records"` | `Total tests: 1, passed: 1, failed: 0.` |

### 3.2 整行匹配、前缀匹配、命名捕获

| 功能点 | 源码位置 | 可复现命令 | 实际输出 |
|---|---|---|---|
| `match_line` 默认整行锚定 | `src/engine/engine.mbt:793`（入口）、`:710`（只接受 `stop == len`） | `moon test -f "whole-line matching is the default and prefix matching is opt-in"` | `Total tests: 1, passed: 1, failed: 0.` |
| `match_prefix` 前缀匹配 | `src/engine/engine.mbt:842`、`:803`（带步数上限） | `moon test -f "whole-line matching is the default and prefix matching is opt-in"` | `Total tests: 1, passed: 1, failed: 0.` |
| 命名捕获 | `src/compile/program.mbt:118`（`place_capture`）、`:372`（`field_names`） | `moon test -f "a named reference becomes a numbered capture"` | `Total tests: 1, passed: 1, failed: 0.` |

### 3.3 步数与分支双上限、截断可区分可重试

| 功能点 | 源码位置 | 可复现命令 | 实际输出 |
|---|---|---|---|
| 步数上限 | `src/engine/engine.mbt:344`（`spend`）、`:420`（超限即停） | `moon test -f "a tiny step budget is reported rather than ignored"` | `Total tests: 1, passed: 1, failed: 0.` |
| 分支上限精确计算 | `src/engine/engine.mbt:355`（`branch_capacity`）、`:372`（`cap_branches`） | `moon test -f "a nested alternation keeps the branch that matches"` | `Total tests: 1, passed: 1, failed: 0.` |
| 截断与不匹配分离 | `src/engine/engine.mbt:173`（`MatchError`）、`:192`（`is_incomplete`） | `moon test -f "a truncated search is incomplete and retryable"` | `Total tests: 1, passed: 1, failed: 0.` |
| 截断可提高上限重试 | `src/engine/engine.mbt:751`（`match_line_with_limits`） | `moon test -f "a truncated search is incomplete and retryable"` | `Total tests: 1, passed: 1, failed: 0.` |

判定逻辑：步数耗尽返回 `StepBudget`，分支截断返回 `BranchOverflow(keep, drop, failure)`，只有真正的无匹配才是 `NoMatch`。`branch_counts()` 给出保留/丢弃计数。

### 3.4 静态分析（共享语义、长度上下界、树规模、字段上界、五类缺陷）

| 功能点 | 源码位置 | 可复现命令 | 实际输出 |
|---|---|---|---|
| 长度上下界 | `src/compile/analysis.mbt:415`（`analyze`）、`:32`/`:38` | `moon test -f "a literal pattern is bounded on both sides"` | `Total tests: 1, passed: 1, failed: 0.` |
| 输入感知的最大宽度 | `src/compile/analysis.mbt:429`（`analyze_for`） | `moon test -f "the analysis shares the engine's width and step semantics"` | `Total tests: 1, passed: 1, failed: 0.` |
| 树规模与实际步数同源 | `src/compile/analysis.mbt:49`、`src/compile/semantics.mbt:159` | `moon test -f "the analysis shares the engine's width and step semantics"` | `Total tests: 1, passed: 1, failed: 0.` |
| 字段上界 | `src/compile/analysis.mbt:65`（`field_bound`）、`:326`（扣减前后文最小消费） | `moon test -f "a realistic access-log pattern reports per-field bounds"` | `Total tests: 1, passed: 1, failed: 0.` |
| 五类缺陷 | `src/compile/analysis.mbt:3`（`Issue`）、`:208`（`collect_issues`） | `moon test -f "each analysis finding can be triggered"` | `Total tests: 1, passed: 1, failed: 0.` |
| 分析与引擎共用语义 | `src/compile/semantics.mbt:80/159/205/217`；引擎在 `engine.mbt:345` 调用 | `moon test -f "the engine and the analysis call one shared semantic implementation"` | `Total tests: 1, passed: 1, failed: 0.` |
| 共享语义的单一定义（结构断言） | `src/compile/semantics.mbt:80`（`instr_width`）、`:159`（`instr_steps`）、`:205`（`instr_step_cost`）、`:217`（`instr_stop_bound`）；`src/compile/analysis.mbt:393`、`:399` 直接调用 `instr_width`/`instr_steps`，`:222/:232/:303/:339/:353/:359/:418/:433` 调用 `instr_width`；`src/engine/engine.mbt:345` 调用 `@compile.instr_step_cost`，`:469/:498/:556` 调用 `@compile.instr_stop_bound` | `grep -R -n -e 'fn instr_width' -e 'fn instr_steps' -e 'fn instr_stop_bound' -e 'fn instr_step_cost' src --include='*.mbt'` | 四个函数只在 `src/compile/semantics.mbt` 各定义一次；`analysis.mbt` 与 `engine.mbt` 都调用这份实现，没有第二份定义。 |
| 差分性质（随机 pattern/输入） | `src/regression_test.mbt:676` | `moon test -f "analysis bounds contain real matches on generated input"` | `Total tests: 1, passed: 1, failed: 0.` |

`semantics.mbt` 是 `instr_width`、`instr_steps`、`instr_step_cost`、`instr_stop_bound` 的唯一实现；分析器和引擎都调用它，不再各自维护一套宽度/步数公式。

### 3.5 语义契约（必填/整数/区间/枚举/长度/跨字段、八类违规、越 32 位不回绕）

| 功能点 | 源码位置 | 可复现命令 | 实际输出 |
|---|---|---|---|
| 必填/整数/区间/枚举/长度/跨字段 | `src/contract/contract.mbt:103/152/158/169/179/189/210` | `moon test -f "the contract reports every violation kind"` | `Total tests: 1, passed: 1, failed: 0.` |
| 八类违规 | `src/contract/contract.mbt:41`（`Violation` 的 8 个变体） | `moon test -f "the contract reports every violation kind"` | `Total tests: 1, passed: 1, failed: 0.` |
| 越 32 位不回绕 | `src/contract/contract.mbt:223`（`parse_integer` 用 Int64 累计再判界） | `moon test -f "a contract rejects a value beyond 32 bits instead of wrapping"` | `Total tests: 1, passed: 1, failed: 0.` |
| 可选字段 `%{NAME:field?}` 缺失 | `src/syntax/parse.mbt:112`、`src/syntax/ast.mbt:18`、`src/compile/program.mbt:118` | `moon test -f "an optional field may be absent and is reported as absent"` | `Total tests: 1, passed: 1, failed: 0.` |

八类违规的实测一次全部出现：`UnknownField`、`NotAnInteger`、`OutOfInt32`、`OutOfRange`、`NotOneOf`、`TooShort`、`TooLong`、`CrossFails`。`4294967306`（2^32+10）被判为 `OutOfInt32`，不会回绕成 10 而通过 `0..100`。

### 3.6 内置规则、失败诊断

| 功能点 | 源码位置 | 可复现命令 | 实际输出 |
|---|---|---|---|
| 45 条内置规则 | `src/registry/builtin.mbt:8`（每条 `registry.add` 从第 10 行起；0.2.16 新增的三条在文件末尾） | `moon run tools/verify -- rules`；单元侧 `moon test -f "the builtin registry ships 45 rules"` | `builtin_rules=45`（前 45 行为规则名）；`Total tests: 1, passed: 1, failed: 0.` |
| 失败诊断（抵达位置与当时指令） | `src/engine/engine.mbt:147`（`MatchFailure`）、`:851`（`describe_match_error`） | `moon test -f "a failure reports the position it reached and the instruction it was trying"` | `Total tests: 1, passed: 1, failed: 0.` |

### 3.7 行尾归一化（BOM 与尾随 CR）

| 功能点 | 源码位置 | 可复现命令 | 实际输出 |
|---|---|---|---|
| 开头 BOM 与一个尾随 CR | `src/engine/engine.mbt:603`（`normalize_text`） | `moon test -f "a leading BOM and a trailing CR are normalised away"` | `Total tests: 1, passed: 1, failed: 0.` |

同一条测试还断言：第二个 CR 与行内 BOM 仍是内容，不会被静默吞掉。

### 3.8 示例、七阶段基准、五篇 ADR、测试与三目标

| 功能点 | 源码位置 | 可复现命令 | 实际输出 |
|---|---|---|---|
| 3 个可运行示例 | `examples/nginx_to_json/main.mbt`、`examples/syslog_to_json/main.mbt`、`examples/record_pipeline/main.mbt` | `moon run examples/nginx_to_json` 等三条（当前输出见 README 与 docs/demo.md） | 与 README 三块输出逐字一致；`tools/check_example_output.sh` 断言三者逐字相等；§2 为 0.2.5 历史记录 |
| 七阶段基准 | `benchmarks/main.mbt:144`（`main`）+ 六个 `bench_*` 函数 | `moon run benchmarks -- <stage>`，stage 取 `noop/parse/compile/match/analysis/validate/assemble` | 见 §2；未知 stage 退出码 1 |
| 五篇 ADR | `docs/decisions/0001..0005` | `ls docs/decisions` | `0001-in-repository-matcher.md` 到 `0005-streaming-assembly.md` 共 5 个 |
| 180 个测试 | `src/*_test.mbt`、`src/*/*_test.mbt`、`src/*/*_wbtest.mbt` | `moon test` | `Total tests: 180, passed: 180, failed: 0.` |
| 三目标 | 同上 | `moon test --target wasm`、`--target wasm-gc`、`--target js` | 每个目标 `180/180` |

### 3.9 真实日志样本与参考实现差分

`moon test` 的用例数从 168 增至 178：25 个真实样本与 20 个差分 case 已进入 `moon test`（`src/real_samples_*_test.mbt`、`src/differential_fixture_test.mbt`）；0.2.8 又加了 4 条行尾归一化用例（`src/line_ending_test.mbt`，BOM、CRLF、单独 CR、BOM+CRLF，每条都逐字段比较 `field_value` 与 `field_total`）；`tools/verify` 仍保留为逐样本明细输出，不再是唯一门禁。

**上游逐字核验**。`tools/verify_samples_upstream.sh` 从 pinned commit 的三个规格文件取回原文并逐条比对：22 条整行逐字命中，`tomcat-01` 由两段相邻字面量拼接命中，`tomcat-03` 是多行字面量的首行（截断点紧跟 `\n`），`java-03` 是**已声明的副本差异**（上游两个 TAB、本仓库 `SPACE` 规则为 `[ ]+`，故用两个空格），脚本把它打印为 `DIFF` 并单独计数，不冒充 PASS。该脚本是 CI 的一步。

**真实日志样本（25 个唯一样本 / 177 条字段断言）**。25 个样本取自 Apache-2.0 的 `logstash-patterns-core` 规格文件，pinned commit `74a4098582d3331a2b9b18c04d2446f2c0efb648`；逐条来源 URL 与许可证见 `docs/fixtures/real_logs.md`。逐字核验结果按上面那段的四种形态分布，其中 22 条是整行逐字命中，`tomcat-01` 是上游规格用两个相邻 Ruby 字符串字面量拼接出的同一行（`java_spec.rb` 106-107 行）。

```sh
moon test
moon run tools/verify -- real
bash tools/verify_samples_upstream.sh
```

`moon test` 已包含 `src/real_samples_*_test.mbt` 的 5 个分组测试；独立验证器的末行是：

```text
PASS samples=25 field_assertions=177
```

每个样本都执行 `compile_builtin` + `match_line`，先断言字段数，再逐字段断言 `name=value` 与期望值完全相等；不是“不 panic”或“返回非空”。期望值在 `src/real_samples_*_test.mbt` 与 `tools/verify/real_samples_*.mbt` 中逐条硬编码。

**参考实现差分（20 个 case）**。同一批输入、同一套规则体，MoonBit 侧 `moon run tools/verify -- differential`，参考侧 `pygrok 1.0.0`（MIT）的 `regex_obj.fullmatch`；两侧都要求整行匹配，比较字段名字典与值字典完全相等。静态 fixture 已进入 `moon test`（`src/differential_fixture_test.mbt`），机器输出落在 `docs/differential.md`：

```text
cases=20 equal=20 unequal=0
```

差分用例表是 `docs/fixtures/differential_cases.tsv`，包含 16 个 match 与 4 个 no-match；两侧共用 `WORD/NOTSPACE/NUMBER/INT/STATUS/HOST/IP/MONTH/MONTHDAY/TIME/SYSLOGTIMESTAMP/HTTPDATE/TZ/QS/GREEDYDATA/POSINT` 的同一份规则体。静态 fixture 测试进入 CI 的 `moon test`；Python 复算只用于重新生成报告，不进入 CI。

## 4. 分析结果的边界（必要不充分）

`docs/limits.md` 已写明：**“Analysis is a necessary but not a sufficient condition.”**

- `analyze` / `analyze_for` 给的是可能性边界：长度、步数、字段宽度。
- 边界满足不代表这一行一定匹配；真正的判定只有 `match_line`。
- `compile_strict` 是可选严格模式：把五类 `Issue` 变成 `StaticIssues` 编译错误；默认 `compile` 仍宽松，保持兼容。
- 差分性质测试只覆盖 120 组确定性生成的 pattern/输入，是抽样验证，不是穷举证明。

## 5. CI 证据

CI 证据按发布 tag 锚定，不按「最新 HEAD / 最新 run」写：后者每推一次就过期，需要再补一次纯证据提交，反而使发布包与 HEAD 脱钩（0.2.2 修过一次）。每个版本的发布提交用 `git rev-parse v0.2.X^{}` 解析，其运行在 `https://github.com/qqq66668/groklite/commit/<该 sha>/checks` 与 `gh run list --json headSha,url,conclusion` 上都可查。已记录的 tag → 发布提交：`v0.2.14` → `be3a00e`、`v0.2.13` → `0ef9418`、`v0.2.12` → `79fa6f7`、`v0.2.11` → `cbb471a`、`v0.2.10` → `13e1920`、`v0.2.9` → `70ea4af`、`v0.2.8` → `0cdae4c`、`v0.2.4` → `06472cc`；每个版本对应的 run 链接在 `docs/ci-evidence.md` 的「Runs by release tag」表里，逐行可点开。

- 结论要求：`status=completed, conclusion=success`，且下列步骤全部为 `success`，不允许 `skipped`。
- 已按 tag 复核的两个运行：0.2.14（`be3a00e`）https://github.com/qqq66668/groklite/actions/runs/52324560780 与 0.2.13（`0ef9418`）https://github.com/qqq66668/groklite/actions/runs/51785512368，均为 `success`、25 步 0 `skipped`；创建/完成时刻与逐条日志见 `docs/ci-evidence.md`。
- 0.2.15 只改版本号与文档，代码与测试未变；0.2.16 改回代码（新增三条规则与两个字段表用例，180 个测试）；0.2.17 只改测试覆盖与文档。三次运行都在各自 tag 指向的提交上产生：`v0.2.15` → `6990f3a` 的 run https://github.com/qqq66668/groklite/actions/runs/52532091255（`success`、25 步全 success、178/178），`v0.2.16` → `70f7a67` 的 run https://github.com/qqq66668/groklite/actions/runs/52759886040（`success`、25 步全 success、180/180），`v0.2.17` → `58073af` 的 run https://github.com/qqq66668/groklite/actions/runs/52761764458（`success`、25 步全 success、0 skipped、180/180，工具链 `moon 0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9`）。
- 步骤顺序（以 0.2.14 为准，第 21 步 `sample provenance` 实测为 `success`）：`Set up job` → `checkout` → `install the latest MoonBit toolchain` → `moon version --all` → `repository hygiene` → `format` → `check` → `build` → `test` → `example access log` → `example syslog` → `example record pipeline` → `example output matches the README` → `benchmark harness` → `benchmark rejects an unknown stage` → `install Node for the js target` → `test on wasm-gc` → `test on js` → `tests do not modify tracked files` → `scripts default to read-only` → `sample provenance` → `publish verification evidence` → `Post install Node for the js target` → `Post checkout` → `Complete job`。
- 测试数：0.2.14 与 0.2.13 的默认目标、`wasm-gc`、`js` 各 178/178；每条 `Total tests` 前一行就是产生它的命令，目标归属不靠顺序推断。日志时间戳见 `docs/ci-evidence.md` 对应两节。
- 构建阶段任务数（0.2.14 与 0.2.13 相同）：`moon fmt` 64 tasks、`moon check --deny-warn` 40 tasks、`moon build` 29 tasks（`Finished. moon: ran N tasks`）。
- 留存：`publish verification evidence` 把工具链、三目标测试汇总、三个示例输出、七阶段基准写进该运行的 job summary；`moon version --all` 本身是 workflow 第 4 步，同时进 summary，`sample provenance` 的结论同样进 summary。
- 一键复核：`bash tools/verify_all.sh`（装了 `just` 时等价 `just verify`）一次输出 `moon.mod` 版本、默认/`wasm-gc`/`js` 三个测试总数、`builtin_rules=45`、三个示例真实输出，以及 HEAD 对应的 CI run URL；不写盘。
- 工具链：安装步骤不带版本参数，每次取 latest；失败过的 `f653ad9` 运行在 format 步骤失败、后续步骤全 `skipped`，不能作为绿证据；0.2.4 之后各发布提交延续同一套检查。
- 本地：本机已升级到 CI 同版工具链 `moon 0.1.20261218` / `moonc v1.0.0-rc3+59b6157b9`（此前本机 `v0.10.20` 低于 `1.0.0-rc3`）。0.2.15 发布树上默认、`wasm`、`wasm-gc`、`js` 四目标均为 178/178；0.2.16 树（新增三条规则后）同样四目标 180/180，`moon check --deny-warn`、`moon build`、三个示例与 `bash tools/verify_all.sh` 均退出码 0。0.2.15 的原始输出见 `docs/ci-evidence.md` 的「Local rerun on the 0.2.15 release tree」，0.2.16 与 0.2.17 的实测记录见本文件 §5.1。

本地的同命令快照见 `docs/ci-evidence.md`。

### 5.1 0.2.16 与 0.2.17 本机实跑（`moonc v1.0.0-rc3+59b6157b9`，Windows）

2026-12-30 在 0.2.16 工作树上逐条执行，原始输出摘要如下（未执行项不写）；0.2.17 工作树上的结果见本节末尾。

| 命令 | 结果 |
|---|---|
| `moon check --deny-warn` | `Finished. moon: ran 2 tasks, now up to date`，退出码 0 |
| `moon build` | 退出码 0，产物含三个示例与 `tools/verify` 的 wasm 构建 |
| `moon test` | `Total tests: 180, passed: 180, failed: 0.` |
| `moon test --target wasm` | `Total tests: 180, passed: 180, failed: 0.` |
| `moon test --target wasm-gc` | `Total tests: 180, passed: 180, failed: 0.` |
| `moon test --target js` | `Total tests: 180, passed: 180, failed: 0.` |
| `moon run tools/verify -- real` | `PASS samples=25 field_assertions=177` |
| `moon run tools/verify -- rules` | 末行 `builtin_rules=45`（前 45 行为规则名） |
| `moon run tools/verify -- limits` | `PASS limits 5/5` |
| `bash tools/check_example_output.sh` | `example output: README matches all three examples` |
| `bash tools/check_no_pii.sh` | `hygiene: clean` |
| 三个 `moon run examples/...` | 输出与 README 三块逐行一致（`check_example_output.sh` 已比对） |

`bash tools/verify_all.sh` 在同一棵树上的输出：`Total tests: 180, passed: 180, failed: 0.`、`builtin_rules=45`、三个示例真实输出，以及「same source: tag, HEAD」一段。打 tag 之前那一段会以 `v0.2.16^{}` 解析失败退出非 0 —— 这是预期，tag 推送后必须重跑并留证；本文件不预写 tag 后的结论。

0.2.17 工作树（2026-12-30，同一工具链）把上面整组命令再跑一遍，结果相同：`moon check --deny-warn` 与 `moon build` 退出码 0；默认、`wasm`、`wasm-gc`、`js` 各 `Total tests: 180, passed: 180, failed: 0.`；`PASS samples=25 field_assertions=177`、`builtin_rules=45`、`PASS limits 5/5`；`example output: README matches all three examples`、`hygiene: clean`。`bash tools/verify_all.sh` 在打 `v0.2.17` 之前同样在 tag 同源段以解析失败退出非 0，tag 推送后重跑一次才作为通过证据。

## 6. 一句话总结

申报书承诺的每个功能点都有源码、命令和实际输出三列可查；0.2.16 与 0.2.17 在本机（`moonc v1.0.0-rc3+59b6157b9`）的默认、`wasm`、`wasm-gc`、`js` 上均为 180/180，0.2.15、0.2.14 与 0.2.13 的 CI 运行在同一工具链上分别是 178/178（见 §5）；三个示例、七阶段基准与该运行的步骤级结论见 §5。版本 0.2.17 不低于申报的 0.2.0，commit 数 113 不低于申报的 55，测试数 180 不低于申报的 159，规则数 45 不低于申报的 42，且四者都只增不减。

## 7. 已发布包与 tag 的逐版本同源核对（含已知缺陷）

核对命令（对每个版本各跑一次，`<commit>` 是该版本的发布提交）：

```sh
git worktree add --detach /tmp/wt-<version> <commit>
curl -sL -o /tmp/<version>.zip https://download.mooncakes.io/user/qqq66668/groklite/<version>.zip
bash tools/check_package_same_source.sh /tmp/<version>.zip /tmp/wt-<version>   # 无输出 = 逐文件一致
```

| 版本 | 发布提交 | 发布时刻（UTC） | 包 checksum（前 12 位） | 包里 `moon.mod` | 提交里 `moon.mod` | 比对结果 |
|---|---|---|---|---|---|---|
| 0.2.0 | `f14fd2b` | 2026-12-07T04:36:26 | `a069b953a1f6` | 0.2.0 | 0.2.0 | 一致 |
| 0.2.1 | `bb67a7c` | 2026-12-07T10:36:24 | `849b843064db` | 0.2.1 | 0.2.1 | 一致 |
| 0.2.2 | `fad9beb` | 2026-12-08T15:12:12 | `1c469e26837f` | 0.2.2 | 0.2.2 | 一致（0.2.2 包对应 `fad9beb`「align 0.2.2 package with main」，不是版本号提交 `9a17de7`） |
| 0.2.3 | `8b54e06` | 2026-12-09T14:31:47 | `2474059452a2` | 0.2.3 | 0.2.3 | 一致 |
| 0.2.4 | `06472cc` | 2026-12-12T10:55:33 | `75ece0e8663b` | 0.2.4 | 0.2.4 | 一致 |
| 0.2.5 | `d6823f1` | 2026-12-12T12:59:59 | `0e38facf7096` | 0.2.5 | 0.2.5 | 一致 |
| 0.2.6 | `a5cec22` | 2026-12-12T13:43:44 | `cd8f08be08d0` | 0.2.6 | 0.2.6 | 一致 |
| 0.2.7 | `7cd9e90` | 2026-12-12T14:04:45 | `76e9f0076d96` | 0.2.7 | 0.2.7 | 一致 |
| 0.2.8 | `0cdae4c` | 2026-12-12T14:59:04 | `048cdc1e984f` | 0.2.8 | 0.2.8 | 一致 |
| **0.2.9** | `70ea4af` | 2026-12-13T06:29:21 | `003108a9716f` | **0.2.9** | **0.2.8** | **`differs: moon.mod`** |
| 0.2.10 | `13e1920` | 2026-12-14T15:02:45 | `d8bf679a9ac3` | 0.2.10 | 0.2.10 | 一致 |
| **0.2.11** | `cbb471a` | 2026-12-14T15:17:40 | `c4951197d303` | **0.2.11** | **0.2.10** | **`differs: moon.mod`** |
| 0.2.12 | `79fa6f7` | 2026-12-15T11:56:42 | `ba74b152470d` | 0.2.12 | 0.2.12 | 一致 |
| 0.2.13 | `0ef9418` | 2026-12-28T15:13:04 | `ccb4de63ac66` | 0.2.13 | 0.2.13 | 一致 |
| 0.2.14 | `be3a00e` | 2026-12-28T15:19:28 | `7f74e07d7913` | 0.2.14 | 0.2.14 | 一致 |
| 0.2.15 | `6990f3a` | 2026-12-29T13:43:00 | `34e8ccff9bb2` | 0.2.15 | 0.2.15 | 一致（本机 publish 后下载比对，2026-12-29 实跑） |
| 0.2.16 | `v0.2.16^{}` 解析 → `70f7a67` | 2026-12-30T13:34:12 | `385e2fb9a2dd` | 0.2.16 | 0.2.16 | 一致（本机 publish 后下载比对，2026-12-30 实跑，退出码 0、无输出） |
| 0.2.17 | `v0.2.17^{}` 解析 → `58073af` | 2026-12-30T13:41:15 | `4e1dd8dd14a7` | 0.2.17 | 0.2.17 | 一致（本机 publish 后下载比对，2026-12-30 实跑，退出码 0、无输出；下载包 sha256 与 registry 返回的 checksum 相同） |

0.2.12、0.2.13、0.2.14 三行是本次在 Windows 上重跑的结果：`git worktree add --detach` 到各自发布提交，下载 `https://download.mooncakes.io/user/qqq66668/groklite/<version>.zip`，`bash tools/check_package_same_source.sh` 退出码均为 0、无输出。

0.2.15 一行是 2026-12-29 发布后在本机实跑的：`git worktree add --detach` 到 `6990f3a`，下载 `https://download.mooncakes.io/user/qqq66668/groklite/0.2.15.zip`，`bash tools/check_package_same_source.sh` 退出码 0、无输出；下载包与 `_build/publish` 产出的 zip 的 sha256 同为 `34e8ccff…`，与 registry 返回的 checksum 相同。

0.2.17 的包在 tag 推送之后才存在，其 checksum 不可能在打 tag 的提交里写死（那正是让「发布包 ≠ HEAD」的旧缺陷，0.2.2 修过一次）；因此该行在 `moon publish` 之后按上面的命令现跑补录：下载包与 `v0.2.17` → `58073af` 的 tag 树逐文件一致，退出码 0、无输出，下载包 sha256 同为 `4e1dd8dd…`，与 registry 返回的 checksum 相同。0.2.16 那一行也是在 0.2.17 这次提交里补上的实测结果——更早的发布，写进来不会再影响 0.2.17 自己的包。

**缺陷说明**：0.2.9 与 0.2.11 发布时，版本号只在工作区改过、没有进入提交。GitHub 上 `v0.2.11` 指向的 `cbb471a` 里 `moon.mod` 写的是 `0.2.10`（`gh api repos/qqq66668/groklite/contents/moon.mod?ref=v0.2.11` 可复现），而 mooncakes 上 0.2.11 的包里是 `0.2.11`。因此「tag / HEAD / 包」在 0.2.11 上**并非三者同源**，只有这一个文件的一行不同，其余 99 个受控文件逐字节一致。

0.2.12 是修复后的第一次发布：版本号随提交进入 git，`v0.2.12` 指向的发布提交 `79fa6f7` 与 mooncakes 上的 0.2.12 包逐文件一致，同源比对退出码为 0、无输出。提交表基线 `b5da44f` 是该发布提交之后的 4 条提交：`e031952`、`634df8f`、`a063125` 为纯文档提交，`b5da44f` 改示例与文档，不改库 API 与既有测试。0.2.9 与 0.2.11 作为已发布的历史保留原样，不重指 tag。修复的两条路与实际走法：

1. ~~把 `moon.mod` 的 0.2.11 版本行提交，并把 tag `v0.2.11` 重指到该提交~~ —— **未采用**：改写已发布的 tag 会改动发布历史；
2. ~~从修复提交发布 0.2.12，让 tag、发布提交与包重新指向同一棵树~~ —— **已采用**：0.2.12 发布自 `79fa6f7`，tag `v0.2.12`、发布提交与包三者同源；基线 `b5da44f` 及其后的提交不含库 API 或既有测试变化。

**发布时刻与 checksum 的来源**：`https://mooncakes.io/api/v0/modules/qqq66668/groklite` 的 `versions` 数组只给版本号与 `yanked`，不给时间；但每个版本的文档页 `https://mooncakes.io/docs/qqq66668/groklite@<version>` 内嵌了该版本的 manifest JSON，含 `created_at` 与 `checksum`，上表第二、四列即从该 JSON 逐版取出（表中各版本各取一次，脚本与原始输出见验收证据目录 `15_registry_created_at.txt`）。0.2.11 的 `created_at` 换成 UTC+8 是 `2026-12-14 23:17:40`，与先前记录的本地时间一致。0.2.0–0.2.3 没有 git tag（远端 `git ls-remote --tags origin` 从 `v0.2.4` 开始），它们的「包↔提交」绑定靠上表的逐字节比对完成，不依赖 tag；事后补打 tag 会改写历史声明，本文档不做。

## 8. 内置规则全表（自 README 移入）

45 条规则，每条都有样本行：`src/corpus_test.mbt` 的 `every builtin rule compiles and matches its corpus sample` 表从 0.2.17 起覆盖全部 45 条（此前 27 条），并断言表长等于 `builtin_registry().size()`，所以「加了规则却没加样本」会让测试失败。计数由 registry 现算而非写死：

```sh
moon run tools/verify -- rules   # 逐行打印规则名，末行 builtin_rules=45
```

| Family | Rules |
|---|---|
| Text | `WORD` `NOTSPACE` `SPACE` `DATA` `GREEDYDATA` `QS` `QUOTEDSTRING` `USER` `CJK` |
| Numbers | `NUMBER` `INT` `POSINT` `NONNEGINT` `BASE10NUM` `FLOAT` `BASE16NUM` |
| Network | `IP` `IPV4` `IPV6` `HOST` `HOSTNAME` `HOSTPORT` `IPORHOST` `SYSLOGHOST` `MAC` |
| Time | `TIME` `MONTH` `MONTHNUM` `MONTHDAY` `DAY` `YEAR` `TIMESTAMP_ISO8601` `HTTPDATE` `SYSLOGTIMESTAMP` `TZ` |
| Request / paths | `STATUS` `URIPATH` `URIPARAM` `UNIXPATH` |
| Identity | `UUID` `EMAILADDRESS` |
| Logging | `PROG` `SYSLOGPROG` `SYSLOGBASE` `LOGLEVEL` |

0.2.16 新增的三条（上游同名，规则体在本仓库按 `docs/limits.md` 的语法重写）：

| Rule | Body here | Sample line |
|---|---|---|
| `NONNEGINT` | `[0-9]+` | `0` |
| `UNIXPATH` | `(?:/[A-Za-z0-9_%!$@:.,+~-]+)+` | `/var/log/nginx/access.log` |
| `URIPARAM` | `\?[A-Za-z0-9$.+!*'|(){},~@#%&/=:;_\[\]<>-]*` | `?page=2&size=10` |

A rule that is missing for a format you have is two lines: `registry.add("NAME", "body")`, then the name is available as `%{NAME}` in any pattern that shares the registry. The three count assertions (`the builtin registry ships 45 rules`, `the built-in registry ships forty-five curated patterns`, `builtin_registry returns the curated set`) fail on their own if a rule is added or dropped without updating them.

## 9. 验证叙述与参照范围（自 README 移入）

这一节收的就是原来写在 README 的「Verify the claims」与「What comes from upstream」两段，README 只留命令与指针。

**一键与逐条**。`bash tools/verify_all.sh` 依次跑 `moon check --deny-warn`、默认/`wasm-gc`/`js` 三目标测试、`builtin_rules`、三个示例、HEAD 的 CI run 查询和 tag 同源检查，不写盘；干净副本路径是 `bash tools/verify_clean.sh`（先 `git archive HEAD` 到临时目录，绕开 stale `_build` 锁）。逐条命令与期望输出见 §1.3 与 §5.1。

**样本与差分**。25 条真实日志样本已进入 `moon test`（`src/real_samples_*_test.mbt`，25 样本 / 177 字段断言），20 个差分 case 进入 `src/differential_fixture_test.mbt`；独立验证器 `moon run tools/verify -- real` 末行是 `PASS samples=25 field_assertions=177`，`-- limits` 末行是 `PASS limits 5/5`。`python tools/differential.py` 默认只读，只有 `--write` 才重生成 `docs/differential.md` 与 `tools/verify/differential_cases.mbt`；它依赖 `requirements-differential.txt` 的 `pygrok==1.0.0`，不是 CI 的判据。

**参照范围（四要素，完整版在 `THIRD_PARTY_NOTICES.md`）**。

| | Rule vocabulary | Real-log samples |
|---|---|---|
| Upstream | logstash-patterns-core | logstash-patterns-core |
| Licence | Apache-2.0 | Apache-2.0 |
| Pinned reference | `patterns/legacy/grok-patterns` at `3b0ea51` | `spec/patterns/{httpd,syslog,java}_spec.rb` at `74a4098` |
| Scope | **Names only.** 41 of the 45 built-in names exist upstream; 4 do not. No rule body, test or document copied. | **Sample text copied verbatim** into `docs/fixtures/real_logs.md` as test input: 25 samples, 177 field assertions. No implementation copied. |
| Obligation met | Attribution table in `THIRD_PARTY_NOTICES.md`; upstream `NOTICE.TXT` reproduced there | Same file records the samples, their source lines and the licence |

上游同名比对的逐条方法与「38 / 42」的旧统计口径保持不变，只把总数更新为 45（新增三条上游同名，故 41 条同名、4 条自写：`STATUS`、`HOST`、`FLOAT`、`CJK`）。
