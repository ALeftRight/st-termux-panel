@echo off
chcp 65001 >nul
echo =======================================
echo    正在一键推送到 GitHub...
echo =======================================

git add .
:: 下面这行会自动带上当前时间作为提交说明
git commit -m "Auto push: %date% %time%"

:: 如果你前面配置过 pull.rebase，这里可以直接 pull，防止冲突
git pull --rebase

git push

echo.
echo =======================================
echo    推送完成！按任意键关闭窗口...
echo =======================================
pause >nul