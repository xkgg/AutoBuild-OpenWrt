#!/bin/bash
#=================================================
# Description: DIY script
# Lisence: MIT
# Author: eSirPlayground
# Youtube Channel: https://goo.gl/fvkdwm 
#=================================================
#1. Modify default IP
sed -i 's/192.168.1.1/192.168.10.1/g' openwrt/package/base-files/files/bin/config_generate
#2. 修改 TZ 时区
echo "::notice ::设置openwrt默认时区为timezone=CST-8,时区区域名称为zonename=Asia/Shanghai"
CONFIG_GENERATE="openwrt/package/base-files/files/bin/config_generate"
sed -i \
    -e "s|set system.@system\[-1].timezone='GMT0'|set system.@system\[-1].timezone='CST-8'|g" \
    -e "s|set system.@system\[-1].zonename='UTC'|set system.@system\[-1].zonename='Asia/Shanghai'|" \
    "$CONFIG_GENERATE"
if ! grep -q "set system.@system\[-1].timezone='CST-8'" "$CONFIG_GENERATE" || ! grep -q "set system.@system\[-1].zonename='Asia/Shanghai'" "$CONFIG_GENERATE"; then
    echo "::error ::时区修改失败，请检查上游 config_generate 内容"
    exit 1
fi

#3. 修改顺序分配IP地址
sed -i '15a option sequential_ip	1' openwrt/package/network/services/dnsmasq/files/dhcp.conf
sed -i 's/option start 	100/option start 	2/g' openwrt/package/network/services/dnsmasq/files/dhcp.conf
sed -i 's/option limit	150/option limit	255/g' openwrt/package/network/services/dnsmasq/files/dhcp.conf
sed -i 's/option leasetime	12h/option leasetime	7d/g' openwrt/package/network/services/dnsmasq/files/dhcp.conf


#4. Clear the login password
#sed -i 's/$1$V4UetPzk$CYXluq4wUazHjmCDBCqXF.//g' openwrt/package/base-files/files/etc/shadows

#5. Replace with JerryKuKu’s Argon
#rm openwrt/package/lean/luci-theme-argon -rf


#6. Argon 登录页壁纸来源改为 bing 每日壁纸
ARGON_CONFIG="openwrt/package/kenzo/luci-theme-argon/root/etc/config/argon"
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


#7. 从 ImmortalWrt v25.12.2 拉取 mac80211.uc 并修改 WiFi 名称
MAC80211_PATH="openwrt/package/network/config/wifi-scripts/files/lib/wifi/mac80211.uc"
MAC80211_URL="https://raw.githubusercontent.com/immortalwrt/immortalwrt/v25.12.2/package/network/config/wifi-scripts/files/lib/wifi/mac80211.uc"
mkdir -p "$(dirname "$MAC80211_PATH")"
if curl -fsSL --retry 3 --retry-delay 5 "$MAC80211_URL" -o "${MAC80211_PATH}.tmp" && [ -s "${MAC80211_PATH}.tmp" ] && grep -q "wifi-device" "${MAC80211_PATH}.tmp"; then
    mv -f "${MAC80211_PATH}.tmp" "$MAC80211_PATH"
    chmod 0755 "$MAC80211_PATH"
    sed -i "s#^\(\s*\)set \\\${si}.ssid=.*#\1set \${si}.ssid='\${defaults?.ssid || (band_name == \"5g\" ? \"OpenWrt-5G\" : \"OpenWrt\")}'#" "$MAC80211_PATH"
    if ! grep -q 'OpenWrt-5G' "$MAC80211_PATH"; then
        echo "::error ::SSID 修改失败，请检查上游文件内容"
        exit 1
    fi
    echo "::notice ::已从 ImmortalWrt v25.12.2 更新 mac80211.uc 并设置默认 SSID 为 2.4G:OpenWrt 5G:OpenWrt-5G"
else
    rm -f "${MAC80211_PATH}.tmp"
    echo "::error ::下载 ImmortalWrt v25.12.2 mac80211.uc 失败"
    exit 1
fi

