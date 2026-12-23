#!/bin/bash
#=================================================
# Description: DIY script
# Lisence: MIT
# Author: eSirPlayground
# Youtube Channel: https://goo.gl/fvkdwm 
#=================================================
#1. Modify default IP
sed -i 's/192.168.1.1/192.168.31.1/g' openwrt/package/base-files/files/bin/config_generate

#2. Clear the login password
#sed -i 's/$1$V4UetPzk$CYXluq4wUazHjmCDBCqXF.//g' openwrt/package/base-files/files/etc/shadows

#3. Replace with JerryKuKu’s Argon
#rm openwrt/package/lean/luci-theme-argon -rf
#4. 修改wifi名字
sed -i "s#ssid='[^']*'#ssid='Redmi_5A21'#g" openwrt/package/network/config/wifi-scripts/files/lib/wifi/mac80211.uc

#5. 修改顺序分配IP地址
sed -i '15a option sequential_ip	1' openwrt/package/network/services/dnsmasq/files/dhcp.conf
sed -i 's/option start 	100/option start 	2/g' openwrt/package/network/services/dnsmasq/files/dhcp.conf
sed -i 's/option limit	150/option limit	255/g' openwrt/package/network/services/dnsmasq/files/dhcp.conf
sed -i 's/option leasetime	12h/option leasetime	7d/g' openwrt/package/network/services/dnsmasq/files/dhcp.conf

#8. 修复rust报错
MAKEFILE_PATH="openwrt/feeds/packages/lang/rust/Makefile"
[ -f "$MAKEFILE_PATH" ] && sed -i 's|	--set=llvm.download-ci-llvm=true |	--set=llvm.download-ci-llvm=false |g' "$MAKEFILE_PATH"

#9. Argon v3.x 登录页壁纸来源改为 bing 每日壁纸（新版默认 none，需显式开启）
ARGON_CONFIG="openwrt/package/luci-theme-argon/root/etc/config/argon"
if [ ! -f "$ARGON_CONFIG" ]; then
    echo "::error ::未找到 $ARGON_CONFIG"
    exit 1
fi
sed -i "s|^\(\s*\)option online_wallpaper 'none'|\1# 壁纸来源 bing\n\1option online_wallpaper 'bing'|" "$ARGON_CONFIG"
if ! grep -q "option online_wallpaper 'bing'" "$ARGON_CONFIG"; then
    echo "::error ::Argon online_wallpaper 修改失败，请检查上游文件内容"
    exit 1
fi
echo "::notice ::已将 Argon 登录页壁纸来源设置为 bing"
