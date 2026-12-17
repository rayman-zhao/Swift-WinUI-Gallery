# build-msix.ps1 - Swift WinUI Gallery MSIX Build Script
# One run from `swift build` to the finished MSIX: build, stage, strip, index resources, pack

param(
    [string]$ProjectRoot = (Split-Path $PSScriptRoot -Parent),
    [string]$BuildConfig = "release",
    [string]$OutputName = "Gallery",
    [string]$BuildOutputName = "SwiftWinUIGallery"
)

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "      Swift WinUI Gallery MSIX Builder  " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# ====================================================================================
# HELPER FUNCTIONS
# ====================================================================================

function Find-SwiftRuntime {
    Write-Host "[INFO] Searching for Swift installation..." -ForegroundColor Cyan

    $runtimesBase = "$env:LOCALAPPDATA\Programs\Swift\Runtimes"
    if (Test-Path $runtimesBase) {
        $runtimeVersions = Get-ChildItem -Path $runtimesBase -Directory -ErrorAction SilentlyContinue |
                          Sort-Object Name -Descending
        if ($runtimeVersions) {
            $latestRuntime = $runtimeVersions[0]
            $binPath = Join-Path $latestRuntime.FullName "usr\bin"
            if (Test-Path $binPath) {
                Write-Host "[OK] Found Swift Runtime: $($latestRuntime.Name)" -ForegroundColor Green
                Write-Host "     Path: $binPath" -ForegroundColor Gray
                return $binPath
            }
        }
    }

    return $null
}

function Test-RequiredFile {
    param(
        [string]$FilePath,
        [string]$Description,
        [string]$Suggestion = ""
    )

    if (-not (Test-Path $FilePath)) {
        Write-Host ""
        Write-Host "  [ERROR] $Description not found!" -ForegroundColor Red
        Write-Host "          Expected: $FilePath" -ForegroundColor Yellow
        if ($Suggestion) {
            Write-Host ""
            Write-Host "  Suggestion:" -ForegroundColor Cyan
            Write-Host "  $Suggestion" -ForegroundColor White
        }
        Write-Host ""
        return $false
    }
    return $true
}

function Find-SdkTool {
    param(
        [string]$Name
    )

    $tool = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\*\x64\$Name.exe" -ErrorAction SilentlyContinue |
            Sort-Object -Property FullName -Descending |
            Select-Object -First 1

    if (-not $tool) {
        Write-Host ""
        Write-Host "  [ERROR] $Name.exe not found!" -ForegroundColor Red
        Write-Host ""
        Write-Host "  Please install Windows SDK from:" -ForegroundColor Cyan
        Write-Host "  https://developer.microsoft.com/windows/downloads/windows-sdk/" -ForegroundColor White
        Write-Host ""
        exit 1
    }

    $sdkVersion = ($tool.FullName -split '\\')[-3]
    Write-Host "  [INFO] Using Windows SDK: $sdkVersion" -ForegroundColor Cyan
    return $tool.FullName
}

# ====================================================================================
# CONFIGURATION
# ====================================================================================

$BuildDir = Join-Path $ProjectRoot ".build\$BuildConfig"
$PackageRoot = Join-Path $PSScriptRoot "package"
$OutputDir = Join-Path $PSScriptRoot "output"
$BundleName = "Swift-WinUI-Gallery_$BuildOutputName.bundle"

$SwiftRuntimeBinPath = Find-SwiftRuntime

if (-not $SwiftRuntimeBinPath) {
    Write-Host ""
    Write-Host "  [ERROR] Swift installation not found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "  Searched locations:" -ForegroundColor Yellow
    Write-Host "  - %LOCALAPPDATA%\Programs\Swift\Runtimes" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  Please install Swift for Windows from:" -ForegroundColor Cyan
    Write-Host "  https://www.swift.org/download/" -ForegroundColor White
    Write-Host ""
    exit 1
}

Write-Host ""

# ====================================================================================
# STEP 1: Build
# ====================================================================================
Write-Host "[STEP 1/12] Building Swift ($BuildConfig)" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Gray

$ExePath = Join-Path $BuildDir "$BuildOutputName.exe"

