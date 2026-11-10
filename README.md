# 斐讯 K2P 纯净版 Padavan 固件在线云编译 (GitHub Actions)

本仓库提供针对 **斐讯 (Phicomm) K2P** 路由器的纯净版 Padavan（老毛子）固件云端自动编译脚本。

## 🌟 核心特性说明

相比于第三方论坛常见的集成版固件，此编译配置执行了**深度精简与安全纯净化**：

1. **彻底移除所有 VPN / 代理组件**：
   - 禁用 Shadowsocks, V2Ray, Xray, Trojan, Clash, OpenVPN, WireGuard, SS-Server 等。
2. **彻底移除所有去广告过滤插件**：
   - 禁用 Adbyby, Koolproxy, AdGuardHome 等（避免 HTTPS 证书拦截与 CPU 负载消耗）。
3. **彻底清除第三方内网穿透与脚本下载源**：
   - 禁用 FRP, ZeroTier, DDNSTO, SmartDNS, KMS, MentoHUST 等。
   - 不包含任何外部动态脚本拉取（完全摒弃 `opt.cn2qq.com` 等第三方服务器依赖）。
4. **保留原生硬件加速与高速转发**：
   - 保留 MediaTek MT7621 硬件 NAT 加速 (`HWNAT`) 与 Qualcomm Shortcut-FE (`SFE`) 快捷转发。
   - 保留 2.4G / 5G 双频高速无线驱动（MT7615）。
   - 保留完整的 IPv6 原生支持与 HTTPS 管理。

---

## 🚀 如何在你的 GitHub 上触发在线编译

1. 在 GitHub 上新建一个仓库（例如命名为 `k2p-padavan-clean-build`）。
2. 将本工程的所有文件推送（Push）到该仓库的 `main` 分支。
3. 进入你的 GitHub 仓库页面，点击上方的 **Actions** 选项卡。
4. 如果提示需要启用工作流，点击 **I understand my workflows, go ahead and enable them**。
5. 在左侧选择 **Build Clean Padavan for K2P** 工作流，点击右侧的 **Run workflow** -> **Run workflow** 按钮启动云端构建。
6. 构建过程约持续 **15 ~ 25 分钟**。编译完成后，在当次运行记录下方的 **Artifacts** 区域即可直接下载打包好的 `K2P_Clean_Pure_Padavan.zip`（内含 `.trx` 固件与 MD5/SHA256 校验文件）。
