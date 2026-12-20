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
- 盘型号：sdb/sdc 为 ST10000VN0008（机械，ROTA=1）；sdd/sde/sdq 为 ST10000VN0004（机械，USB）。

## 5. 查看命令

```bash
df -h | grep -E 'nas|backup_nas'          # 容量（nas 盘能直接用 df 看到）
findmnt -D /mnt/nas/nas01                 # 挂载来源与文件系统
lsblk -d -o NAME,SIZE,MODEL,TRAN,SERIAL   # 型号/接口/序列号
lsusb -t                                  # USB 拓扑（hub 级联）
sudo zgrep -h sudo /var/log/auth.log*     # 谁做了什么（需读 adm 组日志）
```

关于 `df -h`：nas 盘**可以**用 `df -h` 看到，会和系统盘、`/Work_bio` 混在一长串里，故需加 `grep`。一开始我在 `findmnt -no SOURCE,FSTYPE` 上没得到输出，是参数用法问题，不是看不到挂载。
