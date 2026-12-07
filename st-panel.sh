#!/data/data/com.termux/files/usr/bin/bash
# ===================================================
# SillyTavern Termux 管理面板 (增强版)
# ===================================================

ST_DIR="$HOME/SillyTavern"
ST_CONFIG="$ST_DIR/config.yaml"

# 检查配置文件状态的辅助函数
get_config_status() {
    if [ -f "$ST_CONFIG" ]; then
        # 使用 grep 提取 autorun 和 listen 的值，如果没有则显示未配置
        AUTO_RUN=$(grep -m 1 "^autorun:" "$ST_CONFIG" | awk '{print $2}')
        LISTEN=$(grep -m 1 "^listen:" "$ST_CONFIG" | awk '{print $2}')
        [ -z "$AUTO_RUN" ] && AUTO_RUN="false"
        [ -z "$LISTEN" ] && LISTEN="false"
    else
        AUTO_RUN="未安装"
        LISTEN="未安装"
    fi
}

# ----------------- 主循环 -----------------
while true; do
    clear
    get_config_status

    echo "======================================"
    echo "      SillyTavern Termux 管理面板"
    echo "======================================"
    # 状态检测
    if pgrep -f "node.*SillyTavern" > /dev/null 2>&1; then
        echo " 运行状态: [ 运行中 ]"
    else
        echo " 运行状态: [ 已停止 ]"
    fi
    echo " 自动浏览器: [ $AUTO_RUN ] | 局域网访问: [ $LISTEN ]"
    echo "--------------------------------------"
    echo " 1. 安装环境依赖 (含 termux-api)"
    echo " 2. 安装 SillyTavern 本体"
    echo " 3. 启动"
    echo " 4. 停止"
    echo " 5. 重启"
    echo " 6. 更新"
    echo " 7. 卸载"
    echo " 8. 配置文件管理"
    echo " 0. 退出面板"
    echo "======================================"
    read -p " 请输入选项 [0-8]: " choice

    case $choice in
        1)
            echo "正在更新软件包并安装依赖..."
            pkg update && pkg upgrade -y
            # 增加了 termux-api，用于后续一键打开浏览器
            pkg install git nodejs-lts nano esbuild termux-api -y
            echo "依赖安装完成。"
            read -n 1 -s -r -p "按任意键返回主菜单..."
            ;;
        2)
            if [ -d "$ST_DIR" ]; then
                echo "目录 $ST_DIR 已存在，跳过克隆。"
            else
                git clone https://github.com/SillyTavern/SillyTavern -b release "$ST_DIR"
            fi
            cd "$ST_DIR" && npm install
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
            if pkill -f "node.*SillyTavern"; then
                echo "SillyTavern 已停止。"
            else
                echo "未找到运行中的 SillyTavern 进程。"
            fi
            sleep 1
            ;;
        5)
            echo "正在重启..."
            pkill -f "node.*SillyTavern" 2>/dev/null
            sleep 1
            cd "$ST_DIR" && nohup bash start.sh > "$ST_DIR/st.log" 2>&1 &
            echo "重启完成（后台运行）。"
            sleep 1
            ;;
        6)
            if [ -d "$ST_DIR/.git" ]; then
                cd "$ST_DIR"
                git pull --rebase --autostash
                npm install
                echo "更新完成。建议重启 SillyTavern 使变更生效。"
            else
                echo "错误：$ST_DIR 不是一个 Git 仓库，无法更新。"
            fi
            read -n 1 -s -r -p "按任意键返回主菜单..."
            ;;
        7)
            read -p "⚠️ 这会删除 SillyTavern 及其所有数据。输入 yes 确认: " confirm
            if [ "$confirm" = "yes" ]; then
                pkill -f "node.*SillyTavern" 2>/dev/null
                rm -rf "$ST_DIR"
                echo "已卸载。"
            else
                echo "卸载已取消。"
            fi
            read -n 1 -s -r -p "按任意键返回主菜单..."
            ;;
        8)
            # ----------------- 配置管理子菜单 -----------------
            while true; do
                clear
                get_config_status
                echo "======================================"
                echo "      ⚙️ 配置文件管理 (config.yaml)"
                echo "======================================"
                echo " 当前状态: 自动浏览器[ $AUTO_RUN ] | 局域网[ $LISTEN ]"
                echo "--------------------------------------"
                echo " 1. 使用 nano 手动编辑 (高级)"
                echo " 2. 切换 自动打开浏览器 (autorun)"
                echo " 3. 切换 局域网访问 (listen)"
                echo " 0. 返回主菜单"
                echo "======================================"
                read -p " 请输入选项 [0-3]: " config_choice

                if [ ! -f "$ST_CONFIG" ]; then
                    echo "错误：找不到配置文件，请先安装 SillyTavern。"
                    read -n 1 -s -r -p "按任意键返回..."
                    break
                fi

                case $config_choice in
                    1)
                        nano "$ST_CONFIG"
                        echo "文件已保存。建议重启 SillyTavern 生效。"
                        read -n 1 -s -r -p "按任意键返回..."
                        ;;
                    2)
                        if [ "$AUTO_RUN" = "true" ]; then
                            sed -i 's/^autorun:.*/autorun: false/' "$ST_CONFIG"
                            echo "已关闭自动打开浏览器。"
                        else
                            sed -i 's/^autorun:.*/autorun: true/' "$ST_CONFIG"
                            echo "已开启自动打开浏览器 (需安装 termux-api)。"
                        fi
                        sleep 1
                        ;;
                    3)
                        if [ "$LISTEN" = "true" ]; then
                            sed -i 's/^listen:.*/listen: false/' "$ST_CONFIG"
                            echo "已关闭局域网访问。"
                        else
                            sed -i 's/^listen:.*/listen: true/' "$ST_CONFIG"
                            # 确保 IPv4 监听地址为 0.0.0.0
                            sed -i 's/^  ipv4:.*/  ipv4: 0.0.0.0/' "$ST_CONFIG"
                            echo "已开启局域网访问 (监听 0.0.0.0)。"
                        fi
                        sleep 1
                        ;;
                    0)
                        break
                        ;;
                    *)
                        echo "无效选项。"
                        sleep 1
                        ;;
                esac
            done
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

    # 如果当前不在启动或停止状态，等待一下再清屏
    if [ "$choice" != "3" ] && [ "$choice" != "4" ] && [ "$choice" != "8" ]; then
        echo ""
    fi
done