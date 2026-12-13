# BU / WashU 时期（2010–2013）C、Perl、Bash 学习记录与课程代码索引

> 2026-12-08 整理（第二版；第一版归档在 `superseded_for_comparison/README/v1_20261208_first_round/`）。
> `original_recovered/` 是原件，只做过**去重**与**删除琐碎文件**，内容未改，**全部未运行**（只做过语法检查，结果见 §6）。

## 1. 时间线（实测，来自邮件与文件日期）

| 日期 | 事件 | 依据 |
| :--- | :---: | :---: |
| 2010-10 至 12 | WashU 数学系 C 课（老师 Steven Xiao，unix 服务器 lado.math.wustl.edu，账号 goodegg）：每周交作业，12-22 交 C++ 项目 | `WashU_C_course_emails_2010-2013/` 6 个文件 |
| 2010-11-05 | 请 Xiao 为 BU 在线硕士写推荐信，自述有 C 和 Fortran 编程经验 | 同上 |
| 2012 春 | BU CS575 操作系统课 hw5（文件系统与 I/O） | `C_coursework_CS575/CS575_GaoZhen_hw5.2.docx`，标题 “CS575 S2012” |
| 2012-03 | 向 WashU 基因组研究所投博士后申请时，邮件附 4 个代码样例（Java 学生类/测试、Oracle 建表、Biopython 比对脚本） | `Java_coursework/`，来源邮件主题 “Computational Biology Postdoc Application” |
| 2012-04-22 | 给自己发《Linux下Shell编程》《华大基因生物信息培训教程》两份 PDF | `shell_tutorials_collected/` |
| 2012-10 | BU CS575 hw2/作业：自己的 `p1.c` 未写完；Jimson Zhang 的 myshell、pthread 作业发给本人（见 §4） | `C_coursework_CS575/` |
| 2013-08 | Perl 练习（Learning Perl / Llama book 章节），文件日期 2013-08-23；部分脚本里是 `/mnt/isilon/maris_lab/…` 路径，说明这批练习在 CHOP Maris 实验室期间使用过 | `Perl_learning_2013/` |
| 2013-09-11 | 向 Xiao 要回 lado 账号想复习旧 C 代码；回复：lado 将下线，改用 math.wustl.edu | `WashU_C_course_emails_2010-2013/` |
| 2023–2025 | `.bashrc`/`.zshrc` 别名和彩色提示符，自发邮件 | `bashrc_2024-2025/` |

> 本人说明：“WashU 之后学 C 和 Bash”**包含 WashU 期间**。Perl 的自学始于 2008 年（见用户档案），这里的 Perl 目录只是 2013 年留下的那一批练习文件。

## 2. 目录与文件功能

### 2.1 WashU_C_learning_2010-2011/（57 个文件：56 个 .c + `new1.txt`）

来源 `wustl_c.zip`（128 个文件，文件日期统一为 2014-09-21，是打包日期，不是写作日期）。内容多为课程讲义里的例题和课后练习，按主题归类如下：

