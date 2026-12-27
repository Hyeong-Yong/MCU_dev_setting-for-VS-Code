<#
.SYNOPSIS
  Windows 새 PC 에 펌웨어 개발 환경을 설치한다.

.DESCRIPTION
  처음 쓰는 사람은 이 파일 대신 저장소 맨 위의 setup.bat 을 더블클릭한다.

  순서: 1. Git  2. Python (둘 다 최신 버전, 이미 있으면 건너뜀)  3. 나머지는 tools\setup_tools.py
  여러 번 실행해도 된다.

      powershell -ExecutionPolicy Bypass -File tools\setup_windows.ps1                제조사를 번호로 고른다
      powershell -ExecutionPolicy Bypass -File tools\setup_windows.ps1 stm32 jlink    제조사를 바로 적는다
      powershell -ExecutionPolicy Bypass -File tools\setup_windows.ps1 all            모든 제조사

  project.json 에 기본 그룹이 있으면 묻지 않고 그것을 설치한다.

.PARAMETER ToolsDir
  zip 도구를 풀 폴더. 기본 C:\Dev\Tools (공백과 한글이 없는 경로).

.PARAMETER NoBuild
  설치 뒤 첫 빌드를 하지 않는다.
#>
param(
  [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
  [string[]]$Groups = @(),
  [string]$ToolsDir = "",
  [switch]$NoBuild
)

$ErrorActionPreference = "Stop"

function Step($text) { Write-Host "`n== $text" -ForegroundColor Cyan }

function Stop-Setup($text) {
  Write-Host "`n$text" -ForegroundColor Yellow
  exit 1
}

function Find-Git {
  $cmd = Get-Command git.exe -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  $file = Get-Item "$env:ProgramFiles\Git\cmd\git.exe", "$env:LOCALAPPDATA\Programs\Git\cmd\git.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($file) { return $file.FullName }
  return $null
}

function Find-Python {
  # 이름만 있는 Microsoft Store 바로가기(WindowsApps)를 거르려고 실제로 실행해 본다
  $found = @(Get-Command python.exe, py.exe -All -ErrorAction SilentlyContinue | ForEach-Object { $_.Source })
  $found += @(Get-Item "$env:LOCALAPPDATA\Programs\Python\Python3*\python.exe", "$env:ProgramFiles\Python3*\python.exe" -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })
  foreach ($exe in $found) {
    try { $out = & $exe -c "import sys; print(int(sys.version_info >= (3, 8)))" 2>$null } catch { continue }
    if ("$out".Trim() -eq "1") { return $exe }
  }
  return $null
}

function Assert-Winget {
  if (Get-Command winget -ErrorAction SilentlyContinue) { return }
  try { Start-Process "ms-windows-store://pdp/?ProductId=9NBLGGH4NNS1" } catch { }
  Stop-Setup "winget 이 없다. 열린 Microsoft Store 에서 '앱 설치 관리자(App Installer)' 를 설치한 뒤 다시 실행한다."
}

function Install-Package($id) {
  & winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements | Out-Host
}

function Get-LatestPythonId {
  # winget 의 Python 은 3.14, 3.15 처럼 버전마다 이름이 다르다. 높은 것부터 있는지 물어본다
  foreach ($minor in 20..13) {
    & winget show --id "Python.Python.3.$minor" -e --accept-source-agreements | Out-Null
    if ($LASTEXITCODE -eq 0) { return "Python.Python.3.$minor" }
  }
  return $null
}

function Select-Groups {
  Step "어떤 제조사의 칩을 쓰나요?"
  Write-Host "   1. ST      STM32"
  Write-Host "   2. NXP     LPC, i.MX RT, MCX"
  Write-Host "   3. TI      MSPM0, Sitara, C2000"
  Write-Host "   4. AMD     Zynq-7000"
  Write-Host "   5. AMD     Zynq UltraScale+"
  Write-Host "   6. 전부"
  $names = @{ "1" = "stm32"; "2" = "nxp"; "3" = "ti"; "4" = "zynq"; "5" = "zynqmp" }
  while ($true) {
    $answer = "$(Read-Host '번호를 적고 Enter (여러 개는 띄어서, 예: 1 2)')"
    $numbers = @($answer -split '[\s,]+' | Where-Object { $_ })
    if ($numbers -contains "6") { return @("all") }
    if ($numbers.Count -gt 0 -and -not ($numbers | Where-Object { -not $names.ContainsKey($_) })) { break }
    Write-Host "   1 부터 6 까지의 번호를 적는다." -ForegroundColor Yellow
  }
  $picked = @($numbers | Select-Object -Unique | ForEach-Object { $names[$_] })
  if ("$(Read-Host 'SEGGER J-Link 를 가지고 있나요? (y/n)')".Trim() -match '^(y|Y|ㅛ)') { $picked += "jlink" }
  return $picked
}


Step "1. Git"
$git = Find-Git
if ($git) {
  Write-Host "   이미 설치되어 있다. 다음으로 넘어간다."
} else {
  Assert-Winget
  Write-Host "   최신 버전을 설치한다. '이 앱이 변경할 수 있도록 허용하시겠어요?' 가 나오면 '예' 를 누른다."
  Install-Package "Git.Git"
  if (-not (Find-Git)) { Stop-Setup "Git 을 설치하지 못했다. https://git-scm.com/downloads/win 에서 설치한 뒤 다시 실행한다." }
  Write-Host "   설치했다."
}

Step "2. Python"
$python = Find-Python
if ($python) {
  Write-Host "   이미 설치되어 있다. 다음으로 넘어간다."
} else {
  Assert-Winget
  Write-Host "   최신 버전을 찾아 설치한다."
  $id = Get-LatestPythonId
  if ($id) { Install-Package $id }
  $python = Find-Python
  if (-not $python) { Stop-Setup "Python 을 설치하지 못했다. https://www.python.org/downloads/ 에서 설치한 뒤 다시 실행한다." }
  Write-Host "   설치했다."
}

if (-not $Groups) {
  $project = Join-Path $PSScriptRoot "project.json"
  $defaults = @()
  if (Test-Path $project) { $defaults = @((Get-Content $project -Raw -Encoding UTF8 | ConvertFrom-Json).groups) }
  if ($defaults.Count -eq 0) { $Groups = @(Select-Groups) }
}

if ($ToolsDir) {
  # 다른 스크립트(gdbserver.py 등)도 같은 위치를 찾도록 사용자 환경변수로 남긴다
  $env:DEV_TOOLS_DIR = $ToolsDir
  [Environment]::SetEnvironmentVariable("DEV_TOOLS_DIR", $ToolsDir, "User")
}

Step "3. 개발 도구"
$pyArgs = @((Join-Path $PSScriptRoot "setup_tools.py"), "--install")
if (-not $NoBuild) { $pyArgs += "--build" }
if ($Groups) { $pyArgs += $Groups }
& $python @pyArgs
exit $LASTEXITCODE