# 版本号只写在 AppVer.h 里：每次打包先用 rc.exe 把 App.rc 连同它重新编译成 App.res，
# 包里的版本信息就不会落后于头文件
$rc = Find-SdkTool "rc"
$rcSdkVersion = ($rc -split '\\')[-3]
$rcIncludes = "um", "shared", "ucrt" | ForEach-Object { Join-Path "${env:ProgramFiles(x86)}\Windows Kits\10\Include\$rcSdkVersion" $_ }
$ResDir = Join-Path $ProjectRoot "Sources\App\Assets\RC"
& $rc /nologo /I $rcIncludes[0] /I $rcIncludes[1] /I $rcIncludes[2] /fo "$ResDir\App.res" "$ResDir\App.rc"

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "  [ERROR] rc.exe failed (Exit code: $LASTEXITCODE)" -ForegroundColor Red
    exit 1
}
Write-Host "  [OK] Compiled App.res"

# App.res 经 .unsafeFlags 传给链接器，SwiftPM 不跟踪它：改了 .res 不会触发重链接。
# 先删掉上一次的 exe 强制重新链接，包里的图标与版本信息才跟得上 App.res
if (Test-Path $ExePath) {
    Remove-Item $ExePath -Force
}

Push-Location $ProjectRoot
try {
    & swift build -c $BuildConfig
} finally {
    Pop-Location
}

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "  [ERROR] swift build failed (Exit code: $LASTEXITCODE)" -ForegroundColor Red
    exit 1
}
Write-Host ""
Write-Host "  [OK] Built: $BuildOutputName.exe" -ForegroundColor Green
Write-Host ""

# ====================================================================================
# STEP 2: Clean and Setup
# ====================================================================================
Write-Host "[STEP 2/12] Cleaning and Setup" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Gray

if (Test-Path $PackageRoot) {
    Remove-Item $PackageRoot -Recurse -Force
    Write-Host "  [OK] Cleaned package directory" -ForegroundColor Green
}

if (Test-Path $OutputDir) {
    Remove-Item $OutputDir -Recurse -Force
    Write-Host "  [OK] Cleaned output directory" -ForegroundColor Green
}

New-Item -ItemType Directory -Path $PackageRoot -Force | Out-Null
New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
Write-Host "  [OK] Created directories" -ForegroundColor Green
Write-Host ""

# ====================================================================================
# STEP 3: Copy Executable
# ====================================================================================
Write-Host "[STEP 3/12] Copying Executable" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Gray

if (-not (Test-RequiredFile $ExePath "Executable" "Run: swift build -c $BuildConfig")) {
    exit 1
}

Copy-Item $ExePath $PackageRoot -Force
$exeSize = (Get-Item (Join-Path $PackageRoot "$BuildOutputName.exe")).Length
Write-Host "  [OK] Copied: $BuildOutputName.exe" -ForegroundColor Green
Write-Host "       Size: $([math]::Round($exeSize/1MB, 2)) MB" -ForegroundColor Gray
Write-Host ""

# ====================================================================================
# STEP 3.5: Strip Executable
# ====================================================================================
Write-Host "[STEP 3.5/12] Stripping Executable" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Gray

# SwiftPM 的 release 构建照样带调试信息：编译带 -g（DWARF），链接带 -debug:dwarf（把 COFF 符号表嵌进镜像），
# 调试节和符号表合起来比程序本体还大。它们运行时都不占内存，只占包的体积。只剥包里这一份，
# .build 下的产物仍带符号，留给 LLDB 调 release 版用
$strip = Join-Path (Split-Path (Get-Command swiftc.exe).Path) "llvm-strip.exe"
if (-not (Test-RequiredFile $strip "llvm-strip.exe" "It ships in the Swift toolchain next to swiftc.exe")) {
    exit 1
}

$stagedExe = Join-Path $PackageRoot "$BuildOutputName.exe"
& $strip -s $stagedExe

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "  [ERROR] llvm-strip failed (Exit code: $LASTEXITCODE)" -ForegroundColor Red
    exit 1
}
$strippedSize = (Get-Item $stagedExe).Length
Write-Host "  [OK] Stripped: $BuildOutputName.exe" -ForegroundColor Green
Write-Host "       Size: $([math]::Round($exeSize/1MB, 2)) MB -> $([math]::Round($strippedSize/1MB, 2)) MB" -ForegroundColor Gray
Write-Host ""

