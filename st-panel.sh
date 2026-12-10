#!/data/data/com.termux/files/usr/bin/bash
# ===================================================
# SillyTavern Termux 管理面板 (v5.0 白名单优化版)
# ===================================================

ST_DIR="$HOME/SillyTavern"
ST_CONFIG="$ST_DIR/config.yaml"
SYNC_DIR="$HOME/.st_git_sync"
SYNC_URL_FILE="$HOME/.st_sync_url"
PANEL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

NETWORK_MODE="overseas"

# 检查配置文件状态的辅助函数
get_config_status() {
    if [ ! -d "$ST_DIR" ]; then
        BROWSER_RUN="未安装"; LISTEN="未安装"; return
    fi
    if [ ! -f "$ST_CONFIG" ]; then
        BROWSER_RUN="默认"; LISTEN="默认"; return
    fi
    BROWSER_RUN=$(awk '/^browserLaunch:/ { in_block=1; next } /^[a-zA-Z]/ { in_block=0 } in_block && /^[[:space:]]*enabled:/ { gsub(/[ \t]/,"",$2); split($2,a,"#"); print a[1]; exit }' "$ST_CONFIG")
    LISTEN=$(awk -F':' '/^[[:space:]]*listen:/ {gsub(/[ \t]/,"",$2); split($2,a,"#"); print a[1]; exit}' "$ST_CONFIG")
    [ -z "$BROWSER_RUN" ] && BROWSER_RUN="false"
    [ -z "$LISTEN" ] && LISTEN="false"
}

