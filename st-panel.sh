#!/data/data/com.termux/files/usr/bin/bash
# 上面这行是 Termux 特有的 shebang，确保脚本用 Termux 的 bash 执行

ST_DIR="$HOME/SillyTavern"   # SillyTavern 的安装目录，可自定义

while true; do
    clear
    echo "======================================"
    echo "      SillyTavern Termux 管理面板"
    echo "======================================"

    # 状态检测：有 node 进程指向 SillyTavern 就算“运行中”
    if pgrep -f "node.*SillyTavern" > /dev/null 2>&1; then
        echo "  当前状态: [ 运行中 ]"
    else
        echo "  当前状态: [ 已停止 ]"
    fi

    echo "--------------------------------------"
    echo " 1. 安装环境依赖"
    echo " 2. 安装 SillyTavern 本体"
    echo " 3. 启动"
    echo " 4. 停止"
    echo " 5. 重启"
    echo " 6. 更新"
    echo " 7. 卸载"
    echo " 0. 退出面板"
    echo "======================================"
    read -p " 请输入选项 [0-7]: " choice

    case $choice in
        1)  echo "正在更新软件包并安装依赖..."
            pkg update && pkg upgrade -y
            pkg install git nodejs-lts nano -y
             # 32 位设备可能需要，64 位设备装了也无妨
            pkg install esbuild -y
            echo "依赖安装完成。"
            read -p "按回车键继续..." # 安装环境依赖 —— 代码见下方各模块
            ;;
        2)  if [ -d "$ST_DIR" ]; then
                echo "目录 $ST_DIR 已存在，跳过克隆。"
            else
                git clone https://github.com/SillyTavern/SillyTavern -b release "$ST_DIR"
            fi
            cd "$ST_DIR" && npm install
            echo "SillyTavern 安装完成。"
            read -p "按回车键继续..." # 安装本体
            ;;
        3)  echo "请选择启动方式："
            echo " 1) 前台启动（Ctrl+C 停止并返回面板）"
            echo " 2) 后台启动（nohup，关闭 Termux 后仍运行）"
            read -p "选择 [1/2]: " start_mode

            if [ "$start_mode" = "2" ]; then
                cd "$ST_DIR" && nohup bash start.sh > "$ST_DIR/st.log" 2>&1 &
                echo "已后台启动。日志位于 $ST_DIR/st.log"
            else
                cd "$ST_DIR" && bash start.sh
            fi # 启动
            ;;
        4)  if pkill -f "node.*SillyTavern"; then
                echo "SillyTavern 已停止。"
            else
                echo "未找到运行中的 SillyTavern 进程。"
            fi
            sleep 1 # 停止
            ;;
        5)  echo "正在重启..."
            pkill -f "node.*SillyTavern" 2>/dev/null
            sleep 1
            cd "$ST_DIR" && nohup bash start.sh > "$ST_DIR/st.log" 2>&1 &
            echo "重启完成（后台运行）。" # 重启
            ;;
        6)  if [ -d "$ST_DIR/.git" ]; then
                cd "$ST_DIR"
                git pull --rebase --autostash
                npm install
                echo "更新完成。建议重启 SillyTavern 使变更生效。"
            else
                echo "错误：$ST_DIR 不是一个 Git 仓库，无法更新。"
            fi
            read -p "按回车键继续..." # 更新
            ;;
        7)  read -p "⚠️ 这会删除 SillyTavern 及其所有数据。输入 yes 确认: " confirm
            if [ "$confirm" = "yes" ]; then
                pkill -f "node.*SillyTavern" 2>/dev/null
                rm -rf "$ST_DIR"
                echo "已卸载。"
            else
                echo "卸载已取消。"
            fi
            read -p "按回车键继续..." # 卸载
            ;;
        0)  echo "再见。"; exit 0 ;;
        *)  echo "无效选项。"; sleep 1 ;;
    esac

    # 执行完非退出选项后，暂停一下再清屏返回菜单
    if [ "$choice" != "0" ]; then
        echo ""
        read -n 1 -s -r -p "按任意键返回主菜单..."
    fi
done