# ====================================================================================
# STEP 4: Copy assets files
# ====================================================================================
Write-Host "[STEP 4/12] Copying assets files" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Gray

$assetsDir = Join-Path $PSScriptRoot "assets"
if (-not (Test-Path $assetsDir)) {
    Write-Host "  [ERROR] Assets files directory not found" -ForegroundColor Red
    Write-Host "         Path: $assetsDir" -ForegroundColor Gray
    Write-Host "         Generate it first: py MSIX/logo/generate.py" -ForegroundColor Gray
    exit 1
}

Copy-Item -Path $assetsDir -Destination (Join-Path $PackageRoot "assets") -Recurse -Force

$assetsFiles = Get-ChildItem -Path $assetsDir -Recurse -File
$assetsSize = ($assetsFiles | Measure-Object -Property Length -Sum).Sum
Write-Host "  [OK] Copied assets files directory" -ForegroundColor Green
Write-Host "       Files: $($assetsFiles.Count)" -ForegroundColor Gray
Write-Host "       Size: $([math]::Round($assetsSize/1KB, 2)) KB" -ForegroundColor Gray
Write-Host ""

# ====================================================================================
# STEP 5: Copy runtime files
# ====================================================================================
Write-Host "[STEP 5/12] Copying runtime files" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Gray

# 外置清单：Release 构建的每显示器 DPI 感知全靠它（Debug 构建由投影初始化时的代码设置）
$runtimeDir = Join-Path $PSScriptRoot "runtimes"
if (-not (Test-Path $runtimeDir)) {
    Write-Host "  [ERROR] Runtime files directory not found" -ForegroundColor Red
    Write-Host "         Path: $runtimeDir" -ForegroundColor Gray
    exit 1
}

Copy-Item -Path "$runtimeDir\*" -Destination $PackageRoot -Recurse -Force

$runtimeFiles = Get-ChildItem -Path $runtimeDir -Recurse -File
Write-Host "  [OK] Copied runtime files directory" -ForegroundColor Green
Write-Host "       Files: $($runtimeFiles.Count)" -ForegroundColor Gray

# WebView2 的两个 DLL 不由 exe 导入：WinUI 的 WebView2 控件用到时按文件名从包根加载 Microsoft.Web.WebView2.Core.dll，
# 不去 bundle 里找。它们随 swift-webview2 的资源包按架构分发，这里只取 x64 这一份放到包根
$WebView2Dir = Join-Path $BuildDir "swift-webview2_WebView2Core.bundle\x64"
foreach ($dll in "WebView2Loader.dll", "Microsoft.Web.WebView2.Core.dll") {
    if (-not (Test-RequiredFile (Join-Path $WebView2Dir $dll) $dll "Run: swift build -c $BuildConfig")) {
        exit 1
    }

    Copy-Item (Join-Path $WebView2Dir $dll) $PackageRoot -Force
}
Write-Host "  [OK] Copied WebView2 DLLs" -ForegroundColor Green
Write-Host ""

# ====================================================================================
# STEP 6: Copy SPM Bundle Directory
# ====================================================================================
Write-Host "[STEP 6/12] Copying SPM Bundle Directory" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Gray

$SPMBundleDir = Join-Path $BuildDir $BundleName
if (-not (Test-Path $SPMBundleDir)) {
    Write-Host "  [ERROR] SPM bundle directory not found" -ForegroundColor Red
    Write-Host "         Path: $SPMBundleDir" -ForegroundColor Gray
    exit 1
}

Copy-Item -Path $SPMBundleDir -Destination (Join-Path $PackageRoot $BundleName) -Recurse -Force

$resourceFiles = Get-ChildItem -Path (Join-Path $PackageRoot $BundleName) -Recurse -File
$resourceSize = ($resourceFiles | Measure-Object -Property Length -Sum).Sum
Write-Host "  [OK] Copied SPM bundle directory" -ForegroundColor Green
Write-Host "       Files: $($resourceFiles.Count)" -ForegroundColor Gray
Write-Host "       Size: $([math]::Round($resourceSize/1KB, 2)) KB" -ForegroundColor Gray
Write-Host ""

