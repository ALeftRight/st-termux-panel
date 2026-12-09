# 🚀 SillyTavern Termux 极客管理面板

<div align="center">

![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Termux-brightgreen?style=for-the-badge&logo=android)
![Language](https://img.shields.io/badge/Language-Bash-blue?style=for-the-badge&logo=gnubash)
![License](https://img.shields.io/badge/License-MIT-orange?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Actively%20Maintained-success?style=for-the-badge)

**打破设备边界，将你的手机化作专属 AI 母舰。**
基于 Termux 的一键式 SillyTavern (酒馆) 管理面板。告别繁琐命令，用极致纯粹的终端交互，掌控一切。

</div>

---

## ✨ 核心特性 (Features)

*   🛠 **全自动环境部署**：一键补齐 Node.js、Git 等所有底层依赖，小白也能轻松上手。
*   🚦 **状态实时监控**：酒馆运行状态、局域网访问、自动拉起浏览器，一目了然。
*   ⚡ **毫秒级启停控制**：支持前台/后台双模式启动，一键强杀重启，拒绝卡顿。
*   🌐 **双网环境无缝切换**：内置“海外默认”与“国内加速”双通道（清华源 + 淘宝 NPM + GitHub 代理），一键解决网络玄学。
*   ⚙️ **配置精细化管理**：无需手动翻阅 `config.yaml`，数字键即可切换局域网白名单、浏览器自启。
*   ☁️ **云端数据同步**：集成 Git 云备份，角色卡、聊天记录、密钥一键推送，跨设备“满血复活”。
*   🔍 **健康诊断系统**：底层依赖自检、版本落后提示，随时保持酒馆处于最新状态。
*   🔄 **自我进化 (OTA)**：面板自带自更新模块，随时拉取最新代码并瞬间热重启。

---

## ⚡ 极速前置准备

> **⚠️ 警告：请勿从 Google Play 商店安装 Termux！** 那个版本已废弃，包管理器将彻底失效。
> 请前往 [F-Droid](https://f-droid.org/packages/com.termux/) 或 [Termux GitHub Releases](https://github.com/termux/termux-app/releases) 下载最新版本。

### 第一步：初始化底层环境

打开 Termux，赋予它灵魂（更新基础包并安装 Git）：

```bash
# 更新软件源并升级所有包
pkg update && pkg upgrade -y

# 注入核心引擎（Git）
pkg install git -y
```

---

## 🚀 注入面板并启动

复制以下命令，将面板克隆到你的设备并点火：

```bash
# 克隆项目
cd ~
git clone https://github.com/ALeftRight/st-termux-panel.git

# 进入引擎控制室
cd st-termux-panel

# 赋予执行权限
chmod +x st-panel.sh

# 🔥 启动面板
./st-panel.sh
```

---

## ⚡ 极客快捷指令 (强烈推荐)

每次都敲路径太没效率。执行以下命令，为你的终端注入灵魂别名：

```bash
echo "alias stp='~/st-termux-panel/st-panel.sh'" >> ~/.bashrc
source ~/.bashrc
```
**从此，无论你在哪个目录下，输入 `stp` 即可瞬间唤醒面板。**

---

## 🕹 模块化实战指南 (Usage)

面板主菜单为纯数字交互，输入对应数字即可执行降维打击。

### 🏗 核心部署 (选项 1 & 2)
*   **按 `9`** 先切换网络环境（国内用户选 `2`，海外选 `1`）。
*   **按 `1`** 注入环境依赖（含 `termux-api`，用于后续自动拉起浏览器）。
*   **按 `2`** 一键拉取 SillyTavern 本体并自动执行 `npm install`。*(面板已内置 `better-sqlite3` 编译兼容处理)*。

### 🎮 日常控制 (选项 3 - 5)
*   **按 `3`** 启动酒馆。强烈建议选择 `2) 后台启动`。启动后浏览器访问 `http://127.0.0.1:8000`。
*   **按 `4 / 5`** 瞬间停止或重启进程，无需去杀后台找 Node.js。

### ⚙️ 配置掌控 (选项 8)
*   按 `8` 进入配置中心。
*   **自动浏览器 (`autorun`)**：一键切换是否在启动时自动弹开浏览器。*(需配合 Termux:API 独立 APP 使用)*
*   **局域网访问 (`listen`)**：一键开启 `0.0.0.0` 监听。开启后，同 WiFi 下的电脑、平板即可用手机 IP 访问。

### ☁️ 数据云同步 (选项 10)
告别手机数据丢失焦虑：
1. 在 GitHub 新建一个 **Private (私有)** 仓库。
2. 去设置里生成一个带 `repo` 权限的 **Personal Access Token (PAT)**。
3. 在面板按 `10` -> `1` 绑定你的仓库地址。
4. 按 `2` 上传数据（首次输入用户名和 PAT 即可）。以后换手机，按 `3` 一键拉回所有老婆！

### 🔍 状态诊断 (选项 11)
不知道酒馆是不是最新版？按 `11`，面板会自动向 GitHub 发送探测信号，精确计算你落后了几个 Commit，并给出升级建议。

---

## 🛡 生存指南 (防止安卓杀后台)

安卓系统对后台进程极其残暴。为了保证 Node 服务不被 Kill，**必须**执行以下操作：
1. 下拉手机通知栏，在 Termux 通知中点击 **`Acquire wakelock`**（获取唤醒锁）。
2. 去手机设置 -> 应用 -> Termux -> 电池，将后台限制设为 **“无限制”**。

---

## 🧩 进阶避坑 (FAQ)

<details>
<summary><b>点击展开：为什么局域网连不上？(Forbidden)</b></summary>

这是酒馆的 IP 白名单机制拦截。在面板按 `8` -> `1` 进入手动编辑，在 `whitelist:` 下方加入你电脑的 IP（如 `192.168.1.100`），或者直接将 `whitelistMode: true` 改为 `false`。
</details>

<details>
<summary><b>点击展开：更新面板时提示冲突怎么办？</b></summary>

因为你在本地改过脚本，Git 拒绝覆盖。最暴力的解法：直接在主菜单按 `12`，面板自带的 `git reset --hard` 会强行抹平一切差异并自动重启更新。
</details>

<details>
<summary><b>点击展开：如何赋予面板执行权限？</b></summary>

如果在拉取更新后提示没有权限，执行 `chmod +x ~/st-termux-panel/st-panel.sh` 即可。或者在电脑端执行 `git update-index --chmod=+x st-panel.sh` 永久固化权限。
</details>

---

<div align="center">

**站在巨人的肩膀上，构建属于你的赛博世界。**
*Created by [ALeftRight](https://github.com/ALeftRight)*

</div>

---

### 💡 如何放入你的仓库：
1. 在你的电脑上，进入 `st-termux-panel` 目录。
2. 新建一个文本文件，命名为 `README.md`。
3. 将上面从 `# 🚀 SillyTavern Termux 极客管理面板` 开始的内容全部复制进去。
4. 使用你之前做的 `push.bat` 或 VS Code 一键推送。
5. 刷新你的 GitHub 仓库主页，一份极其专业的开源项目门面就诞生了！

（AI太好用了你们知道吗）<img width="131" height="131" alt="image" src="https://github.com/user-attachments/assets/e347335d-5727-4cce-901f-d01548c86855" />
<img width="776" height="230" alt="image" src="https://github.com/user-attachments/assets/82713fdb-67ea-44d6-b533-8d2a7406b20f" />