| 主题 | 文件 | 功能 |
| :--- | :---: | :---: |
| 指针与数组 | `p1.c`、`p2.c` | 字符串数组 Missouri/Colorado/Nebraska 与指针（p1.c 的 for 循环写成了逗号，本身不能编译） |
|  | `p3.c`、`p4.c`、`poit1.c`、`poit2.c`、`thing_ptr.c` | 指针算术、`*m+2` 与 `*(m+2)` 的区别、打印地址 `%p` |
|  | `p8.c`、`p9.c` | 一维/二维数组，用指针遍历二维数组 |
|  | `p10.c`、`p11.c` | 指针基础（`*n`、`&m`、`n++` 的步长），带逐行注释 |
| 动态内存 | `p7.c`、`ca.c`、`calloc.c`、`swap.c` | malloc/calloc 动态分配 float 数组并对比初值（`swap.c` 虽叫 swap，内容与 calloc.c 同类） |
|  | `D.c` | 询问个数 n，malloc 分配 int 数组，随机赋值（注释：malloc 不初始化为 0） |
| 函数与作用域 | `call.c` | 指针参数自增计数 |
|  | `fact.c`、`prime_check.c` | 阶乘函数、素数判断函数 |
|  | `variable.c` | 全局变量 hour/minute 在函数内外 |
|  | `square.c`、`squaree.c`、`squareee.c` | 宏 `SQ(x)` 求平方，三份仅有空白差异（刻意保留，不是字节完全相同） |
| 随机数与字符串 | `random.c`、`random1.c` | 随机乘法小测验与随机夸奖语；生成并打印 N=20 个随机数 |
|  | `nouns.c`、`compare.c` | 用 verbs/nouns 数组随机造句；读 verb.txt/noun.txt 判断输入是名词还是动词 |
|  | `split.c` | 自写 `my_strchr`，按斜杠把姓名拆成 First/Last |
|  | `two.c`、`two2.c`、`two3.c`、`two4.c`、`two6.c` | 反复输入两个数，输出较小值，输入 q 退出；各版本差异在 `break`/`continue` 等写法（two3 把 `continue` 拼成 `cotinue`，不能编译） |
| 排序与统计 | `paixu.c` | 输入五个整数，`swap`+`sorter` 降序排序 |
|  | `read.c` | 同上，但从文件 `numbers` 读数 |
|  | `hw510.c` | 掷两个骰子 100 次，统计点数 2–12 的出现次数 |
|  | `511.c` | 找 1000 以内的勾股数 |
| 文件读写 | `105.c`、`ex103.c`、`ex104.c`、`exb1.c`、`exb1r.c` | 往文件 `numbers` 写数/读数（exb1r 为读版本） |
|  | `ex101.c` | 向 `clients.dat` 写客户记录（银行账户例题） |
|  | `fread.c` | `fwrite`/`fseek`/`fread` 往返一个文本串 |
| 二进制记录文件 | `ex107.c`、`ex108.c`、`ex10.c`、`my6.c` | 读 `roster` 二进制文件（结构体：姓名/院系/ID/GPA），打印、计数、算平均 GPA |
|  | `ex109.c` | 按 ID 查找学生，修改 GPA 后写回 roster |
| 结构体与枚举 | `ex94.c`、`ex95.c` | 枚举取值、枚举循环 |
|  | `ex97.c` | 结构体 point，计算两点距离 |
|  | `ex98.c`、`D1.c` | 结构体数组打印（person：姓名/年龄/工资；course：课程名/人数，同 12-15 作业第 1 题） |
| 数据结构 | `list1.c` | 单向链表的插入/删除/打印（菜单交互，教材例题） |
| C++ | `ex1.c` | 2010-12-22 交的 C++ 项目：按引用与按地址交换两个数，并打印变量地址 |
| Bash | `new1.txt` | 一个 2 行的 bash 脚本：`#1/bin/bash`（应为 `#!`）+ `echo "hello nano edutor"`，是最早的 Bash 痕迹 |

### 2.2 Perl_learning_2013/（48 个文件：47 个 .pl + `infor.txt`）

来源 `learningPerl.zip`（69 个文件）。按 Learning Perl（Llama book）章节顺序：