# ====================================================================================
# STEP 7: Copy Windows App SDK Bundle
# ====================================================================================
Write-Host "[STEP 7/12] Copying Windows App SDK Bundle" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Gray

# 有包标识的进程启动时不需要 Bootstrap，但 WindowsAppRuntimeInitializer 在 deinit 里无条件
# 访问这个 lazy 句柄，找不到 Microsoft.WindowsAppRuntime.Bootstrap.dll 就 preconditionFailure，
# 应用每次退出都会崩溃。bundle 里按架构分目录（x64\、arm64\），这里打的是 x64 构建产物
$WinAppSDKBundleName = "swift-windowsappsdk_CWinAppSDK.bundle"
$WinAppSDKBundleDir = Join-Path $BuildDir $WinAppSDKBundleName
if (-not (Test-Path (Join-Path $WinAppSDKBundleDir "x64\Microsoft.WindowsAppRuntime.Bootstrap.dll"))) {
    Write-Host "  [ERROR] Windows App SDK bundle not found" -ForegroundColor Red
    Write-Host "         Path: $WinAppSDKBundleDir" -ForegroundColor Gray
    exit 1
}

Copy-Item -Path $WinAppSDKBundleDir -Destination (Join-Path $PackageRoot $WinAppSDKBundleName) -Recurse -Force
Write-Host "  [OK] Copied Windows App SDK bundle" -ForegroundColor Green
Write-Host ""

# Win2D 的实现 DLL 也不由 exe 导入：swift-win2d 在第一次激活 Microsoft.Graphics.Canvas 的类时从它的资源包里
# 按架构加载。包里少了这个 bundle，ContentIsland 示例一按 Load model 就 preconditionFailure
$Win2DBundleName = "swift-win2d_Win2D.bundle"
$Win2DBundleDir = Join-Path $BuildDir $Win2DBundleName
if (-not (Test-Path (Join-Path $Win2DBundleDir "x64\Microsoft.Graphics.Canvas.dll"))) {
    Write-Host "  [ERROR] Win2D bundle not found" -ForegroundColor Red
    Write-Host "         Path: $Win2DBundleDir" -ForegroundColor Gray
    exit 1
}

Copy-Item -Path $Win2DBundleDir -Destination (Join-Path $PackageRoot $Win2DBundleName) -Recurse -Force
Write-Host "  [OK] Copied Win2D bundle" -ForegroundColor Green
Write-Host ""

# ====================================================================================
# STEP 8: Copy Swift Runtime DLLs
# ====================================================================================
Write-Host "[STEP 8/12] Copying Swift Runtime DLLs" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Gray

$allSwiftDlls = Get-ChildItem -Path $SwiftRuntimeBinPath -Filter "*.dll" -ErrorAction SilentlyContinue
if (-not $allSwiftDlls) {
    Write-Host "  [ERROR] No DLLs found in: $SwiftRuntimeBinPath" -ForegroundColor Red
    Write-Host "          Swift installation may be corrupted" -ForegroundColor Yellow
    exit 1
}

$totalSwiftDllSize = 0

foreach ($dll in $allSwiftDlls) {
    Copy-Item $dll.FullName $PackageRoot -Force
    $totalSwiftDllSize += $dll.Length
}

Write-Host "  [OK] Copied $($allSwiftDlls.Count) DLLs" -ForegroundColor Green
Write-Host "       Size: $([math]::Round($totalSwiftDllSize/1MB, 2)) MB" -ForegroundColor Gray
Write-Host ""

# ====================================================================================
# STEP 9: Copy Manifest
# ====================================================================================
Write-Host "[STEP 9/12] Copying Manifest" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Gray

$manifestSource = Join-Path $PSScriptRoot "AppxManifest.xml"
if (-not (Test-RequiredFile $manifestSource "AppxManifest.xml" "Missing AppxManifest.xml in script root directory")) {
    exit 1
}

Copy-Item $manifestSource $PackageRoot -Force
Write-Host "  [OK] Copied: AppxManifest.xml" -ForegroundColor Green

$verHeaderPath = Join-Path $ProjectRoot "Sources\App\Assets\RC\AppVer.h"
if (-not (Test-RequiredFile $verHeaderPath "AppVer.h" "Missing AppVer.h")) {
    exit 1
}