#8. 修复rust报错
MAKEFILE_PATH="openwrt/feeds/packages/lang/rust/Makefile"
[ -f "$MAKEFILE_PATH" ] && sed -i 's|	--set=llvm.download-ci-llvm=true |	--set=llvm.download-ci-llvm=false |g' "$MAKEFILE_PATH"


#9. Lucky 默认开机不启动
LUCKY_UCI="openwrt/package/kenzo/lucky/files/luckyuci"
if [ ! -f "$LUCKY_UCI" ]; then
    echo "::error ::未找到 $LUCKY_UCI"
    exit 1
fi
sed -i "s|^\(\s*\)option enabled '1'|\1option enabled '0'|" "$LUCKY_UCI"
if ! grep -q "option enabled '0'" "$LUCKY_UCI"; then
    echo "::error ::Lucky enabled 修改失败，请检查上游文件内容"
    exit 1
fi
echo "::notice ::已设置 Lucky 默认开机不启动"


#10. 开机无线自检兜底（mt7981 固件加载晚，netifd 首启竞争失败时自动拉起无线）
RC_LOCAL="openwrt/package/base-files/files/etc/rc.local"
if [ ! -f "$RC_LOCAL" ]; then
    echo "::error ::未找到 $RC_LOCAL"
    exit 1
fi
if ! grep -q 'wifi-boot-guard' "$RC_LOCAL"; then
    sed -i '/^exit 0/i\
# wifi-boot-guard: mt7981 firmware loads late; raise radios if boot bring-up failed\
sleep 10\
[ -z "$(iwinfo 2>/dev/null)" ] && wifi up' "$RC_LOCAL"
fi
if ! grep -q 'wifi-boot-guard' "$RC_LOCAL"; then
    echo "::error ::rc.local 无线兜底写入失败"
    exit 1
fi
echo "::notice ::已添加开机无线自检兜底"


#11. LAN-Wake rpcd 插件补执行权限
# 上游 postinst 的 chmod 被 IPKG_INSTROOT 守卫跳过（仅设备上 opkg 安装时执行），
# 编译进镜像时文件保持 644，rpcd 无法执行导致 lan-wake 对象不注册。
LANWAKE_DIR="openwrt/package/lan-wake/root"
if [ ! -f "$LANWAKE_DIR/usr/libexec/rpcd/lan-wake" ]; then
    echo "::error ::未找到 $LANWAKE_DIR/usr/libexec/rpcd/lan-wake"
    exit 1
fi
chmod 755 "$LANWAKE_DIR/usr/libexec/rpcd/lan-wake" \
          "$LANWAKE_DIR/usr/libexec/lan-wake-update-mac-vendors.sh" \
          "$LANWAKE_DIR/etc/uci-defaults/90_luci-app-lan-wake"
for f in usr/libexec/rpcd/lan-wake usr/libexec/lan-wake-update-mac-vendors.sh; do
    [ -x "$LANWAKE_DIR/$f" ] || { echo "::error ::LAN-Wake 文件权限修改失败: $f"; exit 1; }
done
echo "::notice ::已为 LAN-Wake 插件补齐执行权限"


#12. Lucky 运行时配置文件权限修复
# procd 拉起的进程不继承 init 脚本的 umask 077，Lucky 创建的配置文件为全局可写 666，
# luci-app-lucky 的安全校验会拒绝读取（Cannot safely read base configuration）。
# 将启动命令包一层 umask 077，使运行时创建的文件为 600。
LUCKY_INIT="openwrt/package/kenzo/lucky/files/lucky.init"
if [ ! -f "$LUCKY_INIT" ]; then
    echo "::error ::未找到 $LUCKY_INIT"
    exit 1
fi
sed -i "s|procd_set_param command \"\$PROG\" -cd \"\$config_dir\"|procd_set_param command /bin/sh -c \"umask 077; exec \$PROG -cd '\$config_dir'\"|" "$LUCKY_INIT"
if ! grep -q 'umask 077; exec' "$LUCKY_INIT"; then
    echo "::error ::Lucky init umask 修改失败，请检查上游文件内容"
    exit 1
fi
echo "::notice ::已修复 Lucky 运行时配置文件权限（umask 077）"


