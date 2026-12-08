# iStoreOS 24.10 for CMCC RAX3000M (NAND)

在 GitHub Actions 云端编译 iStoreOS 24.10（OpenWrt 24.10.x，内核 6.12），目标设备
`mediatek/filogic` → `cmcc_rax3000m`（NAND 版）。**保持 iStoreOS 默认配置**，
网络 / 无线 / 密码由你刷完后自己设置。

## 为什么需要自己编

- iStoreOS 官方只发布 x86 / rockchip / 树莓派 / armsr 机型，**没有 mt7981 路由器固件**，
  官方 ImageBuilder 目录里也没有 mediatek。
- 但官方源码 `istoreos-24.10` 分支里**已经包含** `cmcc_rax3000m` 设备定义，
  所以自己编就能得到官方 iStoreOS 24.10 体系（可用软件源 + iStore 商店）。

## 产物

- `istoreos-mediatek-filogic-cmcc_rax3000m-squashfs-sysupgrade.itb`（约 100MB，刷机用）
- `...-initramfs-recovery.itb`（恢复用，可选）
- `.manifest` / `sha256sums.txt`（校验用）

## 固件里预编了什么

网络和无线是**纯净默认**，只是把装插件所需的东西提前编进去：

| 类别 | 内容 |
|---|---|
| 商店 / 界面 | iStore 商店（luci-app-store）、quickstart 首页、中文语言包、argon 主题 |
| 工具 | ttyd 终端、diskman 磁盘管理、curl、usbutils |
| U 盘 / extroot | kmod-usb3、usb-storage(-uas)、ext4 / vfat / exFAT / NTFS3、block-mount、e2fsprogs、f2fs-tools、blkid |
| 无线 | MT7981 驱动 + 固件（kmod-mt7915e、kmod-mt7981-firmware、mt7981-wo-firmware） |

## 使用方式

### 方式一：网页上传（不需要给我 token）

1. GitHub 新建仓库（Private 也可以），例如 `rax3000m-istoreos`。
2. 把本目录内容上传：直接上传 `istoreos-build.zip` 后解压，或逐个上传。
   注意 `.github/workflows/build.yml` 的目录结构必须保留。
3. **Actions** 标签 → 左侧 `Build iStoreOS 24.10 for RAX3000M` → **Run workflow**。
4. 约 2~3 小时后在 **Releases** 下载 `*.itb`。

### 方式二：由我代跑

提供一个 fine-grained token（仅该仓库的 Contents + Workflows 读写），
我创建仓库、推送、触发编译，并把固件下载到本地目录。

## 刷入

```sh
# 固件上传到 /tmp 后
sysupgrade -F -n /tmp/istoreos-mediatek-filogic-cmcc_rax3000m-squashfs-sysupgrade.itb
```

`-n` 不保留旧配置：从 21.02 跨到 24.10 必须全新刷（nftables、opkg 数据库都不兼容）。

若 sysupgrade 失败：用不死 U-Boot 的 web 恢复页刷 `initramfs-recovery.itb`，
在临时系统里再执行上面的命令。

## 刷完后的默认状态

- 管理地址 `http://192.168.100.1`
- iStoreOS 24.10 **没有默认密码**，首次登录/SSH 会要求设置密码
- Wi-Fi 默认开启，SSID 为 `OpenWrt`（首次登录后自行改）
- 软件源指向 `downloads.openwrt.org/releases/24.10.x`，opkg 可直接装包；商店也能正常拉插件

## 配哑 AP 时注意（给你自己配的提醒）

- 网桥 `br-lan` 里放 `eth0`（交换芯片 3 个千兆 LAN）和 `eth1`（2.5G PHY）；
  从网桥出来的网线插 **LAN1/2/3**，别插 2.5G 口，两个口也别同时插（二层环路）。
- 别用 LuCI 的「网络向导」改 lan，它会直接覆盖 `ipaddr`/`gateway` 且不做冲突检测
  （上次管理地址丢失就是它干的），一律手写 uci 或直接改 `/etc/config/network`。
- 哑 AP 要停 `dnsmasq`、`odhcpd`、`firewall`，并 `disable`，否则上级路由和本机会抢 DHCP。
- 内置 overlay 只有几十 MB，装插件前建议先用 U 盘做 extroot 扩容。

## 编译失败时

- 若是 `luci-app-store` 相关（store feed 拉取或依赖问题），把 `configs/rax3000m.config`
  里商店那两行去掉再跑一次，其余包不受影响。
- 若是 `make download` 失败，重跑 workflow 即可（已带三次重试）。
- 编译步骤带 `make -j1 V=s` 兜底，失败日志里能直接看到是哪个包。

<!-- trigger 2026-12-09 01:56:18 -->
