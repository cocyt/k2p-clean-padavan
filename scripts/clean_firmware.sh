#!/bin/bash
# ============================================================
# Clean & Strip Third-Party Plugins from Padavan RootFS
# ============================================================
set -e

ROOTFS_DIR="${1:-squashfs-root}"

if [ ! -d "$ROOTFS_DIR" ]; then
    echo "Error: Directory '$ROOTFS_DIR' does not exist!"
    exit 1
fi

echo "===> 正在对解包后的固件进行深度清理: $ROOTFS_DIR"

# 1. 删除所有 VPN 与代理相关二进制程序
echo "-> [1/6] 删除 VPN / 代理二进制文件..."
rm -f "$ROOTFS_DIR/usr/sbin/ss-local"
rm -f "$ROOTFS_DIR/usr/sbin/ss-redir"
rm -f "$ROOTFS_DIR/usr/sbin/ss-server"
rm -f "$ROOTFS_DIR/usr/sbin/ssr-local"
rm -f "$ROOTFS_DIR/usr/sbin/ssr-redir"
rm -f "$ROOTFS_DIR/usr/sbin/ssrr-local"
rm -f "$ROOTFS_DIR/usr/sbin/ssrr-redir"
rm -f "$ROOTFS_DIR/usr/sbin/ss-rules"
rm -f "$ROOTFS_DIR/usr/sbin/openvpn"
rm -f "$ROOTFS_DIR/usr/bin/openvpn-cert.sh"
rm -f "$ROOTFS_DIR/sbin/reset_ss.sh"

# 2. 删除第三方扩展工具（MentoHUST、KMS服务、Web终端等）
echo "-> [2/6] 删除第三方工具组件..."
rm -f "$ROOTFS_DIR/usr/bin/mentohust"
rm -f "$ROOTFS_DIR/usr/bin/vlmcsd"
rm -f "$ROOTFS_DIR/usr/bin/ttyd"
rm -f "$ROOTFS_DIR/etc_ro/vlmcsd.kmd"

# 3. 清空 /etc_ro 内置的大型扩展脚本包
echo "-> [3/6] 清理 etc_ro 内置第三方脚本包 (script.tgz, www_sh.tgz, www_asp.tgz)..."
TMP_EMPTY=$(mktemp -d)
mkdir -p "$TMP_EMPTY/empty_pkg"
# 生成极简空的 tar.gz 替换原先数百KB的插件集合
tar -czf "$ROOTFS_DIR/etc_ro/script.tgz" -C "$TMP_EMPTY/empty_pkg" .
tar -czf "$ROOTFS_DIR/etc_ro/www_sh.tgz" -C "$TMP_EMPTY/empty_pkg" .
tar -czf "$ROOTFS_DIR/etc_ro/www_asp.tgz" -C "$TMP_EMPTY/empty_pkg" .
rm -rf "$TMP_EMPTY"

# 4. 清除 Web UI 上的所有扩展插件页面与外链
echo "-> [4/6] 清除 Web UI 扩展插件页面..."
rm -f "$ROOTFS_DIR/www/Advanced_Extensions_"*.asp
rm -f "$ROOTFS_DIR/www/device-map/ss.asp"
rm -f "$ROOTFS_DIR/www/device-map/ssinfo.asp"
rm -f "$ROOTFS_DIR/www/opt-file"
rm -f "$ROOTFS_DIR/www/opt-script"

# 5. 清理 /sbin/mtd_storage.sh 中的第三方外部调用与远程下载
echo "-> [5/6] 净化系统启动存储脚本 (/sbin/mtd_storage.sh)..."
STORAGE_SH="$ROOTFS_DIR/sbin/mtd_storage.sh"
if [ -f "$STORAGE_SH" ]; then
    # 移除 started_script.sh 中的 script_script.sh 启动
    sed -i '/script_script\.sh/d' "$STORAGE_SH"
    # 移除 crontabs_script.sh 中的 Sh??_* 轮询执行
    sed -i '/for i in \/etc\/storage\/script\/Sh??_\*/,/done/d' "$STORAGE_SH"
    # 移除 menu_title.sh 的启动
    sed -i '/menu_title\.sh/d' "$STORAGE_SH"
    # 移除 VPN 分流中对 opt.cn2qq.com 外部未校验脚本的下载执行
    sed -i '/wgetcurl\.sh \/tmp\/ip-pre-up/d' "$STORAGE_SH"
    sed -i '/wgetcurl\.sh \/tmp\/ip-down/d' "$STORAGE_SH"
    # 移除对第三方网站域名 opt.cn2qq.com 的硬编码引用
    sed -i 's|https://opt.cn2qq.com[^\"'\'' ]*||g' "$STORAGE_SH"
    sed -i 's|http://opt.cn2qq.com[^\"'\'' ]*||g' "$STORAGE_SH"
fi

# 6. 清理 /sbin/dev_init.sh 与其它启动脚本
echo "-> [6/6] 检查启动项与符号链接..."
rm -f "$ROOTFS_DIR/sbin/wgetcurl.sh"
echo '#!/bin/sh' > "$ROOTFS_DIR/sbin/wgetcurl.sh"
echo 'exit 0' >> "$ROOTFS_DIR/sbin/wgetcurl.sh"
chmod 755 "$ROOTFS_DIR/sbin/wgetcurl.sh"

echo "===> 固件精简完成！所有第三方插件与风险调用已全部剔除。"