$verContent = Get-Content $verHeaderPath -Raw
$verMajor = if ($verContent -match '#define\s+VER_MAJOR\s+(\d+)') { $matches[1] } else { $null }
$verMinor = if ($verContent -match '#define\s+VER_MINOR\s+(\d+)') { $matches[1] } else { $null }
$verBuild = if ($verContent -match '#define\s+VER_BUILD\s+(\d+)') { $matches[1] } else { $null }
$verRevision = if ($verContent -match '#define\s+VER_REVISION\s+(\d+)') { $matches[1] } else { $null }
if (-not ($verMajor -and $verMinor -and $verBuild -and $verRevision)) {
    Write-Host "  [ERROR] Could not parse version from AppVer.h" -ForegroundColor Red
    exit 1
}

$v = "$verMajor.$verMinor.$verBuild.0" # MS Store required revision must be 0

$manifestDest = Join-Path $PackageRoot "AppxManifest.xml"
$xml = Get-Content $manifestDest -Raw
$xml = $xml -replace 'Version="0.0.0.0"', "Version=""$v"""
Set-Content -Path $manifestDest -Value $xml -NoNewline

Write-Host "  [OK] Updated Version: $v" -ForegroundColor Green
Write-Host ""

# ====================================================================================
# STEP 10: Package Summary
# ====================================================================================
Write-Host "[STEP 10/12] Package Summary" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Gray

$allFiles = Get-ChildItem $PackageRoot -Recurse -File
$totalSize = ($allFiles | Measure-Object -Property Length -Sum).Sum

Write-Host "  Package Contents:" -ForegroundColor Cyan
Write-Host "    - $BuildOutputName.exe (stripped): $([math]::Round($strippedSize/1MB, 2)) MB" -ForegroundColor White
Write-Host "    - SPM Bundle: $($resourceFiles.Count) files ($([math]::Round($resourceSize/1KB, 2)) KB)" -ForegroundColor White
Write-Host "    - Windows App SDK Bundle: x64\Microsoft.WindowsAppRuntime.Bootstrap.dll" -ForegroundColor White
Write-Host "    - Win2D Bundle: x64\Microsoft.Graphics.Canvas.dll" -ForegroundColor White
Write-Host "    - WebView2 DLLs: WebView2Loader.dll, Microsoft.Web.WebView2.Core.dll" -ForegroundColor White
Write-Host "    - Swift Runtime DLLs: $($allSwiftDlls.Count) files ($([math]::Round($totalSwiftDllSize/1MB, 2)) MB)" -ForegroundColor White
Write-Host ""
Write-Host "  Total: $($allFiles.Count) files" -ForegroundColor White
Write-Host "  Total Size: $([math]::Round($totalSize/1MB, 2)) MB" -ForegroundColor White
Write-Host ""

# ====================================================================================
# STEP 11: Create Pri Resource Index
# ====================================================================================
Write-Host "[STEP 11/12] Creating Pri Resource Index" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Gray

$makepri = Find-SdkTool "makepri"

# priconfig 放包外：留在包根会被 makepri 一起索引成 Files/priconfig.xml
$priconfig = Join-Path $OutputDir "priconfig.xml"
& $makepri createconfig /cf $priconfig /dq en-US 2>&1 | Out-Null

if ($LASTEXITCODE -ne 0) {
    Write-Host "  [ERROR] Resource config failed (Exit code: $LASTEXITCODE)" -ForegroundColor Red
    Write-Host "          Run makepri manually for detailed error:" -ForegroundColor Yellow
    Write-Host "          & ""$makepri"" createconfig /cf ""$priconfig"" /dq en-US" -ForegroundColor Gray
    exit 1
}
Write-Host "  [OK] Resource config created successfully" -ForegroundColor Green

# 清空 autoResourcePackage（Language/Scale/DXFeatureLevel）：createconfig 默认会按它们把候选
# 拆进 resources.language-*/scale-*.pri 卫星，而 shell 解析清单里的资源引用只读主
# resources.pri——实测卫星不被合并（Ruslan 上 zh 系统回落 en-US 默认）。清空后图标的
# 各缩放档都收进这一个 pri。
$priconfigText = [IO.File]::ReadAllText($priconfig)
$priconfigText = [regex]::Replace($priconfigText, '<packaging>.*?</packaging>', '<packaging />', 'Singleline')
[IO.File]::WriteAllText($priconfig, $priconfigText)

