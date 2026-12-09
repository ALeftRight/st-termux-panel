@echo off
chcp 65001 >nul
setlocal

:: 切换到脚本所在的当前目录
cd /d "%~dp0"

echo =======================================
echo     🚀 极客面板一键推送 (Git Push)
echo =======================================
echo.

:: 获取用户输入的备注
set "commit_msg="
set /p commit_msg="👉 请输入提交备注 (直接回车使用默认时间备注): "

:: 如果用户直接回车（留空），则自动生成带时间的默认备注
if "%commit_msg%"=="" (
    for /f "tokens=2 delims==" %%I in ('wmic os get localdatetime /value') do set datetime=%%I
    set "commit_msg=Auto update: !datetime:~0,4!-!datetime:~4,2!-!datetime:~6,2! !datetime:~8,2!:!datetime:~10,2!"
    echo.
    echo [提示] 未输入备注，已自动使用: !commit_msg!
) else (
    echo.
    echo [提示] 使用自定义备注: %commit_msg%
)

:: 启用延迟变量扩展，确保上面的变量能够正确读取
setlocal enabledelayedexpansion

echo.
echo [1/4] 正在暂存所有文件 (git add)...
git add .

echo [2/4] 正在打包提交 (git commit)...
:: 使用静默命令检查是否有文件变动
git diff-index --quiet HEAD -- 
if %errorlevel% equ 0 (
    echo ⚠️ 没有检测到文件变动，跳过 Commit。
) else (
    git commit -m "%commit_msg%"
)

echo.
echo [3/4] 正在同步远程代码以防冲突 (git pull)...
git pull --rebase

echo.
echo [4/4] 正在推送到 GitHub (git push)...
git push

if %errorlevel% neq 0 (
    echo.
    echo ❌ 推送失败！请检查网络，或处理上面的 Git 冲突。
) else (
    echo.
    echo ✅ 代码已成功推送到 GitHub！
)

echo.
echo =======================================
echo    按任意键关闭窗口...
pause >nul
endlocal