# Git 的 ignore 与 pre-commit 拦截规则（现行清单）

> 建立：2026-12-11。本文是 `/home/gao/Utilities` 仓库**所有"不入库/被拦截"规则**的唯一清单。
> 规则的实现在 [.gitignore](../../.gitignore)、[.githooks/pre-commit](../../.githooks/pre-commit) 与
> [AI_and_Agent/Agent_Assets/.gitignore](../../AI_and_Agent/Agent_Assets/.gitignore)；改规则时**同一次回复里同步改本文**。

## 0. 总原则（user directive 2026-12-11）

1. **被拦截的内容越少越好。** 丢失数据的代价远大于多推一份文件的代价。
2. **脚本、文档、配置、个人信息（含简历、LinkedIn 级别的个人信息）一律允许入库。** 个人信息公开与否由用户自己决定，不是拦截理由。
3. **只拦三类**：当前有效的密码/密钥、超大文件、纯再生/垃圾文件。
4. **旧的、已作废的密码**：用户说明需要时可以入库，走"逐文件放行名单"，不靠改通用规则（见第 4 节，名单目前为空）。
5. **文件名或目录名含 `pipeline` 的配置（`.env` 族）一律放行**，丢失损失极大。
6. **大文件仍排除**（用户 1211 明确）。
7. 任何自动写入 `.gitignore` 的规则，推送前须经用户过目（hook 1210 误判 `pipeline.env` 就是这样发生的）。

## 1. `.gitignore` 现行条目（根目录）

| 条目 | 理由 |
| :--- | :--- |
| `Server/FTP/client_credentials.env` | 真实凭证 |
| `.DS_Store`、`__pycache__/`、`.ipynb_checkpoints/`、`*.pyc` | 系统/编辑器垃圾 |
| `*.bam` `*.cram` `*.bai` `*.fastq*` `*.fq*` `*.vcf` `*.vcf.gz` `*.bcf` | 大体积、可再生的数据类型 |
| `*.log`、`*.log.gz` | 日志，可再生 |
| `multiqc_data.json` | 几十 MB，可再生；html 和分模块 txt 已入库 |
| `Server/nextflow_pipeline/logs/watchdog_migrate_H2_0729.log`、`.../drop_old_source_H2_0730.log` | 具体的两份日志 |

1211 已删除：hook 于 1210 自动追加的 `/work_logs/Working_History/Biogen_2022-2023/reconstructed/00_config/pipeline.env`（误判，该文件是核心配置）及其两行重复标题。改前备份在会话 scratchpad，未入库。

## 2. 嵌套 `.gitignore`：`AI_and_Agent/Agent_Assets/.gitignore`

| 条目 | 说明 |
| :--- | :--- |
| `*.env` `*.token` `*credential*` `*secret*` `*oauth*` | 凭据文件名 |
| `*.sqlite` `*.db` `*.jsonl` | 运行状态/客户状态 |
| `hooks/core/hook_calls.log` 等 3 项、`snapshots/*/runtime/`、`snapshots/cutover-*/` | 运行日志与临时快照 |

> ⚠ 这里的 `*.env` 与第 3 节的放行名单**不通用**：放行只作用于 pre-commit hook，不改嵌套 .gitignore。
> Agent_Assets 目录下若有含 `pipeline` 的 `.env` 需要入库，要单独在这个文件里加反向规则（`!`）——未做，待用户需要时再定。
> `*.jsonl`、`*.db` 是否含用户想保留的运行记录，待用户确认。

## 3. pre-commit hook 的拦截（`.githooks/pre-commit`）

| 类别 | 判据 | 新增文件(A) | 已入库文件(M) |
| :--- | :--- | :---: | :---: |
| 大文件 | 单个暂存文件 > **10 MB**（`LIMIT_MB=10`） | 自动写入 .gitignore 并撤出暂存 | 硬拦截 |
| 隐藏文件/目录 | 路径任一段以 `.` 开头，且不在白名单 | 同上 | 硬拦截 |
| 凭据文件名 | 命中 `CRED_NAME_RE`（`.env`、`.pem`、`.key`、`id_rsa*`、`credentials*` 等） | 同上 | 硬拦截 |
| 内容含密钥 | 高置信度密钥扫描，报行号 | 硬拦截 | 硬拦截 |

**放行名单（1211 新增，user directive）**——凭据文件名这一关的豁免：

- 路径**任一级**（文件名或目录名）含 `pipeline`（`P/p` 均可），且是 `.env` 族 → 放行。
- 但文件名本身含 `credential` / `secret` / `token` / `password` 的**仍拦截**（当前密码不得入库）。
- `.pem` / `.key` 等私钥格式即使路径含 pipeline 也仍拦截。
- 内容密钥扫描对放行文件**照常生效**。
- 实现：`CONFIG_ENV_ALLOW_RE`、`CONFIG_ENV_DENY_NAME_RE`（`.githooks/pre-commit` 第 44–46 行附近）。

**隐藏段白名单**（不拦）：`.gitignore .gitattributes .gitmodules .gitkeep .keep .githooks .github .continueignore .editorconfig .Rprofile .Renviron .claude .codex .gemini .kimi .qwen .qoder .deepseek .lingma .agent .agents .ovagent .ollama`。

## 4. 旧密码放行名单（逐文件，目前为空）

用户 1211 表示：当前密码不能推，**旧（已作废）密码有需要可以推**。我无法分辨新旧，也不读取密码，故：

- 由用户给出**文件路径清单**，并确认其中的密码**均已作废**；
- 清单到位后才在 hook 里加"逐文件放行"，**只放行清单内路径**，其余拦截不变；
- 当前名单：（空）。

## 5. 待用户确认的问题

| 问题 | 影响 |
| :--- | :--- |
| 哪些文件含旧密码、是否确认作废？ | 决定第 4 节名单 |
| `Agent_Assets` 下 `*.jsonl` / `*.db` 是否含想保留的记录？ | 决定是否从嵌套 .gitignore 去除 |
| `Agent_Assets` 下含 pipeline 的 `.env` 是否需要入库？ | 决定是否加反向规则 |

## 6. 当前未入库的内容（2026-12-12 更新）

`company/Application/`、`work_logs/My_reference/`、`work_logs/Working_History/` 下的 `BU_WashU_2011-2013/`、`UMass_2015/`、`README_index_cn.md`、一张 Screenshot png。

已入库：`CaseWestern_2015-2016/`、`Biogen_2022-2023/reconstructed/00_config/pipeline.env`（12-10 那次提交实际未包含该文件，12-12 补上）。
