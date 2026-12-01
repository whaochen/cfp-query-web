@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

cd /d "%~dp0.."

where py >nul 2>&1
if %errorlevel%==0 (
    py scripts\sync_cfp.py
) else (
    python scripts\sync_cfp.py
)

if %errorlevel% neq 0 (
    echo [錯誤] 資料同步失敗，請檢查上方錯誤訊息或 .env 設定。
    exit /b %errorlevel%
)

set "DATA_CHANGED="
for /f "delims=" %%I in ('git status --porcelain data/') do (
    set "DATA_CHANGED=%%I"
)

if defined DATA_CHANGED (
    echo [同步] 偵測到 data/ 有異動，準備提交並推送至遠端...
    git add data/
    git commit -m "chore(data): local sync MOENV CFP datasets"
    git push
    if %errorlevel% neq 0 (
        echo [錯誤] git push 失敗，請手動檢查網路或權限。
        exit /b %errorlevel%
    )
    echo [完成] 已成功同步並推送至遠端！
) else (
    echo [完成] data/ 無異動，無需提交。
)

endlocal
