# Rime（小狼毫 + 雾凇拼音）速查手册

> 本机环境：Windows，小狼毫 Weasel 0.17.4，当前方案：**雾凇拼音（rime-ice）**
> 整理日期：2026-12-09

---

## 一、背景

### 1. Rime 是什么

**Rime（中州韵输入法引擎）**是佛振（GitHub: lotem）开发的开源输入法引擎。它只负责"把按键变成文字"的核心逻辑，界面交给各个平台的前端程序。

- 所有行为都写在 YAML 配置文件里（方案、词库、标点、快捷键），可以随意定制
- 完全本地运行，不联网，不上传输入内容
- 同一套配置可以在 Windows / macOS / Linux 之间共用

| 平台 | 前端名称 | 说明 |
| :--- | :---: | :---: |
| Windows | 小狼毫 Weasel | 本机正在使用 |
| macOS | 鼠须管 Squirrel | |
| Linux | ibus-rime / fcitx5-rime | WSL 图形界面里也可用 |
| Android | 同文输入法 Trime | |

### 2. 小狼毫（Weasel）

小狼毫是 Rime 在 Windows 上的前端，负责候选框显示、托盘图标和部署。

- 程序目录：`C:\Program Files\Rime\weasel-0.17.4\`
- 用户配置目录：`%APPDATA%\Rime`（所有自定义都改这里）
- 改完配置后必须**重新部署**：右键托盘图标 → 重新部署

开始菜单里的相关项目：

| 程序 | 作用 | 常用程度 |
| :--- | :---: | :---: |
| Weasel Deploy | 重新部署，配置修改后生效 | 高 |
| Weasel User Folder | 打开用户配置目录 | 高 |
| Weasel Settings | 选择方案、皮肤 | 中 |
| Weasel Sync User Profile | 同步/备份用户词典 | 低 |

### 3. 雾凇拼音（rime-ice）

雾凇拼音是 iDvel 维护的一套 Rime **配置方案**（GitHub: iDvel/rime-ice，GPL-3.0）。原版 Rime 默认自带"朙月拼音"，词库较旧；雾凇拼音提供长期维护的简体词库，开箱即用。

- 支持全拼和多种双拼
- 自带英文混输、自动纠错、模糊音、简繁转换、emoji
- 一些功能用前缀键触发，**和原版朙月拼音不一样**（见下文）

---

## 二、⚠️ 最容易踩的坑：符号前缀是 `v`，不是 `/`

| 方案 | 希腊字母 | 数学符号 | 说明 |
| :--- | :---: | :---: | :---: |
| 朙月拼音（Rime 原版） | `/xl` | `/sx` | 刚装好时的默认方案 |
| 雾凇拼音（当前） | `vxl` | `vsx` | 现在用的方案 |

在雾凇拼音里打 `/xl`，`/` 会直接上屏，`xl` 被当成拼音（出来"希腊、向量"），这**不是坏了**。

---

## 三、常用前缀速查（雾凇拼音，全拼）

### 1. 符号（`v` 开头）

| 输入 | 输出 | 备注 |
| :--- | :---: | :---: |
| `vhelp` | 符号分类清单 | 忘了缩写就打这个 |
| `vxl` | α β γ δ ε … | 希腊小写 |
| `vxld` | Α Β Γ Δ … | 希腊大写（以 vhelp 为准） |
| `vsx` | ± ÷ × ∈ ∑ ∏ ≠ … | 数学符号 |
| `vjt` | ← → ↑ ↓ … | 箭头（以 vhelp 为准） |

候选很多时用 `-` / `=` 或 PageUp / PageDown 翻页。

### 2. 其他实用功能

| 输入 | 功能 | 示例 |
| :--- | :---: | :---: |
| `rq` | 当前日期/时间，多种格式 | 2026-12-09 |
| `nl` | 今天农历 | |
| `U` + 码位 | Unicode 字符 | `U3b1` → α |
| `cC` + 算式 | 计算器 | `cC1+2*3` → 7 |
| `R` + 数字 | 中文大写数字 / 金额 | `R123` → 壹佰贰拾叁 |
| `uU` + 部件 | 拆字/部首反查 | 打不出的生僻字 |
| `uuid` | 生成 UUID | |

---

## 四、快捷键

| 按键 | 作用 | 备注 |
| :--- | :---: | :---: |
| `Shift` | 中 / 英切换 | 打不出中文先按这个 |
| `F4` 或 `` Ctrl+` `` | 方案选单 | 切方案、全半角、简繁、emoji |
| `Esc` | 取消当前输入 | |
| `Win + 空格` | 切换 Windows 输入法 | |
| `Ctrl + 空格` | 中英文切换（本机习惯） | 见自己的笔记 |
| `Win + Shift + S` | Windows 截图工具 | 非 Rime 功能 |

---

### 每页候选数：10 个（2026-12-09）

**问题：** 原来设成每页 15 个，但第 11–15 个候选选不了，第 15 个的序号显示成 5。

**原因：** Rime 的选字键默认只有 `1234567890` 这 10 个。`page_size` 只决定每页显示几个候选，不会给第 11 个以后的候选分配按键，所以序号循环显示，按 1–5 只能选到前 5 个。

**当前设置：** 改回 10 个，正好对应数字键 1–9、0。两个文件都要改，并且保持一致：

