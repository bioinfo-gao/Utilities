# BU / WashU 时期（2010–2013）C、Perl、Bash 学习记录与课程代码

> 状态：**原件已归位，尚未清洗/重构**（2026-12-08 第一轮）。`original_recovered/` 里的文件一律保持原样，只复制，不改动。

## 1. 内容与来源

| 子目录 | 文件数 | 来源 | 说明 |
| :--- | :---: | :---: | :---: |
| WashU_C_learning_2010-2011 | 65 | 用户提供 `work_logs/wustl_c.zip`（128 个文件） | 64 个 .c + new1.txt。指针/结构体/链表/文件读写/随机数/排序等练习（p1–p11、ex94–ex109、list1、nouns 等）。WashU 数学系 unix 服务器（lado）上的 C 课程，邮件日期 2010-11 |
| WashU_Perl_learning_2013 | 48 | 用户提供 `work_logs/learningPerl.zip`（69 个文件） | 47 个 .pl + infor.txt。对应 Learning Perl（Llama book）的标量/列表/哈希/正则/文件句柄/模块练习 |
| C_coursework_CS575 | 4 | 邮件附件（biology.gao，2012-10） | BU CS575 操作系统课：`myshell_AUTHOR_Jimson_Zhang.c`、`a3_AUTHOR_Jimson_Zhang.c`（**作者 Jingsheng (Jimson) Zhang**，他人代码，仅作参考保存）；`p1_Zhen_Gao_incomplete_hw2.c`（本人未写完、不能编译的 hw2）；hw5 docx |
| Java_coursework | 4 | 邮件附件（2012） | Student.java、Test.java、Oracle PL/SQL 示例、alignment.py（作者待查） |
| shell_tutorials_collected | 2 | 邮件附件（2012-04-22 自发邮件） | 《Linux下Shell编程》、《华大基因生物信息培训教程》两份 PDF。**第三方版权资料，只作个人学习档案，不得进入公开仓库** |
| WashU_C_course_emails_2010-2013 | 6 | 用户从 Yahoo 转发到 biology.gao 的 5 封邮件（2026-12-09 收到） | 与 C 老师 Steven Xiao (slxiao@math.wustl.edu) 的往来：2010-10-27 作业、2010-11-03 作业（嵌在推荐信邮件里）、2010-11-05 请他写 BU 在线硕士推荐信、2010-12-15 作业附件、2010-12-22 C++ 项目、2013-09-11 请他恢复 lado 账号 |
| bashrc_2024-2025 | 2 | 自发邮件正文 | .bashrc 别名/配色提示符，价值低，留存备查 |

## 2. 没有保存的内容（及原因）

| 项目 | 原因 |
| :--- | :---: |
| wustl_c.zip 里的 ELF 可执行文件（约 40 个）、fact.o | 二进制可由源码重新编译 |
| `roster`、`ex106.c` | 含 30 位同学姓名（第三方个人信息）。`ex106.c` 仅是写入 roster 的初始化数据 |
| `mbox`（358 KB 中 8 封） | 全是 2010-11 给自己发的测试邮件，无代码价值 |
| 0 字节的 .c（a2.c、callloc.c、pointer1.c） | 空文件 |
| llamabook__download_sample_files/ | O'Reilly 随书样例，非本人作品 |

## 3. 实测检查（只做语法检查，未运行程序）

| 检查 | 结果 |
| :--- | :---: |
| `gcc -w -fsyntax-only -x c`，64 个 .c | 51 通过；13 未通过：c1 compare copy ex1 exb1r hellobao jiajia1 nouns p1 split swap two3 two（其中 ex1.c 是 C++，其余原因未逐个查） |
| `perl -c`，47 个 .pl | 46 通过；module_substi.pl 未通过（`use File::Basename` 后缺分号） |

未通过的原件**不修改**；若要重构，请新建 `reconstructed/` 并保留这份原样。

## 4. 待办

1. ~~找 C 老师 slxiao 的邮件~~ 已找到 5 封（用户转发，见上表）。
2. Yahoo 邮箱（zhen.gao@yahoo.com）无法直连：账号页面没有应用专用密码入口，待用户用 Download your data 导出。
3. Dropbox ProgramCodes：已确认第二个共享链接就是 ProgramCodes，但我这边的 Dropbox 连接器是公司账号，读不到，也不能从命令行下载，待用户下载 zip。
4. 重构 `reconstructed/`：挑有代表性的 C/Perl 练习做成带说明、可编译、带测试的版本。

## 5. 时间线（来自上述邮件，实测）

| 日期 | 事件 |
| :--- | :---: |
| 2010-10-27 | 交 C 作业（数字反转、洗牌 swap），自述“每题都测试过” |
| 2010-11-05 | 请 Xiao 为 BU 在线计算机信息系统硕士写推荐信，自述有 C 和 Fortran 编程经验 |
| 2010-12-22 | 交 C++ 项目（按引用 vs 按地址交换），即 WashU_C_learning 里的 ex1.c |
| 2013-09-11 | 以“C programming 课程旧学生”身份向 Xiao 要回 lado 账号，想复习早年 C 代码；回复：lado 即将下线，请改用 math.wustl.edu |
