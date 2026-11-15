<#
    课程实验一键启动器

    用法：
        .\run-experiments.ps1              交互菜单
        .\run-experiments.ps1 -List        仅列出全部实验
        .\run-experiments.ps1 -Run 2       直接运行第 2 项

    说明：
        所有脚本都使用仓库根目录下的 .venv 解释器运行，
        不依赖系统 PATH 里的 python。
#>
[CmdletBinding()]
param(
    [int]$Run = 0,
    [switch]$List
)

$ErrorActionPreference = 'Continue'
$OutputEncoding = [Console]::OutputEncoding = [Text.Encoding]::UTF8

$repo = $PSScriptRoot
$vpy  = Join-Path $repo '.venv\Scripts\python.exe'

function Show-Banner {
    Write-Host ''
    Write-Host '  ==========================================================' -ForegroundColor Cyan
    Write-Host '              课程实验启动器' -ForegroundColor Cyan
    Write-Host '  ==========================================================' -ForegroundColor Cyan
}

# ---------- 前置检查 ----------
if (-not (Test-Path $vpy)) {
    Write-Host ''
    Write-Host '  [错误] 找不到虚拟环境解释器：' -ForegroundColor Red
    Write-Host "         $vpy" -ForegroundColor Red
    Write-Host ''
    Write-Host '  请先在本目录执行：' -ForegroundColor Yellow
    Write-Host '      python -m venv .venv' -ForegroundColor Yellow
    Write-Host '      .venv\Scripts\pip install -r requirements.txt' -ForegroundColor Yellow
    Write-Host ''
    exit 1
}

# ---------- 收集实验脚本 ----------
$items = @()
foreach ($group in @('pyspice-homework', 'experiments')) {
    $dir = Join-Path $repo $group
    if (Test-Path $dir) {
        Get-ChildItem $dir -Filter '*.py' -File -ErrorAction SilentlyContinue |
            Sort-Object Name |
            ForEach-Object {
                $items += [PSCustomObject]@{
                    Group = $group
                    Name  = $_.Name
                    Path  = $_.FullName
                }
            }
    }
}

if ($items.Count -eq 0) {
    Write-Host ''
    Write-Host '  [错误] 没有找到任何实验脚本' -ForegroundColor Red
    exit 1
}

for ($i = 0; $i -lt $items.Count; $i++) { $items[$i] | Add-Member -NotePropertyName No -NotePropertyValue ($i + 1) -Force }

# ---------- 列表 ----------
if ($List) {
    Show-Banner
    $items | ForEach-Object { Write-Host ('   [{0}] {1,-30} {2}' -f $_.No, $_.Group, $_.Name) }
    Write-Host ''
    exit 0
}

# ---------- 运行 ----------
function Invoke-Experiment($item) {
    $work = Join-Path $repo $item.Group
    Write-Host ''
    Write-Host ('  >>> 运行 {0}' -f $item.Name) -ForegroundColor Green
    Write-Host ('      目录: {0}' -f $work) -ForegroundColor DarkGray
    Write-Host ('      Python: {0}' -f (Split-Path $vpy -Parent | Split-Path -Parent)) -ForegroundColor DarkGray
    Write-Host ('  ' + ('-' * 58)) -ForegroundColor DarkGray

    $sw = [Diagnostics.Stopwatch]::StartNew()
    Push-Location $work
    try {
        & $vpy $item.Name
        $script:lastCode = $LASTEXITCODE
    } finally {
        Pop-Location
        $sw.Stop()
    }

    Write-Host ('  ' + ('-' * 58)) -ForegroundColor DarkGray
    if ($script:lastCode -eq 0) {
        Write-Host ('  [完成] 退出码 0，耗时 {0:N1} 秒' -f $sw.Elapsed.TotalSeconds) -ForegroundColor Green
    } else {
        Write-Host ('  [失败] 退出码 {0}，耗时 {1:N1} 秒' -f $script:lastCode, $sw.Elapsed.TotalSeconds) -ForegroundColor Red
    }
}

# 直接运行模式
if ($Run -gt 0) {
    if ($Run -gt $items.Count) {
        Write-Host "  [错误] 编号 $Run 超出范围（共 $($items.Count) 项）" -ForegroundColor Red
        exit 1
    }
    Show-Banner
    $script:lastCode = 0
    Invoke-Experiment $items[$Run - 1]
    exit $script:lastCode
}

# 交互菜单
while ($true) {
    Show-Banner
    Write-Host ('  Python: {0}' -f (& $vpy --version 2>&1)) -ForegroundColor DarkGray
    Write-Host ''
    $lastGroup = ''
    foreach ($it in $items) {
        if ($it.Group -ne $lastGroup) {
            Write-Host ('   -- {0} --' -f $it.Group) -ForegroundColor Magenta
            $lastGroup = $it.Group
        }
        Write-Host ('   [{0,2}] {1}' -f $it.No, $it.Name)
    }
    Write-Host ''
    Write-Host '   [ 0] 退出' -ForegroundColor DarkGray
    Write-Host ''

    $ans = Read-Host '  请输入编号'
    if ([string]::IsNullOrWhiteSpace($ans)) { continue }

    $n = 0
    if (-not [int]::TryParse($ans.Trim(), [ref]$n)) {
        Write-Host '  [提示] 请输入数字编号' -ForegroundColor Yellow
        continue
    }
    if ($n -eq 0) { Write-Host ''; Write-Host '  已退出。' -ForegroundColor DarkGray; break }
    if ($n -lt 1 -or $n -gt $items.Count) {
        Write-Host ('  [提示] 编号范围是 0 - {0}' -f $items.Count) -ForegroundColor Yellow
        continue
    }

    $script:lastCode = 0
    Invoke-Experiment $items[$n - 1]
    Write-Host ''
    Write-Host '  按回车返回菜单...' -ForegroundColor DarkGray
    $null = Read-Host
}
