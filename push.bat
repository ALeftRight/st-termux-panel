@echo off
chcp 65001 >nul
echo =======================================
echo    正在准备推送到 GitHub...
echo =======================================

:: 提示用户输入备注
set /p commit_msg="请输入提交备注 (可直接回车留空): "

:: 判断用户是否输入了内容
if "%commit_msg%"=="" (
    set "commit_msg=Auto push: %date% %time%"
)

echo.
echo 正在暂存文件...
git add .

echo 正在提交: %commit_msg%
:: || echo 的作用是：如果因为没有任何文件修改导致提交失败，就提示一下，不中断脚本
git commit -m "%commit_msg%" || echo "没有新的修改需要提交。"

echo 正在同步远程分支 (防止冲突)...
git pull --rebase

echo 正在推送...
git push

echo.
echo =======================================
echo    推送操作完成！按任意键关闭窗口...
echo =======================================
pause >nul