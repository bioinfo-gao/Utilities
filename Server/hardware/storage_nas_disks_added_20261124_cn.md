# /mnt/nas 13 块 USB 盘与 /mnt/backup_nas：何时、谁、怎么接入（2026-12-19 核查）

> 核查时间：2026-12-19（美东）。以下"事实"均来自本机命令输出；"推断"单独标注。

## 1. 结论

| 问题 | 结论 | 依据 |
| :--- | :---: | :--- |
| 什么时候加的 | 2026-11-24 22:44–22:49（美东）格式化并挂载 13 块；22:21 先挂 `sde` 做备份 | 挂载点 mtime；`/etc/fstab` mtime 22:49:55 |
| 谁加的 | 账号 `saveguest`（uid 1000），用 sudo 提权为 root | `/var/log/auth.log*` |
| 物理直连还是远程 | **物理直连本机**，USB（uas）外接盒，不是 NFS/SMB | `findmnt`、`lsusb -t`、`/sys/block/*` 路径 |
| 能否用 `df -h` 看到 | **能**，13 块 + backup_nas 都在 `df -h` 输出里 | 见 §5 |

## 2. 时间线（auth.log，2026-11-24，美东）

| 时间 | 操作 |
| :--- | :--- |
| 22:21 | `saveguest` sudo：`mkdir /mnt/backup_nas`，挂 `sde`，rsync `/home/lhn/` → `/mnt/backup_nas/home-lhn-archive-20261125/` |
| 22:21–22:40 | `saveguest` sudo：对 `sdd`、`sdf`…`sdq` 逐块只读挂到 `/mnt/_probe`，探测后卸载（确认无数据） |
| 22:26:42 | `tee` 写 `home-lhn-archive-20261125/_ARCHIVE-INFO.txt` |
| 22:44:49 | `saveguest` sudo：`bash -s`（整段脚本经标准输入交 root 运行），至 22:49:55 会话关闭 |
| 22:51:47 | `saveguest` sudo：`tee /mnt/nas/README.txt` |

- **推断（日志未直接记录）**：13 块盘的 mkfs、建挂载点、写 `/etc/fstab` 在 22:44:49–22:49:55 那段 `bash -s` 里。审计只记了脚本的开头和结束，没有记内部命令。依据是时间吻合：fstab mtime = 22:49:55。
- README 署名 "Juan"。Juan 是否就是 `saveguest` 背后的人，日志无法确认。
- 登录记录：`saveguest` 当天 22:03 从 `127.0.0.1` 登录；我**没有**读 `/home/saveguest` 下的任何文件（他人家目录）。

## 3. 盘的布局

| 挂载点 | 设备 | 容量 | 状态（核查时） |
| :--- | :---: | :---: | :--- |
| `/mnt/nas/nas01` … `nas13` | sdd1, sdf1 … sdq1（共 13 块） | 各 9.1T | 全新 ext4，仅 `lost+found`，已用 1% |
| `/mnt/backup_nas` | sde（整盘，无分区表） | 9.1T | 71G，内含 `home-lhn-archive-20261125`（账号 lhn 的 76.5 GB 备份，**勿删，先问 Juan**） |
| `/srv/external_data` | sdc1 | 9.1T | 已用 47%，`projects_2026H2` 与 `projects_2027Q1` 物理位置 |
| `/Work_bio` | sdb1 | 9.1T | 已用 29% |
| `/mnt/ex_8T_SSD` | sda1 | 7.3T | 已用 83%（SanDisk Desk SSD，USB） |
| `/` | nvme0n1p2 | 916G | 已用 91% |

`/etc/fstab`：13 条 `UUID=… /mnt/nas/nasNN ext4 defaults,nofail 0 2`，`nofail` 表示盘缺失时不阻塞开机。

### 盘上 README（`/mnt/nas/README.txt`，2026-11-25，联系人 Juan）摘要
- `/home` 只放配置、代码；`/Work_bio/<you>` 放活跃数据；`/mnt/nas/nas01-13` 放冷数据/归档；`/srv/external_data` 为更多归档空间。
- nas 盘是**单份、USB 外接盒、未备份**；重要数据必须存两处。
- 在盘上建自己名字的目录（如 `/mnt/nas/nas03/gao/`）；别人的目录不要动。
- 不要 reformat / repartition / fsck 而不先问 Juan；盘消失先查 USB 盒电源。

## 4. 物理连接

- 16 个 AKiTiO NT2 U31C 外接盒（USB ID `2ce5:0014`），驱动 `uas`。
- 全部挂在 USB Bus 10 的 hub 级联下：根 hub → Port 2 / Port 4 两条链，每条下面再接 4 口 hub，各带 8 块盘；链路速率 5000M。
- `sdd`：`usb10/10-2/10-2.1/10-2.1.2`；`sde`：`10-2/10-2.4/10-2.4.1`；`sdq`：`10-4/10-4.4/10-4.4.4`。
- 另有 `sda`（SanDisk Desk SSD）在 Bus 04（10000M）；系统盘为 NVMe。
- 影响：同一 hub 链路上的盘**共享 5 Gbps**，多盘并发读写互相拖慢；盒子断电/松动盘会消失。
- 盘型号：全部 16 块 10 TB 机械盘的型号见 §6.1。

## 5. 查看命令

```bash
df -h | grep -E 'nas|backup_nas'          # 容量（nas 盘能直接用 df 看到）
findmnt -D /mnt/nas/nas01                 # 挂载来源与文件系统
lsblk -d -o NAME,SIZE,MODEL,TRAN,SERIAL   # 型号/接口/序列号
lsusb -t                                  # USB 拓扑（hub 级联）
sudo zgrep -h sudo /var/log/auth.log*     # 谁做了什么（需读 adm 组日志）
```