```yaml
# default.custom.yaml 和 rime_ice.custom.yaml 的 patch: 下面
  "menu/page_size": 10
```

> ⚠️ 改完必须**重新部署**才生效。判断有没有生效：看 `%APPDATA%\Rime\build\rime_ice.schema.yaml` 里的 `page_size`，如果还是 15，说明还没部署。

翻页用 `-` / `=` 或 PageUp / PageDown。

如果以后真的想要每页 15 个，必须再补 5 个选字键，并且让序号标签也一一对应（不推荐）：

```yaml
# rime_ice.custom.yaml
patch:
  menu/page_size: 15
  menu/alternative_select_keys: "1234567890!@#$%"
  menu/alternative_select_labels: [ "1","2","3","4","5","6","7","8","9","0","A","B","C","D","E" ]
```

| 方案 | 改动 | 优点 | 缺点 |
| :--- | :---: | :---: | :---: |
| page_size 10（当前） | 1 行 | 不会冲突，数字键直选 | 每页少 5 个 |
| 15 + 自定义选字键 | 3 行，可能还要改标点 | 一页看得更多 | 后 5 个要按 Shift，`! @ # $ %` 可能被标点功能抢走，字母键又被拼音占用 |

---

## 五、想恢复用 `/` 打符号

在 `%APPDATA%\Rime` 下新建或编辑 `rime_ice.custom.yaml`：

```yaml
patch:
  recognizer/patterns/punct: '^/([0-9]|10|[A-Za-z]+)$'
```

保存后右键小狼毫托盘图标 → **重新部署**。

> 注意：只改 `*.custom.yaml`，不要直接改 `rime_ice.schema.yaml`，否则更新雾凇拼音时会被覆盖。

---

## 六、模糊音（已开启 in/ing、zh/z、ch/c、sh/s，2026-12-09）

雾凇拼音默认**不开**模糊音。已在 `%APPDATA%\Rime\rime_ice.custom.yaml` 末尾加入：

```yaml
  # 模糊音：in / ing 互通（2026-12-09 添加）
  "speller/algebra/+":
    - derive/in$/ing/
    - derive/ing$/in/
    # 模糊音：zh/z、ch/c、sh/s 互通（2026-12-09 添加）
    - derive/^([zcs])h/$1/          # zh ch sh → z c s
    - derive/^([zcs])([^h])/$1h$2/  # z c s → zh ch sh
```

- `"speller/algebra/+"` 表示**追加**到原有规则后面，不会覆盖雾凇自带的纠错、简拼规则
- 原文件备份：`rime_ice.custom.yaml.bak-20261209`
- 改完必须：右键托盘小狼毫 → **重新部署**

验证方法：

| 输入 | 应出现 | 说明 |
| :--- | :---: | :---: |
| `xin` | 新、心、行、星 | in → ing |
| `ming` | 名、明、民、敏 | ing → in |
| `jinxing` / `jingxin` | 进行、精心 | 两种写法都出词 |
| `zi` | 字、自、知、只 | z → zh |
| `si` / `shi` | 是、四、时、思 | s ↔ sh |
| `cangku` / `changku` | 仓库 | c ↔ ch |

其他常用模糊音（照样加两行到同一列表里，再重新部署）：

| 模糊音 | 要加的两行 | 典型例子 |
| :--- | :---: | :---: |
| en / eng | `derive/en$/eng/`、`derive/eng$/en/` | 身 / 生 |
| an / ang | `derive/an$/ang/`、`derive/ang$/an/` | 山 / 上 |
| ian / iang | `derive/ian$/iang/`、`derive/iang$/ian/` | 先 / 想 |
| l / n | `derive/^l/n/`、`derive/^n/l/` | 来 / 奶 |
| f / h | `derive/^f/h/`、`derive/^h/f/` | 飞 / 灰 |

> 提示：模糊音越多，候选越杂。如果只是"分不清"而不是"发不准"，也可以只开单向，例如只留 `derive/in$/ing/`。
> 完整规则清单见 `rime_ice.schema.yaml` 里 `speller/algebra` 下被注释掉的「模糊音」一节。

---

## 七、排查清单（打不出来时按顺序检查）

1. `Win + 空格`：当前输入法是不是小狼毫？
2. `Shift`：是不是在英文模式？
3. `F4`：当前方案是哪个？决定用 `v` 还是 `/`
4. 换到记事本里试：只在某个程序（Positron、WSL 终端、RStudio）里不行，就是那个程序对输入法的支持问题
5. 改过配置之后有没有**重新部署**（模糊音、符号前缀都需要）
6. 实在不行：`Win + .` → Ω 符号面板，Windows 自带，不依赖输入法

---

## 八、代码里直接写希腊字母（不用输入法）

| 语言 | 写法 | 结果 |
| :--- | :---: | :---: |
| R | `"\u03b1"` | α |
| Python | `"\N{GREEK SMALL LETTER ALPHA}"` 或 `"\u03b1"` | α |
| LaTeX / Markdown 公式 | `$\alpha$` | α |
| ggplot2 坐标轴 | `expression(alpha)` | α |

---

参考：
- 雾凇拼音：https://github.com/iDvel/rime-ice
- Rime 官网：https://rime.im