| 主题 | 文件 | 功能 |
| :--- | :---: | :---: |
| 入门/字符串 | `hello.pl`、`say.pl`、`strOp.pl`、`gravity_catching.pl` | hello world；`say`（Perl 5.10）；字符串连接与重复 `x`；反引号捕获 `date` 输出与 `chomp` |
| 数组/列表 | `array.pl`、`list.pl`、`print_list.pl`、`foreach.pl`、`my_lexical.pl` | 数组下标、`qw//`、区间、`foreach`、`my` 词法变量 |
| 哈希 | `hash1.pl`、`hash2.pl`、`hash3.pl` | 哈希的列表写法、`=>` 写法、`keys`/`values`/排序遍历 |
| 子程序 | `findmax.pl`、`reverse.pl`、`reverse_list_input.pl`、`reverse_arguments_argv.pl`、`reverse_arguments_argv2.pl`、`state_var.pl` | 求最大值、区间反转（参数分别来自变量、`@_`、`@ARGV`）、`state` 变量做累加 |
| 输入输出 | `STDIN_defined.pl`、`STDIN_undef.pl`、`while_input.pl`、`while.pl`、`diamond_reading.pl`、`diamond_reading2.pl`、`chomp_join.pl`、`while_split.pl`、`handler.pl`、`handler5.pl`、`glob.pl`、`system.pl` | 读标准输入与 `defined`、钻石操作符 `<>`、按冒号切分重排列、文件句柄（读 /etc/passwd、`select` 改输出句柄追加到 infor.txt）、文件通配、`system` 返回值 |
| 正则 | `re.pl`、`re1.pl`、`re_binding.pl`、`re_catching.pl`、`re_auto_catching.pl`、`re_no_case.pl`、`re_split_join.pl`、`re_substitute.pl`、`re_substi.pl`、`match_in_list.pl`、`match_in_list_multi_match.pl` | 匹配、`=~` 绑定、捕获 `$1`、忽略大小写、替换 `s///`、列表上下文匹配 |
| 模块 | `basename.pl`、`basename_module.pl`、`basename_module1.pl`、`basename_module2.pl`、`basename_module3.pl`、`module_substi.pl` | 用正则 `s#.*/##` 与 `File::Basename` 取文件名；示例路径取自当时的测序样本目录 |
| 其他 | `infor.txt` | handler5.pl 追加写入产生的文本（两行示例文字） |

### 2.3 WashU_C_course_emails_2010-2013/（6 个文件）

| 文件 | 内容 |
| :--- | :---: |
| `20101027_homework_10-27.txt` | 交作业：数字反转（`fgets`+`sscanf`+`sprintf`）、洗牌 swap；附运行结果 |
| `20101105_ref_letter_request_to_Xiao_and_homework_1103.txt` | 请 Xiao 写 BU 在线硕士推荐信；Xiao 回复“No Problem”；邮件链里嵌着 11-03 的作业 |
| `20101215_homework_12-15_cover.txt`、`…_attachment.txt` | 12-15 作业：结构体数组、字符串数组、写随机数文件、swap 排序等（编号 1、8、11、12…） |
| `20101222_project_C++_swap_by_ref_vs_by_address.txt` | C++ 项目全文，即 `ex1.c` |
| `20130911_asking_Xiao_for_lado_account_access.txt` | 要回 lado 账号的往来；回复 lado 将下线 |

### 2.4 C_coursework_CS575/（4 个文件）

| 文件 | 功能与作者 |
| :--- | :---: |
| `myshell_AUTHOR_Jimson_Zhang.c` | **作者 Jingsheng (Jimson) Zhang**，2012-10-01。完整的自制 shell（fork/execvp/wait、history、cd），2012-10-11 发给本人 |
| `a3_AUTHOR_Jimson_Zhang.c` | **作者 Jimson Zhang**。pthread 互斥锁 + 条件变量的生产者/消费者作业，2012-10-18 发给本人 |
| `p1_Zhen_Gao_incomplete_hw2.c` | 本人 hw2 的未完成稿（头注 “Zhen Gao 10/09/2012”），骨架来自老师提供的模板，**不能编译** |
| `CS575_GaoZhen_hw5.2.docx` | CS575 S2012 hw5 答卷（文件系统与 I/O） |

> Jimson 的两份是他人作品，仅作参考保存；邮件里 Jimson 提醒“最好不要只改变量名，格式一样一看就能看出来”。本档案不把这两份当作本人的编程能力证据，仅如实记录其来源。

### 2.5 其他

