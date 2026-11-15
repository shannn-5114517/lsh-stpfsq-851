@echo off
chcp 936 >nul
title 参数探索实验

rem 定位到本文件所在目录（experiments），避免硬编码绝对路径
cd /d "%~dp0"

rem 使用仓库根目录下的虚拟环境解释器
set "PY=%~dp0..\.venv\Scripts\python.exe"

if not exist "%PY%" (
    echo.
    echo ============================================================
    echo   [错误] 找不到虚拟环境解释器
    echo   %PY%
    echo.
    echo   请先在仓库根目录执行：
    echo       python -m venv .venv
    echo       .venv\Scripts\pip install -r requirements.txt
    echo ============================================================
    echo.
    pause
    exit /b 1
)

echo.
echo ============================================================
echo   参数探索实验
echo ============================================================
echo.
echo 正在运行，请稍等（大约 30 秒）...
echo.

"%PY%" parameter_explorer.py
set "CODE=%ERRORLEVEL%"

echo.
echo ============================================================
if "%CODE%"=="0" (
    echo   跑完了！图片在 experiments\images\ 文件夹里
) else (
    echo   [失败] 退出码 %CODE%
)
echo ============================================================
echo.
echo 按任意键关闭这个窗口...
pause >nul
