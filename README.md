<div align="center">

# 🚀 AutoBuild-OpenWrt

**基于 GitHub Actions (`Ubuntu 24.04 LTS`) 全自动编译 OpenWrt / ImmortalWrt 路由器固件**  
集成最新 **OpenClash (Meta 内核)**、**自动更新版本对比日志**、**Runner 环境清理**与 **美化 Release 发布**

[![GitHub Stars](https://img.shields.io/github/stars/xkgg/AutoBuild-OpenWrt?style=flat-square&logo=github&label=Stars)](https://github.com/xkgg/AutoBuild-OpenWrt/stargazers)
[![GitHub Forks](https://img.shields.io/github/forks/xkgg/AutoBuild-OpenWrt?style=flat-square&logo=github&label=Forks)](https://github.com/xkgg/AutoBuild-OpenWrt/network/members)
[![Latest Release](https://img.shields.io/github/v/release/xkgg/AutoBuild-OpenWrt?style=flat-square&logo=github&label=Latest%20Release&color=2EA44F)](https://github.com/xkgg/AutoBuild-OpenWrt/releases)
[![Redmi AX6000](https://img.shields.io/github/actions/workflow/status/xkgg/AutoBuild-OpenWrt/Redmi-AX6000.yml?branch=master&label=Redmi%20AX6000&style=flat-square&logo=githubactions)](https://github.com/xkgg/AutoBuild-OpenWrt/actions/workflows/Redmi-AX6000.yml)
[![CMCC RAX3000M](https://img.shields.io/github/actions/workflow/status/xkgg/AutoBuild-OpenWrt/Build_OP_RAX3000M.yml?branch=master&label=CMCC%20RAX3000M&style=flat-square&logo=githubactions)](https://github.com/xkgg/AutoBuild-OpenWrt/actions/workflows/Build_OP_RAX3000M.yml)

[![Ubuntu 24.04](https://img.shields.io/badge/Ubuntu-24.04%20LTS-E95420?style=flat-square&logo=ubuntu&logoColor=white)](https://releases.ubuntu.com/24.04/)
[![ImmortalWrt](https://img.shields.io/badge/ImmortalWrt-v25.12.2-0078D7?style=flat-square&logo=openwrt&logoColor=white)](https://github.com/immortalwrt/immortalwrt)
[![OpenWrt](https://img.shields.io/badge/OpenWrt-v25.12.6-00B5E2?style=flat-square&logo=openwrt&logoColor=white)](https://github.com/openwrt/openwrt)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg?style=flat-square)](./LICENSE)

[📦 下载最新固件](https://github.com/xkgg/AutoBuild-OpenWrt/releases) · [⚙️ 查看构建记录](https://github.com/xkgg/AutoBuild-OpenWrt/actions) · [🔧 Redmi AX6000 配置](redmi_ac2100.config) · [🔧 RAX3000M 配置](rax3000openwrt.config)

</div>

---

> [!NOTE]
> 主力维护机型 **Redmi AX6000** 与 **CMCC RAX3000M** 均于每日 **北京时间 `12:00`**（UTC `04:00`）自动编译，同时支持手动触发与远程 SSH (`tmate`) 调试；仓库自动保留最近 **3 个** Releases 与构建记录，保持轻量整洁。

## 📱 支持设备与默认配置

| 项目 | Xiaomi Redmi AX6000 | CMCC RAX3000M (中国移动) |
| :--- | :--- | :--- |
| **芯片平台** | `mediatek/filogic` | `mediatek/filogic` |
| **固件定位** | 自用精简版 | 全功能增强版 |
| **源码分支** | [ImmortalWrt](https://github.com/immortalwrt/immortalwrt) `v25.12.2` | [OpenWrt](https://github.com/openwrt/openwrt) `v25.12.6` |
| **工作流文件** | [Redmi-AX6000.yml](.github/workflows/Redmi-AX6000.yml) | [Build_OP_RAX3000M.yml](.github/workflows/Build_OP_RAX3000M.yml) |
| **配置文件** | [redmi_ac2100.config](redmi_ac2100.config) | [rax3000openwrt.config](rax3000openwrt.config) |
| **定制脚本** | [customize.sh](customize.sh) | [rax3000m/customize.sh](rax3000m/customize.sh) |
| **后台地址** | `http://192.168.31.1` | `http://192.168.10.1` |
| **默认账号 / 密码** | `root` / `空` 或 `password` | `root` / `空` 或 `password` |
| **默认 Wi-Fi SSID** | `Redmi_5A21` | `OpenWrt`（动态同步上游 `mac80211.uc`） |
| **默认主题** | Argon (`luci-theme-argon`) | Argon (`luci-theme-argon`) |

<details>
<summary><b>📂 其他备用 / 调试工作流（仅手动触发）</b></summary>

| 工作流 | 配置文件 | 说明 |
| :--- | :--- | :--- |
| [Build_OP_Nanopi_R4S.yml](.github/workflows/Build_OP_Nanopi_R4S.yml) | [Nanopi_R4S.config](Nanopi_R4S.config) | NanoPi R4S 历史编译配置 |
| [Build_OP_Newifi_D2.yml](.github/workflows/Build_OP_Newifi_D2.yml) | — | Newifi D2 历史编译配置 |
| [Build_OP_rk3568.yml](.github/workflows/Build_OP_rk3568.yml) | [rk3568.config](rk3568.config) | RK3568 历史编译配置 |
| [Build_OP_x86_64.yml](.github/workflows/Build_OP_x86_64.yml) | [x86_64.config](x86_64.config) | x86_64 历史编译配置 |
| [手动触发调试ssh.yml](.github/workflows/手动触发调试ssh.yml) | — | 独立的 Ubuntu 24.04 + `tmate` SSH 调试环境（60 分钟超时） |

</details>

---

## ✨ 核心特性与最新优化

- **🎨 美化 Release 页面与自动更新日志**
  - 发布页面自动生成状态徽章、固件基础信息表、核心插件版本汇总表及固件产物 `SHA256` 校验折叠表。
  - 通过 GitHub API 自动对比上一版同机型 Release 的 `.manifest` 清单，输出 **➕ 新增 / ➖ 移除 / ⬆️ 更新** 详细变更，并将 `kmod-*` 内核模块与 `luci-i18n-*` 语言包变更折叠收纳，避免主日志刷屏。
- **🔄 组件动态追踪与上游同步（RAX3000M）**
  - **FRP 自动升级最新版**：编译时自动获取 `fatedier/frp` 最新 Release 版本与校验值，同步拉取 `openwrt/packages (master)` 的 `net/frp/files` 及 `openwrt/luci (master)` 的 `luci-app-frpc` / `luci-app-frps`，配合适配新版 TOML UCI 写法的 [patches/frpc.config](patches/frpc.config) 开箱即用。
  - **无线脚本上游同步**：[rax3000m/customize.sh](rax3000m/customize.sh) 在构建时自动从 ImmortalWrt `openwrt-24.10` 拉取最新 `mac80211.uc` 并校验完整性，保障默认开启 Wi-Fi 与国家码 `CN` 设置。
- **🛡️ OpenClash 内核与规则下载容灾**
  - 自动清理 feeds 中同名冲突的旧版 `luci-app-openclash`，统一接入官方 `dev` 分支，并通过 [Plugins-ax6000.sh](patches/Plugins-ax6000.sh) / [Plugins.sh](patches/Plugins.sh) 预置 `Clash Meta` 内核及 `Country.mmdb` / `GeoSite.dat` / `GeoIP.dat`。
  - 内核下载支持 **3 次指数退避重试** 与 `tar -tzf` 压缩包完整性校验，网络抖动时安全跳过而不中断主固件编译。
- **⚡ Ubuntu 24.04 深度瘦身与编译加速**
  - 使用专属 [depends-ubuntu-2404](depends-ubuntu-2404) 与 [install-deps-ubuntu-2404.sh](install-deps-ubuntu-2404.sh) 安装现代依赖，剔除已废弃的旧系统包。
  - 清理 Dotnet / Android SDK / GHC / Docker 等预装套件，保护 Ubuntu 24.04 `ubuntu.sources` deb822 源；RAX3000M 直接使用清理后的根分区编译，避免磁盘合并 Action 在部分 Runner 上误占用根分区空间。
- **🧰 排障友好与自动仓库维护**
  - 无论构建成功或失败，均自动上传 `openwrt-build-logs` 供定位报错；内置 `SSH_ACTION` 支持运行中开启 `tmate` 实时调试 `make menuconfig`。
  - 编译完成后自动清理旧版 Workflow Runs 与历史 Releases（保留最新 3 个）。

---

## 🧩 内置插件对比

| 功能分类 | 组件 / 插件 | Redmi AX6000 | CMCC RAX3000M |
| :--- | :--- | :---: | :---: |
| **科学代理** | **OpenClash**（`dev` + Meta 内核 + Geo 数据） | ✅ | ✅ |
| **内网穿透** | **FRPC / FRPS**（自动更新最新版 + TOML 新版 UI） | 仅 `frpc` | ✅ `frpc` + `frps` |
| **端口转发** | **Lucky**（DDNS / 反代 / 证书 / STUN） | ❌ | ✅ |
| **内网穿透** | **DDNSTO**（支持手动触发自动写入配置） | ❌ | ✅ |
| **网盘 / 存储** | **OpenList**（原 Alist 替代） | ❌ | ✅ |
| **私有云 / 共享** | **易有云 LinkEase** / **Samba4** | ❌ | ✅ |
| **应用商店** | **iStore 商店** + **QuickStart** 引导 | ❌ | ✅ |
| **网络工具** | **LAN-Wake**（网络唤醒）/ **UPnP** / **TTYD 终端** | ✅ | ✅ |
| **主题界面** | **Argon 主题** (`luci-theme-argon` + 配置插件) | ✅ | ✅ |

---

## 🚀 快速开始

### 1. 准备工作
1. 点击右上角 **Fork** 将本仓库派生到你的 GitHub 账号下。
2. 打开你仓库的 **Settings** -> **Actions** -> **General** -> **Workflow permissions**，勾选 **Read and write permissions** 并保存（用于发布 Releases 和自动清理旧版本）。

### 2. 手动触发编译
1. 进入仓库顶部的 **Actions** 页面，在左侧选择 `Build_Redmi_AX6000` 或 `Build_RAX3000M`。
2. 点击右侧 **Run workflow**，按需勾选输入参数：

| 参数名 | 适用工作流 | 默认值 | 说明 |
| :--- | :--- | :---: | :--- |
| `frpc_set` | RAX3000M | `默认` | 选择 FRPC 配置：`默认` 使用 [patches/frpc.config](patches/frpc.config)，`wmk` 使用 [patches/wmk.config](patches/wmk.config) |
| `SSH_ACTION` | Redmi AX6000 / RAX3000M | `false` | 开启后在依赖与配置就绪阶段启动 `tmate` SSH 会话，支持 `make menuconfig` |
| `ddnsto_set` | RAX3000M | `false` | 启用后自动将 [rax3000m/ddnsto.config](rax3000m/ddnsto.config) 注入固件 |

3. 点击 **Run workflow** 启动全自动编译。

### 3. 获取与刷写固件
* **Releases 页面**：编译完成后在 [Releases](https://github.com/xkgg/AutoBuild-OpenWrt/releases) 下载对应固件、`.manifest` 及配置文件；页面底部的折叠栏附带所有产物的 **SHA256 校验值**。
* **Artifacts 产物**：单次运行页底部可下载临时固件包（`OpenWrt` / `OpenWrt_固件`）与编译日志（`openwrt-build-logs`）。

> [!TIP]
> **刷机前提醒**：请先核对文件名的 **SHA256 校验值** 与固件类型后缀（如首次刷机选用 `factory` / 对应 U-Boot 分区镜像，已有 OpenWrt 后台升级选用 `sysupgrade`），并确认当前路由器的闪存/U-Boot 布局与固件匹配后再执行刷写。

---

## 🛠️ 自定义与目录说明

* **调整软件包选择**：修改对应的 `.config` 文件（[redmi_ac2100.config](redmi_ac2100.config) / [rax3000openwrt.config](rax3000openwrt.config)），也可在触发工作流时勾选 `SSH_ACTION` 在线调整后导出。
* **调整默认网络与系统参数**：编辑 [customize.sh](customize.sh)（Redmi AX6000）或 [rax3000m/customize.sh](rax3000m/customize.sh)（RAX3000M），可修改后台 IP、时区、DHCP 顺序分配、默认 Wi-Fi 名称等。
* **自定义插件与预置配置**：编辑 [patches/Plugins-ax6000.sh](patches/Plugins-ax6000.sh)、[patches/Plugins.sh](patches/Plugins.sh) 与 [patches/frpc.config](patches/frpc.config)。

<details>
<summary><b>📁 仓库目录结构一览</b></summary>

```text
AutoBuild-OpenWrt/
├── .github/workflows/
│   ├── Redmi-AX6000.yml            # Redmi AX6000 主力自动编译工作流 (ImmortalWrt v25.12.2)
│   ├── Build_OP_RAX3000M.yml       # CMCC RAX3000M 主力自动编译工作流 (OpenWrt v25.12.6)
│   ├── 手动触发调试ssh.yml           # Ubuntu 24.04 独立 tmate SSH 调试工作流
│   └── Build_OP_*.yml              # R4S / Newifi D2 / RK3568 / x86_64 备用工作流
├── patches/
│   ├── Plugins-ax6000.sh           # Redmi AX6000 插件与 OpenClash Meta 内核处理脚本
│   ├── Plugins.sh                  # RAX3000M 插件、OpenClash 与预置配置脚本
│   ├── frpc.config                 # RAX3000M 新版 TOML 格式 frpc 默认 UCI 配置
│   ├── wmk.config                  # RAX3000M 可选 frpc UCI 配置
│   ├── frpc.config2                # Redmi AX6000 frpc 默认 UCI 配置
│   └── upnpd.config-*              # UPnP 默认端口映射配置
├── rax3000m/
│   ├── customize.sh                # RAX3000M 个性化定制脚本 (IP / 时区 / 上游 mac80211.uc)
│   └── ddnsto.config               # RAX3000M 可选 DDNSTO 预置配置
├── customize.sh                    # Redmi AX6000 个性化定制脚本 (IP / Wi-Fi / DHCP)
├── depends-ubuntu-2404             # Ubuntu 24.04 编译依赖清单
├── install-deps-ubuntu-2404.sh     # 编译依赖安装脚本
├── clean-ubuntu-2404.sh            # Runner 环境清理脚本
├── redmi_ac2100.config             # Redmi AX6000 编译配置
├── rax3000openwrt.config           # CMCC RAX3000M 编译配置
└── LICENSE                         # MIT 开源许可证
```

</details>

---

## 🤝 致谢

* [OpenWrt](https://github.com/openwrt/openwrt) & [ImmortalWrt](https://github.com/immortalwrt/immortalwrt)
* [eSirPlayground/AutoBuild-OpenWrt](https://github.com/esirplayground/AutoBuild-OpenWrt) & [P3TERX/Actions-OpenWrt](https://github.com/P3TERX/Actions-OpenWrt)
* [vernesong/OpenClash](https://github.com/vernesong/OpenClash) & [fatedier/frp](https://github.com/fatedier/frp)
* [linkease/istore](https://github.com/linkease/istore) & [kenzok8/openwrt-packages](https://github.com/kenzok8/openwrt-packages)
* [mxschmitt/action-tmate](https://github.com/mxschmitt/action-tmate) · [easimon/maximize-build-space](https://github.com/easimon/maximize-build-space) · [softprops/action-gh-release](https://github.com/softprops/action-gh-release)

---

## 📄 开源许可证

本项目基于 [MIT 许可证](LICENSE) 协议发布。