关于 `df -h`：nas 盘**可以**用 `df -h` 看到，会和系统盘、`/Work_bio` 混在一长串里，故需加 `grep`。一开始我在 `findmnt -no SOURCE,FSTYPE` 上没得到输出，是参数用法问题，不是看不到挂载。

## 6. 盘的物理性质、品牌与转速（2026-12-19 补充）

> 型号来自 `lsblk -d -o NAME,SIZE,ROTA,TRAN,MODEL,VENDOR,SERIAL`（实测）。**转速除 `sdh` 外均为厂商标称值**：本机无 `smartctl`，`hdparm -I` 需 root，Claude 的会话无 sudo 密码；`sdh` 由用户手动 sudo 实测。

### 6.1 型号、品牌、标称转速

| 型号 | 品牌/系列 | 块数 | 设备 | 标称转速 | 转速把握 |
| :--- | :---: | :---: | :--- | :---: | :---: |
| ST10000VN0004-1ZD101 | Seagate IronWolf | 6 | sdd sde sdf sdm sdp sdq（`sde` 是 backup_nas） | 7200 RPM | 高 |
| ST10000VN0008-2JJ101 | Seagate IronWolf | 7 | sdb（/Work_bio）sdc（/srv/external_data）sdi sdj sdk sdl sdo | 7200 RPM | 高 |
| ST10000VN0008-2PJ103 | Seagate IronWolf | 2 | sdg sdn | 7200 RPM | 高 |
| WDC WD101EFBX-68B0AN0 | WD Red Plus | 1 | sdh（nas04） | 7200 RPM（**已实测**：2026-12-19 用户 `sudo hdparm -I /dev/sdh` 得 `Nominal Media Rotation Rate: 7200`） | 实测 |

- 共 16 块 10 TB 机械盘（ROTA=1，TRAN=usb），格式化后显示 9.1T。其中 nas01–13 为 13 块，另 `/mnt/backup_nas`、`/Work_bio`、`/srv/external_data` 各 1 块。
- nas01–13 的型号构成：VN0004 5 块（sdd sdf sdm sdp sdq）、VN0008 7 块（sdg sdi sdj sdk sdl sdn sdo）、WD 1 块（sdh）。
- IronWolf 与 WD Red Plus 均为 NAS 级盘，面向 7×24 运转。nas 盘大多同型号，同批次盘可能在相近时间出故障（**推断**，未核对生产批次）。
- `/mnt/ex_8T_SSD`（sda）是 SanDisk Desk SSD（USB），无转速；系统盘为 Samsung 970 EVO 1TB（NVMe）。
- 想实测转速：`sudo hdparm -I /dev/sdh | grep -i rotation`，或装 `smartmontools` 后 `sudo smartctl -i -d sat /dev/sdh | grep -i rotation`；全部盘可把 `sdh` 换成 `sd[b-q]`。

### 6.2 为什么叫 nas、而不是普通盘

- 这里的 nas 指"冷数据/归档"用途，**不是网络存储**：不走 NFS/SMB，是 USB 直连的本地盘（见 §1、§4）。
- 加盘者（账号 `saveguest`，README 署名 Juan）为何取此名，日志与 README 均无记录。**推断**：用 NAS 级机械盘换每 TB 最低成本的大容量，并用 `nas` 与 `/Work_bio`、`/srv/external_data` 区分，提示"慢、便宜、不保证备份"。

### 6.3 优劣

| 方面 | 优点 | 缺点 |
| :--- | :---: | :---: |
| 容量与成本 | 每 TB 最便宜；nas01–13 共约 118 TB（13 × 9.1T），远大于 `/Work_bio` 和 `/srv/external_data` | 机械盘随机读写慢 |
| 带宽 | 单盘顺序读写够归档用（约 200 MB/s，**典型值，未实测**） | 两条 USB hub 链各共享 5 Gbps，多盘并发互相拖慢；机械盘并发读是负优化 |
| 可靠性 | 盘本身是 NAS 级 | 单份存储，无 RAID、无备份；USB 盒断电或松动盘会掉线；一块坏了，其上数据即丢 |
| 管理 | 每块独立，坏一块不影响其他块；`nofail` 使缺盘不阻塞开机 | 手动分到 13 个目录，无统一命名空间；盘掉线要先查盒子电源 |
| 适用场景 | 冷数据、原始 FASTQ 归档、`.sra`、旧 BAM | 不适合 Nextflow `work/`，不适合多任务并发的活跃分析 |

### 6.4 使用建议

- 重要数据存两份，且分在**不同**的 nas 盘上。
- 分析前先把数据复制到 `/Work_bio` 或 `/mnt/ex_8T_SSD` 再计算，不要在 nas 盘上直接跑。
- `/mnt/backup_nas/home-lhn-archive-20261125` 是账号 lhn 的备份，先问 Juan 再动。
- 在 `/mnt/nas/nasNN/gao/` 下建自己的目录，不动别人的。

### 6.5 未核实项

- 未跑 SMART：盘龄、通电时长、健康状态未知；是新盘还是旧盘未知。
- 各盘实际吞吐量未实测。转速：`sdh`（WD）已由 `hdparm -I` 实测为 7200；其余 15 块为厂商标称值，未逐块读取（用户要求标称即可）。
- `smartctl` 未安装（`sudo smartctl` 报 command not found），SMART 健康状态仍未读。
