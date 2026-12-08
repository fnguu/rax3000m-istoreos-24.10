#!/bin/bash
# 构建前调整 feeds（在 openwrt 源码根目录执行）
set -euo pipefail

# iStoreOS 官方把 iStore 商店 feed 注释掉了，这里放开，否则编出来的固件没有商店
sed -i 's|^# *istore src-git store|src-git store|' feeds.conf.default
if ! grep -q '^src-git store' feeds.conf.default; then
    echo 'src-git store https://github.com/linkease/istore.git;main' >> feeds.conf.default
fi

# 保证 luci 中文包可用（jjm2473 的 luci fork 已包含，这里只做显式声明）
grep -q '^src-git luci' feeds.conf.default || \
    echo 'src-git luci https://github.com/jjm2473/luci.git;istoreos-24.10' >> feeds.conf.default

echo "feeds.conf.default 调整完成"
