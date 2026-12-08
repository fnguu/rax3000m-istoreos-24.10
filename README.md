# iStoreOS 24.10 for CMCC RAX3000M (NAND)

在 GitHub Actions 云端编译 iStoreOS 24.10（OpenWrt 24.10.x，内核 6.12），目标设备
`mediatek/filogic` → `cmcc_rax3000m`（NAND 版）。**保持 iStoreOS 默认配置**，
网络 / 无线 / 密码由你刷完后自己设置。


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



## 编译失败时

- 若是 `luci-app-store` 相关（store feed 拉取或依赖问题），把 `configs/rax3000m.config`
  里商店那两行去掉再跑一次，其余包不受影响。
- 若是 `make download` 失败，重跑 workflow 即可（已带三次重试）。
- 编译步骤带 `make -j1 V=s` 兜底，失败日志里能直接看到是哪个包。

<!-- trigger 2026-12-09 01:56:18 -->
