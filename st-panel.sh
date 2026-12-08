#!/data/data/com.termux/files/usr/bin/bash
# ===================================================
# SillyTavern Termux 管理面板 (测试config是否被更新覆盖)
# ===================================================

ST_DIR="$HOME/SillyTavern"
ST_CONFIG="$ST_DIR/config.yaml"

NETWORK_MODE="overseas"

# 检查配置文件状态的辅助函数 (修复 BrowserLaunch 嵌套读取)
get_config_status() {
    if [ ! -d "$ST_DIR" ]; then
        BROWSER_RUN="未安装"
        LISTEN="未安装"
        return
    fi

    if [ ! -f "$ST_CONFIG" ]; then
        BROWSER_RUN="默认"
        LISTEN="默认"
        return
    fi

    # 读取嵌套在 browserLaunch 下的 enabled 状态
    # 逻辑：找到 ^browserLaunch: 后，flag=1；遇到下一个顶格字母开头的行，flag=0；在 flag=1 期间寻找 enabled:
    BROWSER_RUN=$(awk '
        /^browserLaunch:/ { in_block=1; next }
        /^[a-zA-Z]/ { in_block=0 }
        in_block && /^[[:space:]]*enabled:/ {
            gsub(/[ \t]/,"",$2); split($2,a,"#"); print a[1]; exit
        }
    ' "$ST_CONFIG")

    # 读取顶层的 listen 状态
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
    # 修复运行状态检测 (匹配 node server.js)
    if pgrep -f "node.*server.js" > /dev/null 2>&1; then
        echo " 运行状态: [ 运行中 ]"
    else
        echo " 运行状态: [ 已停止 ]"
    fi
    echo " 自动浏览器: [ $BROWSER_RUN ] | 局域网访问: [ $LISTEN ]"
    
    if [ "$NETWORK_MODE" = "cn" ]; then
        echo " 网络环境: [ 国内加速 ]"
    else
        echo " 网络环境: [ 海外默认 ]"
    fi
    echo "--------------------------------------"
    echo " 1. 安装环境依赖 (含 termux-api)"
    echo " 2. 安装 SillyTavern 本体"
    echo " 3. 启动"
    echo " 4. 停止"
    echo " 5. 重启"
    echo " 6. 更新"
    echo " 7. 卸载"
    echo " 8. ⚙️ 配置文件管理 (config.yaml)"
    echo " 9. 🌐 切换网络环境 (当前: $NETWORK_MODE)"
    echo " 0. 退出面板"
    echo "======================================"
    read -p " 请输入选项 [0-9]: " choice

    case $choice in
        1)
            echo "正在更新软件包并安装依赖..."
            if [ "$NETWORK_MODE" = "cn" ]; then
                echo "==> 正在替换 Termux 源为清华镜像..."
                cp $PREFIX/etc/apt/sources.list $PREFIX/etc/apt/sources.list.bak 2>/dev/null
                sed -i 's@^\(deb.*stable main\)$@#\1\ndeb https://mirrors.tuna.tsinghua.edu.cn/termux/apt/termux-main stable main@' $PREFIX/etc/apt/sources.list
                pkg update -y
            else
                pkg update -y
            fi
            pkg upgrade -y
            pkg install git nodejs-lts nano esbuild termux-api -y
            echo "依赖安装完成。"
            read -n 1 -s -r -p "按任意键返回主菜单..."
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
                if [ "$NETWORK_MODE" = "cn" ]; then
                    cd "$ST_DIR" && git remote set-url origin https://github.com/SillyTavern/SillyTavern
                fi
            fi
            
            echo "正在安装依赖..."
            cd "$ST_DIR" && $NPM_CMD
            echo "SillyTavern 安装完成。"
            read -n 1 -s -r -p "按任意键返回主菜单..."
            ;;
        3)
            echo "请选择启动方式："
            echo " 1) 前台启动（Ctrl+C 停止并返回面板）"
            echo " 2) 后台启动（nohup，关闭 Termux 后仍运行）"
            read -p "选择 [1/2]: " start_mode

            if [ "$start_mode" = "2" ]; then
                cd "$ST_DIR" && nohup bash start.sh > "$ST_DIR/st.log" 2>&1 &
                echo "已后台启动。日志位于 $ST_DIR/st.log"
                sleep 2
            else
                cd "$ST_DIR" && bash start.sh
            fi
            ;;
        4)
            if pkill -f "node.*server.js"; then
                echo "SillyTavern 已停止。"
            else
                echo "未找到运行中的 SillyTavern 进程。"
            fi
            sleep 1
            ;;
        5)
            echo "正在重启..."
            pkill -f "node.*server.js" 2>/dev/null
            sleep 1
            cd "$ST_DIR" && nohup bash start.sh > "$ST_DIR/st.log" 2>&1 &
            echo "重启完成（后台运行）。"
            sleep 1
            ;;
        6)
            if [ -d "$ST_DIR/.git" ]; then
                cd "$ST_DIR"
                echo "正在拉取更新..."
                if [ "$NETWORK_MODE" = "cn" ]; then
                    git remote set-url origin https://ghproxy.net/https://github.com/SillyTavern/SillyTavern
                    git pull --rebase --autostash
                    git remote set-url origin https://github.com/SillyTavern/SillyTavern
                    echo "正在更新 NPM 依赖..."
                    npm install --registry=https://registry.npmmirror.com
                else
                    git pull --rebase --autostash
                    npm install
                fi
                echo "更新完成。建议重启 SillyTavern 使变更生效。"
            else
                echo "错误：$ST_DIR 不是一个 Git 仓库，无法更新。"
            fi
            read -n 1 -s -r -p "按任意键返回主菜单..."
            ;;
        7)
            read -p "⚠️ 这会删除 SillyTavern 及其所有数据。输入 yes 确认: " confirm
            if [ "$confirm" = "yes" ]; then
                pkill -f "node.*server.js" 2>/dev/null
                rm -rf "$ST_DIR"
                echo "已卸载。"
            else
                echo "卸载已取消。"
            fi
            read -n 1 -s -r -p "按任意键返回主菜单..."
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
                echo " 2. 切换 自动打开浏览器 (browserLaunch.enabled)"
                echo " 3. 切换 局域网访问 (listen)"
                echo " 0. 返回主菜单"
                echo "======================================"
                read -p " 请输入选项 [0-3]: " config_choice

                if [ ! -f "$ST_CONFIG" ]; then
                    if [ -f "$ST_DIR/default/config.yaml" ]; then
                        echo "检测到根目录缺少 config.yaml，正在从默认模板生成..."
                        cp "$ST_DIR/default/config.yaml" "$ST_CONFIG"
                    else
                        echo "错误：找不到配置文件或默认模板，请先完整安装 SillyTavern。"
                        read -n 1 -s -r -p "按任意键返回..."
                        break
                    fi
                fi

                case $config_choice in
                    1)
                        nano "$ST_CONFIG"
                        echo "文件已保存。建议重启 SillyTavern 生效。"
                        read -n 1 -s -r -p "按任意键返回..."
                        ;;
                    2)
                        # 使用 sed 范围替换：在 browserLaunch: 到下一个顶格行之间，替换 enabled 的值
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
                    0) break ;;
                    *) echo "无效选项。"; sleep 1 ;;
                esac
            done
            ;;
        9)
            clear
            echo "======================================"
            echo "      🌐 切换网络环境"
            echo "======================================"
            echo " 1. 海外默认源 (官方原版)"
            echo " 2. 国内加速源 (清华Termux + GitHub代理 + 淘宝NPM)"
            echo " 0. 取消"
            echo "======================================"
            read -p " 请选择 [0-2]: " net_choice
            case $net_choice in
                1) NETWORK_MODE="overseas" ;;
                2) NETWORK_MODE="cn" ;;
                0) ;;
                *) echo "无效选项。"; sleep 1 ;;
            esac
            ;;
        0)
            echo "再见。"
            exit 0
            ;;
        *)
            echo "无效选项。"
            sleep 1
            ;;
    esac

    if [ "$choice" != "3" ] && [ "$choice" != "4" ] && [ "$choice" != "8" ] && [ "$choice" != "9" ]; then
        echo ""
    fi
done