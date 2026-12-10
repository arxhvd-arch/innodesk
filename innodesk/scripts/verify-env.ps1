<#
.SYNOPSIS
  Checks this Windows PC against the toolchain InnoDesk's Windows x64 build needs.

.DESCRIPTION
  Release builds run on GitHub Actions (.github/workflows/innodesk-windows.yml), which installs the
  exact versions below. This script is for anyone building locally. It checks and reports only;
  it installs nothing.

  Versions come from upstream RustDesk 1.5.5's CI. Keep them in sync with the workflow's env block.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File innodesk\scripts\verify-env.ps1
#>
[CmdletBinding()]
param()

$Pins = [ordered]@{
  Rust     = '1.75'
  Flutter  = '3.24.5'
  LLVM     = '15.0.6'
  VcpkgCommit = '9e593bb18ea69cc5095e012465dcd675a822ed0d'
  FrbCodegen  = '1.80.1'
  CargoExpand = '1.0.95'
  MinFreeGB = 45
}

$script:Failures = 0
function Ok($m)   { Write-Host "  [ OK ] $m" -ForegroundColor Green }
function Warn($m) { Write-Host "  [WARN] $m" -ForegroundColor Yellow }
function Bad($m)  { Write-Host "  [FAIL] $m" -ForegroundColor Red; $script:Failures++ }
function Section($m) { Write-Host "`n== $m" }
function Tool($name) { Get-Command $name -ErrorAction SilentlyContinue | Select-Object -First 1 }

Section 'Windows'
$os = Get-CimInstance Win32_OperatingSystem
Ok "$($os.Caption) $($os.Version) $($os.OSArchitecture)"
$ramGB = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
if ($ramGB -ge 16) { Ok "$ramGB GB RAM" } else { Warn "$ramGB GB RAM (16 GB recommended; linking is memory-heavy)" }
$drive = (Get-Item $PSScriptRoot).PSDrive
$freeGB = [math]::Round($drive.Free / 1GB, 1)
if ($freeGB -ge $Pins.MinFreeGB) { Ok "$freeGB GB free on $($drive.Name):" } else { Bad "$freeGB GB free on $($drive.Name): (a full build needs about $($Pins.MinFreeGB) GB: vcpkg, Rust target, Flutter)" }

Section 'Visual Studio C++ build tools and Windows SDK'
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
if (Test-Path $vswhere) {
  $vs = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property displayName
  if ($vs) { Ok $vs } else { Bad 'Visual Studio / Build Tools found, but without "Desktop development with C++"' }
} else { Bad 'Visual Studio Build Tools not installed' }
$sdk = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\Include" -ErrorAction SilentlyContinue | Sort-Object Name | Select-Object -Last 1
if ($sdk) { Ok "Windows SDK $($sdk.Name)" } else { Bad 'Windows 10/11 SDK not found' }

Section 'Git'
if (Tool git) { Ok (git --version) } else { Bad 'git not found' }
$repo = Resolve-Path (Join-Path $PSScriptRoot '..\..')
if (Test-Path (Join-Path $repo 'libs\hbb_common\Cargo.toml')) { Ok 'submodule libs/hbb_common initialised' } else { Bad 'submodules missing: git submodule update --init --recursive' }

Section "Rust $($Pins.Rust) (MSVC)"
if (Tool rustup) {
  $tc = rustup toolchain list 2>$null
  if ($tc -match "^$([regex]::Escape($Pins.Rust))(\.\d+)?-x86_64-pc-windows-msvc") { Ok "toolchain $($Pins.Rust) installed" } else { Bad "rustup toolchain install $($Pins.Rust)-x86_64-pc-windows-msvc" }
} else { Bad 'rustup not installed (https://rustup.rs)' }
foreach ($c in @(@('cargo-expand', $Pins.CargoExpand), @('flutter_rust_bridge_codegen', $Pins.FrbCodegen))) {
  if (Tool $c[0]) { Ok "$($c[0]) present (required version $($c[1]))" } else { Warn "$($c[0]) $($c[1]) missing: needed only to regenerate the Flutter-Rust bridge (CI does this)" }
}

Section "LLVM / Clang $($Pins.LLVM)"
$libclang = if ($env:LIBCLANG_PATH) { Join-Path $env:LIBCLANG_PATH 'libclang.dll' } else { 'C:\Program Files\LLVM\bin\libclang.dll' }
if (Test-Path $libclang) {
  $clang = Join-Path (Split-Path $libclang) 'clang.exe'
  $ver = if (Test-Path $clang) { (& $clang --version | Select-Object -First 1) } else { 'version unknown' }
  if ($ver -match [regex]::Escape($Pins.LLVM)) { Ok $ver } else { Warn "$ver (CI uses $($Pins.LLVM))" }
} else { Bad "libclang.dll not found (install LLVM $($Pins.LLVM), set LIBCLANG_PATH)" }

Section "Flutter $($Pins.Flutter)"
if (Tool flutter) {
  $flutterRoot = Split-Path (Split-Path (Tool flutter).Source)
  $vfile = Join-Path $flutterRoot 'bin\cache\flutter.version.json'
  $fv = if (Test-Path $vfile) { (Get-Content $vfile -Raw | ConvertFrom-Json).frameworkVersion } else { '?' }
  if ($fv -eq $Pins.Flutter) { Ok "Flutter $fv at $flutterRoot" }
  else { Bad "Flutter $fv on PATH at $flutterRoot; the x64 build needs $($Pins.Flutter) (install it side by side, put it first on PATH for builds)" }
  $engine = Join-Path $flutterRoot 'bin\cache\artifacts\engine\windows-x64-release'
  Warn "the release build also needs RustDesk's patched engine in $engine (see workflow step 'Replace engine')"
} else { Bad 'flutter not on PATH' }

Section 'vcpkg'
if ($env:VCPKG_ROOT -and (Test-Path (Join-Path $env:VCPKG_ROOT 'vcpkg.exe'))) {
  $head = git -C $env:VCPKG_ROOT rev-parse HEAD 2>$null
  if ($head -eq $Pins.VcpkgCommit) { Ok "vcpkg at pinned commit" } else { Warn "vcpkg at $head, pinned $($Pins.VcpkgCommit)" }
  if (Test-Path (Join-Path $env:VCPKG_ROOT 'installed\x64-windows-static\lib\vpx.lib')) { Ok 'x64-windows-static libraries installed' } else { Warn "run: vcpkg install --triplet x64-windows-static (from the repository root)" }
} else { Bad 'VCPKG_ROOT not set or vcpkg.exe missing' }

Section 'Python'
if (Tool python) { Ok (python --version) } else { Bad 'python 3 not found (build.py)' }

Write-Host ''
if ($script:Failures -eq 0) { Write-Host 'Environment ready for a local build.' -ForegroundColor Green; exit 0 }
Write-Host "$($script:Failures) blocking item(s). Release builds still work on GitHub Actions." -ForegroundColor Yellow
exit 1
