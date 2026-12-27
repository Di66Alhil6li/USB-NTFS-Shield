$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$inputScript = Join-Path $PSScriptRoot "USB_NTFS_Shield.ps1"
$outputExe   = Join-Path $PSScriptRoot "USB_NTFS_Shield.exe"
$iconFile    = Join-Path $PSScriptRoot "shield.ico"
$versionFile = Join-Path $PSScriptRoot "version.txt"

if (-not (Test-Path $inputScript)) {
    Write-Host "[خطأ] لم يتم العثور على USB_NTFS_Shield.ps1" -ForegroundColor Red
    exit 1
}

# إغلاق أي نسخة مفتوحة من الأداة قبل البناء
Stop-Process -Name "USB_NTFS_Shield" -Force -ErrorAction SilentlyContinue

# التحقق من توفر أداة ps2exe
if (-not (Get-Command Invoke-ps2exe -ErrorAction SilentlyContinue)) {
    Write-Host "[خطأ] أداة ps2exe غير مثبّتة. نفّذ: Install-Module ps2exe -Scope CurrentUser" -ForegroundColor Red
    exit 1
}

# قراءة رقم الإصدار الحالي وزيادته تلقائياً
if (Test-Path $versionFile) {
    $rawVer = (Get-Content $versionFile -Raw).Trim()
    try {
        $v = [version]$rawVer
        $newVersion = "$($v.Major).$($v.Minor).$($v.Build).$($v.Revision + 1)"
    } catch {
        $newVersion = "1.0.0.0"
    }
} else {
    $newVersion = "1.0.0.0"
}

# حفظ رقم الإصدار الجديد في version.txt
Set-Content -Path $versionFile -Value $newVersion -NoNewline -Encoding UTF8

# إعداد معاملات البناء
$params = @{
    inputFile    = $inputScript
    outputFile   = $outputExe
    noConsole    = $true
    requireAdmin = $true
    title        = "USB NTFS Shield"
    product      = "USB NTFS Shield"
    version      = $newVersion
    copyright    = "Copyright (c) 2026 Diaa Sadiq Alhilali"
}
if (Test-Path $iconFile) {
    $params["iconFile"] = $iconFile
}

Write-Host "جاري بناء USB_NTFS_Shield.exe (الإصدار v$newVersion)..." -ForegroundColor Cyan
Invoke-ps2exe @params

if (-not (Test-Path $outputExe)) {
    Write-Host "[خطأ] فشل إنشاء الملف التنفيذي." -ForegroundColor Red
    exit 1
}

# انتظار قصير حتى ينتهي النظام أو برنامج الحماية من فحص الملف الجديد
Start-Sleep -Seconds 2

# التوقيع الرقمي تلقائياً مع إعادة المحاولة عند انشغال الملف
$cert = Get-ChildItem Cert:\CurrentUser\My -CodeSigningCert | Select-Object -First 1
if ($cert) {
    $signed = $false
    for ($i = 1; $i -le 5; $i++) {
        try {
            $sig = Set-AuthenticodeSignature -FilePath $outputExe -Certificate $cert -ErrorAction Stop
            Write-Host "تم التوقيع بنجاح! حالة التوقيع: $($sig.Status)" -ForegroundColor Green
            $signed = $true
            break
        } catch {
            Write-Host "الملف قيد الفحص، إعادة محاولة التوقيع ($i/5)..." -ForegroundColor Yellow
            Start-Sleep -Seconds 2
        }
    }
    if (-not $signed) {
        Write-Host "[تنبيه] تم البناء لكن تعذر التوقيع لأن الملف ما زال مقفلاً." -ForegroundColor Yellow
    }
} else {
    Write-Host "تم البناء بنجاح (بدون توقيع رقمي لعدم العثور على شهادة)." -ForegroundColor Yellow
}

# أرشفة نسخة في مجلد Releases مع رقم الإصدار والتاريخ
$releasesDir = Join-Path $PSScriptRoot "Releases"
if (-not (Test-Path $releasesDir)) { New-Item -Path $releasesDir -ItemType Directory | Out-Null }
$stamp = Get-Date -Format "yyyyMMdd_HHmm"
$archivePath = Join-Path $releasesDir "USB_NTFS_Shield_v${newVersion}_$stamp.exe"
Copy-Item $outputExe $archivePath -Force

Write-Host "اكتمل البناء بنجاح: $outputExe (v$newVersion)" -ForegroundColor Green