$manifest = Join-Path $PackageRoot "AppxManifest.xml"
$pri = Join-Path $PackageRoot "resources.pri"
& $makepri new /pr $PackageRoot /cf $priconfig /mn $manifest /of $pri /o 2>&1 | Out-Null

if ($LASTEXITCODE -ne 0) {
    Write-Host "  [ERROR] Resource index failed (Exit code: $LASTEXITCODE)" -ForegroundColor Red
    Write-Host "          Run makepri manually for detailed error:" -ForegroundColor Yellow
    Write-Host "          & ""$makepri"" new /pr ""$PackageRoot"" /cf ""$priconfig"" /mn ""$manifest"" /of ""$pri"" /o" -ForegroundColor Gray
    exit 1
}
Write-Host "  [OK] Resource index created successfully" -ForegroundColor Green
Write-Host "       Size: $([math]::Round((Get-Item $pri).Length/1KB, 2)) KB" -ForegroundColor Gray

Remove-Item $priconfig
Remove-Item "$PackageRoot\resources.scale-*.pri" -ErrorAction SilentlyContinue
Remove-Item "$PackageRoot\resources*.map.txt" -ErrorAction SilentlyContinue
Write-Host ""

# ====================================================================================
# STEP 12: Create MSIX Package
# ====================================================================================
Write-Host "[STEP 12/12] Creating MSIX Package" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Gray

$makeappx = Find-SdkTool "makeappx"

$msixPath = Join-Path $OutputDir "$OutputName.msix"
Write-Host "  [INFO] Creating MSIX package..." -ForegroundColor Cyan
Write-Host "         This may take a while due to large size..." -ForegroundColor DarkGray
Write-Host ""

& $makeappx pack /d "$PackageRoot" /p "$msixPath" /o 2>&1 | Out-Null

if ($LASTEXITCODE -ne 0) {
    Write-Host "  [ERROR] MSIX packaging failed (Exit code: $LASTEXITCODE)" -ForegroundColor Red
    Write-Host "          Run makeappx manually for detailed error:" -ForegroundColor Yellow
    Write-Host "          & ""$makeappx"" pack /d ""$PackageRoot"" /p ""$msixPath"" /o" -ForegroundColor Gray
    exit 1
}
Write-Host "  [OK] MSIX package created successfully" -ForegroundColor Green
Write-Host ""

# ====================================================================================
# Final Summary
# ====================================================================================
$msixSize = (Get-Item $msixPath).Length

Write-Host "========================================" -ForegroundColor Green
Write-Host "  BUILD COMPLETE!                       " -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

Write-Host "OUTPUT FILES:" -ForegroundColor Yellow
Write-Host "  MSIX Package: $msixPath" -ForegroundColor White
Write-Host "  Version:      $v" -ForegroundColor White
Write-Host "  Size:         $([math]::Round($msixSize/1MB, 2)) MB" -ForegroundColor Gray
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  INSTALLATION INSTRUCTIONS             " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "[STEP 1] Uninstall old version (if exists)" -ForegroundColor Yellow
Write-Host "  Get-AppxPackage *$BuildOutputName* | Remove-AppxPackage" -ForegroundColor White
Write-Host ""

Write-Host "[STEP 2] Sign the package (MANUAL)" -ForegroundColor Yellow
Write-Host "  The package is not signed. The Store requires a signature from the" -ForegroundColor White
Write-Host "  certificate whose subject is the manifest Publisher:" -ForegroundColor White
Write-Host "  signtool sign /fd SHA256 /sha1 <thumbprint> `"$msixPath`"" -ForegroundColor White
Write-Host ""

Write-Host "[STEP 3] Install Application (MANUAL)" -ForegroundColor Yellow
Write-Host "  Add-AppxPackage `"$msixPath`"" -ForegroundColor White
Write-Host ""

Write-Host "[STEP 4] Launch from Start Menu" -ForegroundColor Yellow
Write-Host "  Search: 'Swift WinUI Gallery'" -ForegroundColor White
Write-Host ""
