# Builds dist\SysMonPB.exe with PureBasic 6.50 x64.
#
#   .\build.ps1
#   .\build.ps1 -Zip          also packs the program and its licences for a release
#   .\build.ps1 -Compiler "D:\PureBasic\Compilers\pbcompiler.exe"
param(
  [string]$Compiler = (Join-Path $env:ProgramFiles "PureBasic\Compilers\pbcompiler.exe"),
  [switch]$Zip
)
$ErrorActionPreference = "Stop"

if (-not (Test-Path $Compiler)) {
  throw "PureBasic compiler not found: $Compiler. Pass its path with -Compiler."
}

$dist = Join-Path $PSScriptRoot "dist"
$exe  = Join-Path $dist "SysMonPB.exe"
New-Item -ItemType Directory -Force -Path $dist | Out-Null

& $Compiler (Join-Path $PSScriptRoot "src\SysMonPB.pb") /THREAD /DPIAWARE `
  /ICON (Join-Path $PSScriptRoot "assets\SysMonPB.ico") `
  /RESOURCE (Join-Path $PSScriptRoot "assets\SysMonPB.rc") `
  /QUIET /OUTPUT $exe
if ($LASTEXITCODE -ne 0) { throw "The compiler reported an error (exit code $LASTEXITCODE)." }

Write-Host "$exe ($([math]::Round((Get-Item $exe).Length / 1MB, 1)) MB)"

if ($Zip) {
  $version = (Get-Item $exe).VersionInfo.ProductVersion -replace '\.0$', ''
  $stage   = Join-Path $dist "SysMonPB"
  $archive = Join-Path $dist "SysMonPB-$version-win-x64.zip"
  New-Item -ItemType Directory -Force -Path $stage | Out-Null
  Copy-Item $exe, (Join-Path $PSScriptRoot "LICENSE.txt") $stage -Force
  Copy-Item (Join-Path $PSScriptRoot "lib\AsmUI\THIRD-PARTY.txt") $stage -Force
  Copy-Item (Join-Path $PSScriptRoot "assets\fonts\LICENSES.txt") (Join-Path $stage "FONT-LICENSES.txt") -Force
  Compress-Archive -Path $stage -DestinationPath $archive -Force
  Remove-Item $stage -Recurse
  Write-Host $archive
}
