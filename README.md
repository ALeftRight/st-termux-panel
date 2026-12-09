# 📱 SillyTavern Termux 管理面板

![Platform](https://img.shields.io/badge/Platform-Termux-blue)
![Language](https://img.shields.io/badge/Language-Bash-green)
![License](https://img.shields.io/badge/License-MIT-orange)

一个专为 Android Termux 打造的 SillyTavern 一键管理面板。支持环境安装、启停重启、配置文件修改、局域网管理、Git 云同步与自动更新。
# 📱 SillyTavern Termux 一键管理面板部署教程

本教程将指导你如何在 Android 手机的 Termux 环境中，一键部署并使用由 [ALeftRight](https://github.com/ALeftRight) 开发的 SillyTavern 管理面板（实则是deepseek）。

通过此面板，你可以轻松完成环境的安装、SillyTavern 的启动/停止/更新/卸载，以及图形化修改配置文件（如局域网访问、自动打开浏览器等）。

## 📋 前置准备

1. **安装 Termux**：**请勿从 Google Play 商店下载！** 推荐从 [F-Droid](https://f-droid.org/packages/com.termux/) 或 [GitHub Releases](https://github.com/termux/termux-app/releases) 下载最新版。
2. **网络环境**：本面板未加入国内镜像，全部使用海外源！！！请确保手机能够正常访问 GitHub（对于国内网络环境，可能需要自备加速器或代理）。

---

## 🚀 第一步：拉取面板代码

打开 Termux，执行以下命令更新基础包并安装 Git：

```bash
pkg update && pkg upgrade -y
pkg install git -y
```

接着，将本项目的代码克隆到你的手机本地：

```bash
cd ~
git clone https://github.com/ALeftRight/st-termux-panel.git
```

---

## ⚙️ 第二步：赋予执行权限并启动面板

进入刚刚下载的目录，为脚本赋予可执行权限，然后运行它：

```bash
cd ~/st-termux-panel
chmod +x st-panel.sh
./st-panel.sh
```

此时，你的屏幕上会出现一个管理面板。

---

## 🛠️ 第三步：使用面板进行日常管理

### 1. 首次安装
*   输入 **`1`**，安装环境依赖（包括 Node.js、Git、Nano 以及 Termux-API）。
*   输入 **`2`**，自动克隆 SillyTavern 官方稳定版代码，并执行 `npm install` 安装依赖。
    *(注：如果在安装 `better-sqlite3` 时遇到编译报错，请确保网络畅通，或根据终端提示安装 `python` 和 `clang`)*

### 2. 启动与访问
*   输入 **`3`** 启动酒馆。你可以选择**前台启动**（按 `Ctrl+C` 退出）或**后台启动**（`nohup`，关闭 Termux 也不会停止）。
*   启动后，打开手机浏览器，访问 `http://127.0.0.1:8000` 即可进入 SillyTavern。

### 3. 配置文件管理 (`config.yaml`)
输入 **`8`** 进入配置管理菜单：
*   **手动编辑**：调用 Nano 编辑器，适合高级玩家。
*   **一键开启/关闭自动打开浏览器**：修改 `autorun: true/false`。*(需要先在手机上安装 `Termux:API` 独立 App 才能生效)*。
*   **一键开启/关闭局域网访问**：修改 `listen: true/false` 以及 `ipv4: 0.0.0.0`。开启后，同一 WiFi 下的电脑可以通过手机 IP 访问酒馆。

### 4. 更新与卸载
*   输入 **`6`** 拉取 SillyTavern 官方最新代码并更新依赖。
*   输入 **`7`** 一键卸载（需输入 `yes` 二次确认），此操作会**彻底删除**角色卡和聊天记录，请提前备份。

---

## 💡 进阶设置：开机自动进入面板

如果你希望每次打开 Termux 就直接显示这个管理面板，可以将脚本加入启动项：

```bash
echo "~/st-termux-panel/st-panel.sh" >> ~/.bashrc
source ~/.bashrc
```

**如何退出与撤销？**
*   在面板主菜单输入 `0` 即可退出面板。
*   如果以后不想自动打开了，输入 `nano ~/.bashrc`，删除最后一行带有 `st-panel.sh` 的代码并保存即可。

---

## 🔄 如何更新面板脚本自身？

如果本仓库 (st-termux-panel) 发布了新功能，你可以手动更新它：

```bash
cd ~/st-termux-panel
# 放弃本地修改，防止拉取冲突
git checkout . 
git pull
# 重新赋予权限
chmod +x st-panel.sh
```

---

## ⚠️ 注意事项（防杀后台）

Android 系统为了省电，经常会无情地杀掉后台运行的 Node.js 进程。为了保证 SillyTavern 稳定运行，请务必做以下两件事：
1. 下拉手机通知栏，在 Termux 的通知中点击 **`Acquire wakelock`**（获取唤醒锁）。
2. 去手机系统的“设置 -> 应用 -> Termux -> 电池”，将后台限制设为**“无限制”**或**“允许后台活动”**。

---
*项目开源地址：[ALeftRight/st-termux-panel](https://github.com/ALeftRight/st-termux-panel)*
*如果在使用中遇到问题，欢迎提交 Issue。（并不会看）*

（AI太好用了你们知道吗）<img width="131" height="131" alt="image" src="https://github.com/user-attachments/assets/e347335d-5727-4cce-901f-d01548c86855" />