| 目录 | 文件 | 功能 |
| :--- | :---: | :---: |
| `Java_coursework/` | `Student.java`、`Test.java` | BU Java 课：Student 类；Test 读 data.txt，用 ArrayList 与 HashMap 存学生 |
|  | `Oracle_Pl_SQL_sample.txt` | Oracle 建表脚本（Director、Movie 等电影租赁库） |
|  | `alignment.py` | 用旧 Biopython（`Bio.Fasta`）读取 Fasta 格式比对的脚本，**作者待查**（可能来自 Biopython 示例） |
| `shell_tutorials_collected/` | 2 个 PDF | 《Linux下Shell编程》（0.78 MB）、《华大基因生物信息培训教程》（7.5 MB）。**第三方版权资料，仅作个人学习档案，不得进公开仓库** |
| `bashrc_2024-2025/` | 2 个 txt | 2024-07 完整版与 2025-02 精简版 `.bashrc`（别名、颜色、PS1 提示符），价值低 |

## 3. 去重与未保存

| 项目 | 说明 |
| :--- | :---: |
| 完全重复 | 1 个：`two5.c` 与 `two2.c` 字节相同，已删，记录在 [DUPLICATES_removed.tsv](DUPLICATES_removed.tsv) |
| 琐碎文件 | 7 个已删，见 [NOT_KEPT_trivial_files.tsv](NOT_KEPT_trivial_files.tsv)：`c1.c`、`jiajia1.c`、`ling.c`、`love.c`、`hello.c`、`hellobao.c`（hello-world 或私人留言）、`copy.c`（11 字节，只是 ELF 头残片） |
| 未保存 | wustl_c.zip 里约 40 个 ELF 可执行文件与 `fact.o`（可重编译）；`roster`（含 30 位同学姓名）和 `ex106.c`（写入 roster 的初始化数据，含同学姓名）；`mbox`（8 封自测邮件）；3 个 0 字节 .c；Llama book 随书样例目录 |

## 4. 来源

| 内容 | 来源 |
| :--- | :---: |
| WashU C、Perl | 用户提供 `/home/gao/Utilities/work_logs/wustl_c.zip`、`learningPerl.zip`（原 zip 仍在原位未动） |
| C 老师往来 | 用户 2026-12-09 从 Yahoo 转发到 biology.gao 的 5 封邮件 |
| CS575、Java、教程、`.bashrc` | biology.gao 邮箱 2012–2025 年邮件附件与正文 |

## 5. 敏感信息提示

| 位置 | 内容 | 处理 |
| :--- | :---: | :---: |
| `Perl_learning_2013/hash1.pl`–`hash3.pl` | 家庭成员称呼与年龄 | 原样保留，**勿公开** |
| `Perl_learning_2013/basename*.pl` | CHOP Maris 实验室 TARGET 样本目录路径 | 原样保留，**勿公开** |
| `C_coursework_CS575/`、教程 PDF | 他人作品/版权资料 | 仅个人参考 |
| 整个 `Working_History/` | 未纳入 git（`Utilities` 是公开仓库），提交前须排除 | — |

## 6. 实测检查（只做语法检查，未运行）

| 检查 | 结果 |
| :--- | :---: |
| `gcc -w -fsyntax-only -x c`，原 64 个 .c（删除琐碎文件前） | 51 通过；13 未通过：c1 compare copy ex1 exb1r hellobao jiajia1 nouns p1 split swap two3 two（其中 ex1.c 是 C++；p1.c、two3.c 的原因见 §2.1；其余原因未逐个查） |
| `perl -c`，47 个 .pl | 46 通过；`module_substi.pl` 未通过（`use File::Basename` 后缺分号） |

未通过的原件**不修改**，留作当时的真实学习记录；若要重构，新建 `reconstructed/`。

## 7. 待办

1. Yahoo 邮箱其余邮件（应用专用密码入口不存在，等用户用 Download your data 导出）。
2. Dropbox `ProgramCodes`（我的连接器账号不对，等用户下载 zip）。其中很可能有 `Maching-Learning-Weka`（Case 的 Java 当年读写的数据目录）。
3. 重构 `reconstructed/`：挑有代表性的 C/Perl 练习整理为带说明、可编译、带测试的版本。
