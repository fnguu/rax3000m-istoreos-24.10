#!/bin/bash
# 生成 defconfig 之前的收尾处理（在 openwrt 源码根目录执行）
set -euo pipefail

if [ -d files ]; then
    for f in files/etc/uci-defaults/* files/etc/rc.local files/usr/sbin/*; do
        if [ -f "$f" ]; then
            chmod 755 "$f"
        fi
    done
    echo "预置文件清单："
    find files -type f | sort
else
    echo "未提供预置文件，固件使用 iStoreOS 默认配置"
fi