# ----------------- 主循环 -----------------
while true; do
    clear
    get_config_status

    echo "======================================"
    echo "      SillyTavern Termux 管理面板"
    echo "======================================"
    if pgrep -f "node.*server.js" > /dev/null 2>&1; then
        echo " 酒馆状态: [ 运行中 ]"
    else
        echo " 酒馆状态: [ 已停止 ]"
    fi
    echo " 自动浏览器: [ $BROWSER_RUN ] | 局域网: [ $LISTEN ]"
    [ "$NETWORK_MODE" = "cn" ] && echo " 网络环境: [ 国内加速 ]" || echo " 网络环境: [ 海外默认 ]"
    
    if [ -f "$SYNC_URL_FILE" ]; then
        echo " 云同步: [ 已绑定 ]"
    else
        echo " 云同步: [ 未绑定 ]"
    fi
    echo "--------------------------------------"
    echo " 1. 安装环境依赖 (含 termux-api)"
    echo " 2. 安装 SillyTavern 本体"
    echo " 3. 启动酒馆"
    echo " 4. 停止酒馆"
    echo " 5. 重启酒馆"
    echo " 6. 更新本体"
    echo " 7. 卸载本体"
    echo " 8. ⚙️ 配置文件管理 (config.yaml)"
    echo " 9. 🌐 切换网络环境"
    echo " 10. ☁️ Git 云同步 (备份/恢复数据)"
    echo " 11. 🔍 检查环境与版本状态"
    echo " 12. 🔄 更新管理面板 (自身)"
    echo " 0. 退出面板"
    echo "======================================"
    read -p " 请输入选项 [0-12]: " choice

    case $choice in
        1)
            echo "正在更新软件包并安装依赖..."
            if [ "$NETWORK_MODE" = "cn" ]; then
                cp $PREFIX/etc/apt/sources.list $PREFIX/etc/apt/sources.list.bak 2>/dev/null
                sed -i 's@^\(deb.*stable main\)$@#\1\ndeb https://mirrors.tuna.tsinghua.edu.cn/termux/apt/termux-main stable main@' $PREFIX/etc/apt/sources.list
                pkg update -y
            else
                pkg update -y
            fi
            pkg upgrade -y
            pkg install git nodejs-lts nano esbuild termux-api -y
            read -n 1 -s -r -p "依赖安装完成，按任意键返回..."
            ;;
        2)
            CLONE_URL="https://github.com/SillyTavern/SillyTavern"
            NPM_CMD="npm install"
            if [ "$NETWORK_MODE" = "cn" ]; then
                CLONE_URL="https://ghproxy.net/https://github.com/SillyTavern/SillyTavern"
                NPM_CMD="npm install --registry=https://registry.npmmirror.com"
            fi
            if [ -d "$ST_DIR" ]; then
                echo "目录 $ST_DIR 已存在，跳过克隆。"
            else
                git clone $CLONE_URL -b release "$ST_DIR"
                [ "$NETWORK_MODE" = "cn" ] && cd "$ST_DIR" && git remote set-url origin https://github.com/SillyTavern/SillyTavern
            fi
            cd "$ST_DIR" && $NPM_CMD
            read -n 1 -s -r -p "SillyTavern 安装完成，按任意键返回..."
            ;;
        3)
            echo " 1) 前台启动  2) 后台启动"
            read -p "选择 [1/2]: " start_mode
            if [ "$start_mode" = "2" ]; then
                cd "$ST_DIR" && nohup bash start.sh > "$ST_DIR/st.log" 2>&1 &
                sleep 2
            else
                cd "$ST_DIR" && bash start.sh
            fi
            ;;
        4)
            pkill -f "node.*server.js" && echo "已停止。" || echo "未在运行。"
            sleep 1
            ;;
        5)
            echo "正在重启..."
            pkill -f "node.*server.js" 2>/dev/null
            sleep 1
            cd "$ST_DIR" && nohup bash start.sh > "$ST_DIR/st.log" 2>&1 &
            sleep 1
            ;;
        6)
            if [ -d "$ST_DIR/.git" ]; then
                cd "$ST_DIR"
                CONFIG_BAK="$HOME/.st_config_bak.yaml"
                [ -f "$ST_CONFIG" ] && cp "$ST_CONFIG" "$CONFIG_BAK"
                if [ "$NETWORK_MODE" = "cn" ]; then
                    git remote set-url origin https://ghproxy.net/https://github.com/SillyTavern/SillyTavern
                    git pull --rebase --autostash
                    git remote set-url origin https://github.com/SillyTavern/SillyTavern
                    npm install --registry=https://registry.npmmirror.com
                else
                    git pull --rebase --autostash
                    npm install
                fi
                [ -f "$CONFIG_BAK" ] && cp "$CONFIG_BAK" "$ST_CONFIG" && rm "$CONFIG_BAK"
                read -n 1 -s -r -p "更新完成，按任意键返回..."
            fi
            ;;
        7)
            read -p "⚠️ 这会删除 SillyTavern 及其所有数据。输入 yes 确认: " confirm
            if [ "$confirm" = "yes" ]; then
                pkill -f "node.*server.js" 2>/dev/null
                rm -rf "$ST_DIR"
                echo "已卸载。"
            fi
            sleep 1
            ;;
        8)
            while true; do
                clear
                get_config_status
                echo "======================================"
                echo "      ⚙️ 配置文件管理 (config.yaml)"
                echo "======================================"
                echo " 当前状态: 自动浏览器[ $BROWSER_RUN ] | 局域网[ $LISTEN ]"
                echo "--------------------------------------"
                echo " 1. 使用 nano 手动编辑 (高级)"
                echo " 2. 切换 自动打开浏览器"
                echo " 3. 切换 局域网访问"
                echo " 4. ➕ 一键添加 IP 到白名单"
                echo " 5. 🟢 彻底关闭白名单 (任何人可连)"
                echo " 0. 返回主菜单"
                echo "======================================"
                read -p " 请输入选项 [0-5]: " config_choice
                
                # 防呆：如果配置不存在，尝试从默认目录复制
                if [ ! -f "$ST_CONFIG" ]; then
                    [ -f "$ST_DIR/default/config.yaml" ] && cp "$ST_DIR/default/config.yaml" "$ST_CONFIG" || { echo "错误：找不到配置"; read -n 1 -s -r -p ""; break; }
                fi

                case $config_choice in
                    1) 
                        nano "$ST_CONFIG" 
                        ;;
                    2)
                        if [ "$BROWSER_RUN" = "true" ]; then 
                            sed -i '/^browserLaunch:/,/^[a-zA-Z]/ { s/^\([[:space:]]*\)enabled:.*/\1enabled: false/ }' "$ST_CONFIG"
                            echo "已关闭自动打开浏览器。"
                        else 
                            sed -i '/^browserLaunch:/,/^[a-zA-Z]/ { s/^\([[:space:]]*\)enabled:.*/\1enabled: true/ }' "$ST_CONFIG"
                            echo "已开启自动打开浏览器。"
                        fi
                        sleep 1 
                        ;;
                    3)
                        if [ "$LISTEN" = "true" ]; then 
                            sed -i 's/^[[:space:]]*listen:.*/listen: false/' "$ST_CONFIG"
                            echo "已关闭局域网访问。"
                        else 
                            sed -i 's/^[[:space:]]*listen:.*/listen: true/' "$ST_CONFIG"
                            sed -i 's/^[[:space:]]*ipv4:.*/  ipv4: 0.0.0.0/' "$ST_CONFIG"
                            echo "已开启局域网访问 (监听 0.0.0.0)。"
                        fi
                        sleep 1 
                        ;;
                    4)
                        echo "======================================"
                        echo "  提示：你的设备访问被拒绝时，"
                        echo "  请查看报错页面上显示的 'Connection from x.x.x.x'"
                        echo "======================================"
                        read -p " 请输入要放行的 IP (如 192.168.1.100): " new_ip
                        if [ -n "$new_ip" ]; then
                            # 强制开启白名单模式
                            sed -i 's/^[[:space:]]*whitelistMode:.*/whitelistMode: true/' "$ST_CONFIG"
                            
                            # 检查是否包含 whitelist: 字段
                            if grep -q "^[[:space:]]*whitelist:" "$ST_CONFIG"; then
                                # 如果为空数组，替换为多行格式
                                sed -i 's/^[[:space:]]*whitelist: \[\]/whitelist:/' "$ST_CONFIG"
                                # 在 whitelist: 下面插入新行
                                sed -i "/^[[:space:]]*whitelist:/a \  - $new_ip" "$ST_CONFIG"
                            else
                                # 如果连这个字段都没有，直接追加到文件末尾
                                echo -e "\nwhitelist:\n  - $new_ip" >> "$ST_CONFIG"
                            fi
                            echo "✅ 已将 $new_ip 添加到白名单，并启用了白名单模式。"
                            echo "建议重启酒馆生效。"
                        else
                            echo "❌ 未输入有效 IP。"
                        fi
                        read -n 1 -s -r -p "按任意键返回..."
                        ;;
                    5)
                        read -p "⚠️ 这会允许任何人访问你的酒馆。确定吗？(y/n): " confirm
                        if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
                            sed -i 's/^[[:space:]]*whitelistMode:.*/whitelistMode: false/' "$ST_CONFIG"
                            echo "✅ 已关闭白名单模式。"
                            echo "建议重启酒馆生效。"
                        fi
                        sleep 1
                        ;;
                    0) break ;;
                    *) echo "无效选项。"; sleep 1 ;;
                esac
            done
            ;;
        9)
            clear
            echo " 1. 海外默认源  2. 国内加速源  0. 取消"
            read -p " 请选择: " net_choice
            [ "$net_choice" = "1" ] && NETWORK_MODE="overseas"
            [ "$net_choice" = "2" ] && NETWORK_MODE="cn"
            ;;
        10)
            while true; do
                clear
                echo "======================================"
                echo "      ☁️ Git 云同步 (数据备份与恢复)"
                echo "======================================"
                if [ -f "$SYNC_URL_FILE" ]; then
                    echo " 当前绑定: $(cat $SYNC_URL_FILE)"
                else
                    echo " 当前绑定: [ 无 ]"
                fi
                echo "--------------------------------------"
                echo " 1. 绑定/更换 云端仓库地址"
                echo " 2. 上传数据到云端 (备份)"
                echo " 3. 从云端拉取数据 (恢复)"
                echo " 0. 返回主菜单"
                echo "======================================"
                read -p " 请输入选项 [0-3]: " sync_choice

                case $sync_choice in
                    1)
                        echo "请确保你在 GitHub 建好了 Private(私有) 仓库。"
                        read -p "输入仓库 URL (如 https://github.com/用户名/仓库名.git): " repo_url
                        if [ -n "$repo_url" ]; then
                            echo "$repo_url" > "$SYNC_URL_FILE"
                            echo "绑定成功！首次上传可能需要输入账号和 Token。"
                        fi
                        read -n 1 -s -r -p "按任意键返回..."
                        ;;
                    2)
                        if [ ! -f "$SYNC_URL_FILE" ]; then echo "请先绑定仓库！"; sleep 1; continue; fi
                        if [ ! -d "$ST_DIR/data" ]; then echo "找不到酒馆数据！"; sleep 1; continue; fi
                        
                        git config --global user.name "Termux ST Bot" >/dev/null 2>&1
                        git config --global user.email "termux-bot@localhost" >/dev/null 2>&1
                        
                        REPO_URL=$(cat "$SYNC_URL_FILE")
                        
                        if [ ! -d "$SYNC_DIR/.git" ]; then
                            mkdir -p "$SYNC_DIR"
                            cd "$SYNC_DIR"
                            git init >/dev/null
                            git branch -M main
                            git remote add origin "$REPO_URL"
                        else
                            cd "$SYNC_DIR"
                            git remote set-url origin "$REPO_URL"
                            git pull origin main --rebase >/dev/null 2>&1 || true
                        fi

                        echo "正在准备同步数据..."
                        rm -rf "$SYNC_DIR/data" "$SYNC_DIR/config.yaml" "$SYNC_DIR/secrets.json" "$SYNC_DIR/public"
                        
                        cp -r "$ST_DIR/data" "$SYNC_DIR/data"
                        if [ -f "$ST_CONFIG" ]; then 
                            cp "$ST_CONFIG" "$SYNC_DIR/config.yaml"
                            echo "==> 已打包 config.yaml"
                        fi
                        [ -f "$ST_DIR/secrets.json" ] && cp "$ST_DIR/secrets.json" "$SYNC_DIR/secrets.json"
                        
                        if [ -d "$ST_DIR/public/scripts/extensions/third-party" ]; then
                            mkdir -p "$SYNC_DIR/public/scripts/extensions/third-party"
                            cp -r "$ST_DIR/public/scripts/extensions/third-party/." "$SYNC_DIR/public/scripts/extensions/third-party/"
                        fi

                        if [ -d "$SYNC_DIR/data" ]; then find "$SYNC_DIR/data" -type d -name ".git" -exec rm -rf {} + 2>/dev/null; fi
                        if [ -d "$SYNC_DIR/public" ]; then find "$SYNC_DIR/public" -type d -name ".git" -exec rm -rf {} + 2>/dev/null; fi

                        echo -e "*\n!data/\n!data/**\n!config.yaml\n!secrets.json\n!public/\n!public/scripts/\n!public/scripts/extensions/\n!public/scripts/extensions/third-party/\n!public/scripts/extensions/third-party/**\nnode_modules/" > "$SYNC_DIR/.gitignore"
                        
                        cd "$SYNC_DIR"
                        git add -A -f . 2>/dev/null
                        
                        if ! git diff-index --quiet HEAD --; then
                            git commit -m "Auto Backup: $(date '+%Y-%m-%d %H:%M:%S')" || echo "没有新的更改需要提交"
                        fi
                        
                        timeout 30s git push -f -u origin main && echo "✅ 数据及配置已成功上传至云端！" || echo "❌ 上传失败/超时，请检查网络或 Token。"
                        read -n 1 -s -r -p "按任意键返回..."
                        ;;
                    3)
                        if [ ! -f "$SYNC_URL_FILE" ]; then echo "请先绑定仓库！"; sleep 1; continue; fi
                        REPO_URL=$(cat "$SYNC_URL_FILE")
                        
                        if [ ! -d "$SYNC_DIR/.git" ]; then
                            git clone "$REPO_URL" "$SYNC_DIR" || { echo "❌ 克隆失败，云端仓库可能还是空的。"; read -n 1 -s -r -p ""; continue; }
                        else
                            cd "$SYNC_DIR"
                            git pull origin main --rebase || { echo "❌ 拉取失败，云端仓库可能没有数据。"; read -n 1 -s -r -p ""; continue; }
                        fi
                        
                        if [ -d "$SYNC_DIR/data" ]; then
                            read -p "⚠️ 警告：这会覆盖手机上当前的聊天记录、角色卡和扩展！输入 yes 继续: " confirm
                            if [ "$confirm" = "yes" ]; then
                                pkill -f "node.*server.js" 2>/dev/null
                                
                                rm -rf "$ST_DIR/data"
                                cp -r "$SYNC_DIR/data" "$ST_DIR/data"
                                [ -f "$SYNC_DIR/secrets.json" ] && cp "$SYNC_DIR/secrets.json" "$ST_DIR/secrets.json"
                                
                                if [ -d "$SYNC_DIR/public/scripts/extensions/third-party" ]; then
                                    mkdir -p "$ST_DIR/public/scripts/extensions/third-party"
                                    cp -r "$SYNC_DIR/public/scripts/extensions/third-party/." "$ST_DIR/public/scripts/extensions/third-party/"
                                fi
                                
                                if [ -f "$SYNC_DIR/config.yaml" ]; then
                                    echo ""
                                    echo "======================================"
                                    echo " 检测到云端备份了 config.yaml"
                                    echo " (包含 API 设置、局域网白名单、端口等)"
                                    echo " 是否覆盖当前设备的配置文件？"
                                    echo "======================================"
                                    read -p " 输入 y 覆盖 / 直接回车跳过: " conf_choice
                                    if [[ "$conf_choice" == "y" || "$conf_choice" == "Y" ]]; then
                                        cp "$SYNC_DIR/config.yaml" "$ST_CONFIG"
                                        echo "✅ 已覆盖 config.yaml"
                                    else
                                        echo "⏭️ 已保留当前设备的 config.yaml"
                                    fi
                                fi
                                echo "🎉 恢复完成！请重新启动酒馆。"
                            else
                                echo "操作已取消。"
                            fi
                        else
                            echo "❌ 云端仓库没有找到 data 文件夹。"
                        fi
                        read -n 1 -s -r -p "按任意键返回..."
                        ;;
                    0) break ;;
                esac
            done
            ;;
        11)
            clear
            echo "======================================"
            echo "      🔍 环境与版本状态诊断"
            echo "======================================"
            echo " [环境依赖检查]"
            for pkg in git nodejs-lts nano esbuild termux-api; do
                if dpkg -s "$pkg" >/dev/null 2>&1; then
                    echo "  ✔ $pkg 已安装"
                else
                    echo "  ✘ $pkg 未安装 (建议选 1 安装)"
                fi
            done
            echo "--------------------------------------"
            echo " [SillyTavern 版本检查]"
            if [ -d "$ST_DIR/.git" ]; then
                cd "$ST_DIR"
                LOCAL_COMMIT=$(git rev-parse --short HEAD)
                LOCAL_DATE=$(git log -1 --format=%cd --date=format:'%Y-%m-%d %H:%M')
                echo "  当前本地版本: $LOCAL_COMMIT ($LOCAL_DATE)"
                echo "  正在从 GitHub 获取最新版本信息..."
                if git fetch origin release >/dev/null 2>&1; then
                    REMOTE_COMMIT=$(git rev-parse --short origin/release)
                    REMOTE_DATE=$(git log -1 --format=%cd --date=format:'%Y-%m-%d %H:%M' origin/release)
                    echo "  云端最新版本: $REMOTE_COMMIT ($REMOTE_DATE)"
                    if [ "$LOCAL_COMMIT" == "$REMOTE_COMMIT" ]; then
                        echo "  ✅ 状态: 已是最新版！"
                    else
                        BEHIND_COUNT=$(git rev-list --count HEAD..origin/release)
                        echo "  ⚠️ 状态: 有新版本可用！(落后 $BEHIND_COUNT 个提交)"
                    fi
                else
                    echo "  ❌ 无法连接 GitHub 获取最新版本。"
                fi
            else
                echo "  ❌ 未检测到 SillyTavern 本体。"
            fi
            echo "======================================"
            read -n 1 -s -r -p "诊断完毕，按任意键返回主菜单..."
            ;;
        12)
            clear
            echo "======================================"
            echo "      🔄 更新管理面板 (自身)"
            echo "======================================"
            if [ -d "$PANEL_DIR/.git" ]; then
                cd "$PANEL_DIR"
                echo "正在检查远程更新..."
                if [ "$NETWORK_MODE" = "cn" ]; then
                    ORIGIN_URL=$(git remote get-url origin)
                    git remote set-url origin https://ghproxy.net/$ORIGIN_URL
                    git fetch --all
                    git reset --hard origin/main
                    git remote set-url origin $ORIGIN_URL
                else
                    git fetch --all
                    git reset --hard origin/main
                fi
                chmod +x "$PANEL_DIR/st-panel.sh"
                echo "✅ 面板更新成功！正在自动重启..."
                sleep 2
                exec "$0" "$@"
            else
                echo "❌ 错误：当前目录不是 Git 仓库，无法自动更新。"
                read -n 1 -s -r -p "按任意键返回..."
            fi
            ;;
        0)
            exit 0
            ;;
    esac
done