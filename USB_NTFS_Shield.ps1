Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# طلب صلاحيات المسؤول تلقائياً (Auto-Elevate) عند الحاجة
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    try {
        Start-Process -FilePath "powershell.exe" `
            -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$PSCommandPath`"" `
            -Verb RunAs
    } catch {
        # في حال ضغط المستخدم على "لا" في نافذة الصلاحيات يتم الإغلاق بهدوء
    }
    exit
}

# إعداد النافذة الرئيسية
$form = New-Object System.Windows.Forms.Form
$form.Text = "أداة تنظيف وتحصين الفلاشة (NTFS Shield)"
$form.Size = New-Object System.Drawing.Size(500, 585)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false
$form.RightToLeft = "Yes"
$form.RightToLeftLayout = $true
$form.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#0F172A")
$form.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#F8FAFC")

# تعيين خط IBM Plex Sans Arabic مع خط احتياطي تلقائي
$installedFonts = (New-Object System.Drawing.Text.InstalledFontCollection).Families.Name
$fontFamily = if ($installedFonts -contains "IBM Plex Sans Arabic") { "IBM Plex Sans Arabic" } else { "Segoe UI" }
$form.Font = New-Object System.Drawing.Font($fontFamily, 9.5)

# تطبيق الأيقونة على شريط النافذة وشريط المهام
try {
    $exePath = [System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName
    if ($exePath -like "*powershell*.exe" -and $PSScriptRoot -and (Test-Path "$PSScriptRoot\shield.ico")) {
        $form.Icon = New-Object System.Drawing.Icon("$PSScriptRoot\shield.ico")
    } else {
        $form.Icon = [System.Drawing.Icon]::ExtractAssociatedIcon($exePath)
    }
} catch {}

# عنوان القائمة
$lblDrive = New-Object System.Windows.Forms.Label
$lblDrive.Text = "اختر الفلاشة المتصلة:"
$lblDrive.Location = New-Object System.Drawing.Point(20, 20)
$lblDrive.Size = New-Object System.Drawing.Size(200, 25)
$form.Controls.Add($lblDrive)

# قائمة الفلاشات
$cmbDrives = New-Object System.Windows.Forms.ComboBox
$cmbDrives.Location = New-Object System.Drawing.Point(20, 50)
$cmbDrives.Size = New-Object System.Drawing.Size(340, 30)
$cmbDrives.DropDownStyle = "DropDownList"
$cmbDrives.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#1E293B")
$cmbDrives.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#F8FAFC")
$form.Controls.Add($cmbDrives)

# زر تحديث القائمة
$btnRefresh = New-Object System.Windows.Forms.Button
$btnRefresh.Text = "تحديث"
$btnRefresh.Location = New-Object System.Drawing.Point(370, 49)
$btnRefresh.Size = New-Object System.Drawing.Size(90, 30)
$btnRefresh.FlatStyle = "Flat"
$btnRefresh.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#334155")
$btnRefresh.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#00E5FF")
$form.Controls.Add($btnRefresh)

# دالة مساعدة لإنشاء الأزرار
function New-ActionButton($text, $x, $y, $w, $h, $bgHex) {
    $btn = New-Object System.Windows.Forms.Button
    $btn.Text = $text
    $btn.Location = New-Object System.Drawing.Point($x, $y)
    $btn.Size = New-Object System.Drawing.Size($w, $h)
    $btn.FlatStyle = "Flat"
    $btn.FlatAppearance.BorderSize = 0
    $btn.BackColor = [System.Drawing.ColorTranslator]::FromHtml($bgHex)
    $btn.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#F8FAFC")
    $btn.Cursor = [System.Windows.Forms.Cursors]::Hand
    return $btn
}

# أزرار عمليات NTFS والتنظيف
$btnCleanProtect = New-ActionButton "تنظيف + تحصين NTFS (موصى به)" 20 100 440 42 "#52338D"
$btnCleanOnly    = New-ActionButton "تنظيف وإظهار المخفي فقط" 20 152 215 38 "#1E293B"
$btnProtectOnly  = New-ActionButton "تحصين NTFS فقط" 245 152 215 38 "#1E293B"
$btnUnprotect    = New-ActionButton "إلغاء تحصين NTFS (إرجاع الكتابة)" 20 200 440 36 "#334155"

# أزرار القفل الكامل للقراءة فقط عبر Diskpart
$btnLockRO       = New-ActionButton "قفل كامل للقراءة فقط (Diskpart)" 20 246 215 38 "#0E7490"
$btnUnlockRO     = New-ActionButton "فك القفل الكامل (Diskpart)" 245 246 215 38 "#334155"

# زر التهيئة الذكية
$btnFormat       = New-ActionButton "تهيئة الفلاشة (NTFS) + إعادة التحصين" 20 296 440 38 "#991B1B"

# زر قياس سرعة القراءة والكتابة
$btnSpeedTest    = New-ActionButton "قياس سرعة القراءة والكتابة (50 MB)" 20 344 440 38 "#0F766E"

$form.Controls.AddRange(@($btnCleanProtect, $btnCleanOnly, $btnProtectOnly, $btnUnprotect, $btnLockRO, $btnUnlockRO, $btnFormat, $btnSpeedTest))

# مربع سجل العمليات
$txtLog = New-Object System.Windows.Forms.TextBox
$txtLog.Location = New-Object System.Drawing.Point(20, 394)
$txtLog.Size = New-Object System.Drawing.Size(440, 130)
$txtLog.Multiline = $true
$txtLog.ReadOnly = $true
$txtLog.ScrollBars = "Vertical"
$txtLog.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#020617")
$txtLog.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#00E5FF")
$form.Controls.Add($txtLog)

function Write-Log($msg) {
    $time = (Get-Date).ToString("HH:mm:ss")
    $txtLog.AppendText("[$time] $msg`r`n")
}

# دالة تشفير الرمز بـ SHA-256 لعدم حفظه كنص صريح
function Get-PinHash([string]$pin) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($pin)
    $hashBytes = $sha.ComputeHash($bytes)
    $sha.Dispose()
    return ([System.BitConverter]::ToString($hashBytes) -replace '-', '')
}

# نافذة التحقق من رمز القفل الحالي للفلاشة
function Show-VerifyPinDialog($drive) {
    $pinForm = New-Object System.Windows.Forms.Form
    $pinForm.Text = "الفلاشة محمية برمز قفل"
    $pinForm.Size = New-Object System.Drawing.Size(360, 180)
    $pinForm.StartPosition = "CenterParent"
    $pinForm.FormBorderStyle = "FixedDialog"
    $pinForm.MaximizeBox = $false
    $pinForm.MinimizeBox = $false
    $pinForm.RightToLeft = "Yes"
    $pinForm.RightToLeftLayout = $true
    $pinForm.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#0F172A")
    $pinForm.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#F8FAFC")
    $pinForm.Font = $form.Font

    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = "أدخل رمز القفل (PIN) المعيّن للفلاشة ($drive):"
    $lbl.Location = New-Object System.Drawing.Point(20, 18)
    $lbl.Size = New-Object System.Drawing.Size(300, 25)
    $pinForm.Controls.Add($lbl)

    $txtPin = New-Object System.Windows.Forms.TextBox
    $txtPin.Location = New-Object System.Drawing.Point(20, 48)
    $txtPin.Size = New-Object System.Drawing.Size(300, 30)
    $txtPin.UseSystemPasswordChar = $true
    $txtPin.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#1E293B")
    $txtPin.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#F8FAFC")
    $pinForm.Controls.Add($txtPin)

    $btnOk = New-ActionButton "تحقق" 20 94 145 34 "#52338D"
    $btnOk.DialogResult = [System.Windows.Forms.DialogResult]::OK
    $btnCancel = New-ActionButton "إلغاء" 175 94 145 34 "#334155"
    $btnCancel.DialogResult = [System.Windows.Forms.DialogResult]::Cancel

    $pinForm.Controls.AddRange(@($btnOk, $btnCancel))
    $pinForm.AcceptButton = $btnOk
    $pinForm.CancelButton = $btnCancel

    if ($pinForm.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK) {
        return $txtPin.Text
    }
    return $null
}

# نافذة إعدادات التهيئة: إعادة التسمية + رمز القفل + خيار القفل التلقائي بعد التهيئة
function Show-FormatOptionsDialog($currentLabel) {
    $optForm = New-Object System.Windows.Forms.Form
    $optForm.Text = "إعدادات التهيئة وإعادة التسمية"
    $optForm.Size = New-Object System.Drawing.Size(390, 315)
    $optForm.StartPosition = "CenterParent"
    $optForm.FormBorderStyle = "FixedDialog"
    $optForm.MaximizeBox = $false
    $optForm.MinimizeBox = $false
    $optForm.RightToLeft = "Yes"
    $optForm.RightToLeftLayout = $true
    $optForm.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#0F172A")
    $optForm.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#F8FAFC")
    $optForm.Font = $form.Font

    $lblName = New-Object System.Windows.Forms.Label
    $lblName.Text = "الاسم الجديد للفلاشة (Volume Label):"
    $lblName.Location = New-Object System.Drawing.Point(20, 18)
    $lblName.Size = New-Object System.Drawing.Size(330, 24)
    $optForm.Controls.Add($lblName)

    $txtName = New-Object System.Windows.Forms.TextBox
    $txtName.Location = New-Object System.Drawing.Point(20, 46)
    $txtName.Size = New-Object System.Drawing.Size(330, 30)
    $txtName.MaxLength = 32
    $txtName.Text = if ($currentLabel) { $currentLabel } else { "USB_SHIELD" }
    $txtName.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#1E293B")
    $txtName.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#F8FAFC")
    $optForm.Controls.Add($txtName)

    $chkLockNext = New-Object System.Windows.Forms.CheckBox
    $chkLockNext.Text = "حماية الفلاشة برمز قفل للتهيئة في المرة القادمة"
    $chkLockNext.Location = New-Object System.Drawing.Point(20, 90)
    $chkLockNext.Size = New-Object System.Drawing.Size(330, 26)
    $chkLockNext.Checked = $true
    $chkLockNext.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#00E5FF")
    $optForm.Controls.Add($chkLockNext)

    $lblNewPin = New-Object System.Windows.Forms.Label
    $lblNewPin.Text = "حدد رمز القفل (PIN) للتهيئة القادمة:"
    $lblNewPin.Location = New-Object System.Drawing.Point(20, 120)
    $lblNewPin.Size = New-Object System.Drawing.Size(330, 24)
    $optForm.Controls.Add($lblNewPin)

    $txtNewPin = New-Object System.Windows.Forms.TextBox
    $txtNewPin.Location = New-Object System.Drawing.Point(20, 148)
    $txtNewPin.Size = New-Object System.Drawing.Size(330, 30)
    $txtNewPin.UseSystemPasswordChar = $true
    $txtNewPin.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#1E293B")
    $txtNewPin.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#F8FAFC")
    $optForm.Controls.Add($txtNewPin)

    # خيار القفل الكامل للقراءة فقط تلقائياً بعد التهيئة
    $chkLockAfterFormat = New-Object System.Windows.Forms.CheckBox
    $chkLockAfterFormat.Text = "قفل الفلاشة بالكامل للقراءة فقط (Diskpart) بعد التهيئة"
    $chkLockAfterFormat.Location = New-Object System.Drawing.Point(20, 188)
    $chkLockAfterFormat.Size = New-Object System.Drawing.Size(340, 26)
    $chkLockAfterFormat.Checked = $false
    $chkLockAfterFormat.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#F8FAFC")
    $optForm.Controls.Add($chkLockAfterFormat)

    $chkLockNext.Add_CheckedChanged({
        $txtNewPin.Enabled = $chkLockNext.Checked
        $lblNewPin.Enabled = $chkLockNext.Checked
        if (-not $chkLockNext.Checked) { $txtNewPin.Text = "" }
    })

    $btnOk = New-ActionButton "بدء التهيئة" 20 230 160 34 "#991B1B"
    $btnCancel = New-ActionButton "إلغاء" 190 230 160 34 "#334155"
    $btnCancel.DialogResult = [System.Windows.Forms.DialogResult]::Cancel

    $btnOk.Add_Click({
        if ($chkLockNext.Checked -and [string]::IsNullOrWhiteSpace($txtNewPin.Text)) {
            [System.Windows.Forms.MessageBox]::Show("يرجى إدخال رمز القفل (PIN) أو إلغاء تفعيل خيار الحماية.", "تنبيه", "OK", "Warning") | Out-Null
            return
        }
        $optForm.DialogResult = [System.Windows.Forms.DialogResult]::OK
        $optForm.Close()
    })

    $optForm.Controls.AddRange(@($btnOk, $btnCancel))
    $optForm.AcceptButton = $btnOk
    $optForm.CancelButton = $btnCancel

    if ($optForm.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK) {
        return @{
            Label           = $txtName.Text.Trim()
            UsePin          = $chkLockNext.Checked
            NewPin          = $txtNewPin.Text
            LockAfterFormat = $chkLockAfterFormat.Checked
        }
    }
    return $null
}

# فحص نوع اتصال الفلاشة (USB 3.0 / USB 2.0) عبر خصائص الجهاز في ويندوز
function Get-UsbVersion($diskNumber) {
    try {
        $diskObj = Get-CimInstance Win32_DiskDrive | Where-Object { $_.Index -eq $diskNumber } | Select-Object -First 1
        if (-not $diskObj) { return "USB" }

        $pnpId = $diskObj.PNPDeviceID
        $pnpDev = Get-PnpDevice -InstanceId $pnpId -ErrorAction SilentlyContinue

        # فحص الأب (Parent) لمعرفة إذا كان يعمل ببروتوكول UASP أو SuperSpeed (حصري لـ USB 3.0+)
        if ($pnpDev) {
            $parentProp = Get-PnpDeviceProperty -InstanceId $pnpDev.InstanceId -KeyName "DEVPKEY_Device_Parent" -ErrorAction SilentlyContinue
            if ($parentProp -and $parentProp.Data) {
                $parentDev = Get-PnpDevice -InstanceId $parentProp.Data -ErrorAction SilentlyContinue
                if ($parentDev -and ($parentDev.Service -eq "UASPStor" -or $parentDev.FriendlyName -match "3\.0|3\.1|3\.2|SuperSpeed")) {
                    return "USB 3.0"
                }
            }
        }

        # فحص اسم الجهاز أو المتحكم
        if ($diskObj.Model -match "3\.0|3\.1|3\.2" -or $diskObj.Caption -match "3\.0|3\.1|3\.2") {
            return "USB 3.0"
        }

        return "USB 2.0"
    } catch {
        return "USB"
    }
}

# جلب الفلاشات القابلة للإزالة فقط مع عرض نوع الـ USB وحالة القفل (Read-Only)
# جلب الفلاشات القابلة للإزالة فقط مع عرض وطباعة نوع الـ USB وحالة القفل في السجل
function Load-Drives($selectDrive = $null) {
    $cmbDrives.Items.Clear()
    $drives = Get-CimInstance Win32_LogicalDisk | Where-Object { $_.DriveType -eq 2 -and $_.DeviceID -ne "C:" }
    $selectedIndex = 0
    $idx = 0
    $driveLogs = @()

    foreach ($d in $drives) {
        $label = if ($d.VolumeName) { $d.VolumeName } else { "قرص قابل للإزالة" }
        $fs = if ($d.FileSystem) { $d.FileSystem } else { "غير معروف" }

        $roStatus = ""
        $lockText = "غير معروف"
        $usbType = "USB"
        try {
            $letter = $d.DeviceID.Substring(0, 1)
            $disk = Get-Partition -DriveLetter $letter -ErrorAction Stop | Get-Disk -ErrorAction Stop
            if ($disk.IsReadOnly) {
                $roStatus = " - [مقفلة للقراءة فقط]"
                $lockText = "مقفلة للقراءة فقط"
            } else {
                $roStatus = " - [مفتوحة]"
                $lockText = "مفتوحة"
            }
            $usbType = Get-UsbVersion $disk.Number
        } catch {
            $roStatus = ""
        }

        [void]$cmbDrives.Items.Add("$($d.DeviceID) - $label ($fs | $usbType)$roStatus")
        $driveLogs += "   • $($d.DeviceID) ($label) | النظام: $fs | الاتصال: $usbType | الحالة: $lockText"

        if ($selectDrive -and $d.DeviceID -eq $selectDrive) {
            $selectedIndex = $idx
        }
        $idx++
    }

    if ($cmbDrives.Items.Count -gt 0) {
        $cmbDrives.SelectedIndex = $selectedIndex
        if (-not $selectDrive) {
            Write-Log "تم العثور على $($cmbDrives.Items.Count) فلاشة متصلة:"
            foreach ($line in $driveLogs) {
                Write-Log $line
            }
        }
    } else {
        Write-Log "لم يتم العثور على أي فلاشة متصلة حالياً."
    }
}

function Get-SelectedDrive {
    if ($cmbDrives.SelectedItem -eq $null) {
        [System.Windows.Forms.MessageBox]::Show("يرجى توصيل فلاشة واختيارها من القائمة أولاً.", "تنبيه", "OK", "Warning") | Out-Null
        return $null
    }
    return $cmbDrives.SelectedItem.ToString().Substring(0, 2)
}

function Test-IsNTFS($drive) {
    $disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$drive'"
    if ($disk.FileSystem -ne "NTFS") {
        [System.Windows.Forms.MessageBox]::Show(
            "نظام ملفات الفلاشة ($drive) هو $($disk.FileSystem). يجب تحويلها إلى NTFS أولاً لتطبيق التحصين.",
            "نظام الملفات غير مدعوم",
            "OK",
            "Warning"
        ) | Out-Null
        Write-Log "فشل: القرص $drive ليس بنظام NTFS."
        return $false
    }
    return $true
}

function Invoke-Clean($drive) {
    Write-Log "جاري تنظيف القرص $drive وإظهار الملفات المخفية..."
    icacls "$drive\" /inheritance:r /grant:r "*S-1-1-0:(OI)(CI)(F)" | Out-Null
    attrib -h -r -s /s /d "$drive\*.*" 2>$null
    # إعادة إخفاء ملف رمز القفل إن كان موجوداً
    if (Test-Path -LiteralPath "$drive\.shield_pin") {
        attrib +h +s +r "$drive\.shield_pin" 2>$null
    }
    Get-ChildItem -Path "$drive\*" -Force -File -Include *.lnk,*.vbs,*.vbe,autorun.inf -ErrorAction SilentlyContinue |
        Remove-Item -Force -ErrorAction SilentlyContinue
    Write-Log "اكتمل التنظيف وإظهار الملفات على $drive."
}

function Invoke-Protect($drive) {
    if (-not (Test-IsNTFS $drive)) { return }
    Write-Log "جاري تطبيق تحصين NTFS على $drive..."
    $myFiles = "$drive\MyFiles"
    if (-not (Test-Path $myFiles)) { New-Item -Path $myFiles -ItemType Directory | Out-Null }
    icacls "$drive\" /inheritance:r /grant:r "*S-1-1-0:(OI)(CI)(RX)" | Out-Null
    icacls $myFiles /inheritance:r /grant:r "*S-1-1-0:(OI)(CI)(F)" | Out-Null
    Write-Log "تم التحصين بنجاح! المسار الرئيسي للقراءة فقط ومجلد MyFiles مفتوح للكتابة."
}

function Invoke-Unprotect($drive) {
    if (-not (Test-IsNTFS $drive)) { return }
    Write-Log "جاري إلغاء التحصين عن $drive..."
    icacls "$drive\" /inheritance:r /grant:r "*S-1-1-0:(OI)(CI)(F)" | Out-Null
    if (Test-Path "$drive\MyFiles") { icacls "$drive\MyFiles" /inheritance:e | Out-Null }
    Write-Log "تم إرجاع صلاحيات الكتابة الكاملة للقرص $drive."
}

function Set-DiskReadOnly($drive, [bool]$enable) {
    try {
        $letter = $drive.Substring(0, 1)
        $disk = Get-Partition -DriveLetter $letter -ErrorAction Stop | Get-Disk -ErrorAction Stop

        if ($disk.IsSystem -or $disk.IsBoot) {
            Write-Log "تحذير أمني: تم رفض العملية لأن القرص مرتبط بالنظام."
            return
        }

        $action = if ($enable) { "set" } else { "clear" }
        $actionText = if ($enable) { "قفل القرص بالكامل للقراءة فقط" } else { "فك القفل الكامل عن القرص" }
        Write-Log "جاري $actionText ($drive - Disk $($disk.Number)) عبر Diskpart..."

        @(
            "select disk $($disk.Number)",
            "attributes disk $action readonly",
            "exit"
        ) | diskpart.exe | Out-Null

        $updatedDisk = Get-Disk -Number $disk.Number
        if ($updatedDisk.IsReadOnly -eq $enable) {
            $statusMsg = if ($enable) { "تم قفل الفلاشة $drive بالكامل (للقراءة فقط)." } else { "تم فك القفل عن الفلاشة $drive بنجاح." }
            Write-Log $statusMsg
            Load-Drives $drive
        } else {
            Write-Log "تنبيه: لم تتغير حالة القرص، تأكد من عدم وجود قفل فيزيائي على الفلاشة."
        }
    } catch {
        Write-Log "خطأ أثناء تنفيذ Diskpart: $($_.Exception.Message)"
    }
}

function Invoke-SafeFormat($drive) {
    $pinFile = "$drive\.shield_pin"

    # 1. التحقق مما إذا كانت الفلاشة محمية برمز قفل من تهيئة سابقة
    if (Test-Path -LiteralPath $pinFile) {
        $storedHash = (Get-Content -LiteralPath $pinFile -Raw -ErrorAction SilentlyContinue).Trim()
        $enteredPin = Show-VerifyPinDialog $drive
        if ($null -eq $enteredPin) {
            Write-Log "تم إلغاء عملية التهيئة."
            return
        }
        if ((Get-PinHash $enteredPin) -ne $storedHash) {
            [System.Windows.Forms.MessageBox]::Show("رمز القفل (PIN) غير صحيح! تم رفض التهيئة.", "خطأ في التحقق", "OK", "Error") | Out-Null
            Write-Log "فشل: رمز القفل المدخل للقرص $drive غير صحيح."
            return
        }
        Write-Log "تم التحقق من رمز القفل بنجاح."
    }

    # 2. عرض نافذة إعادة التسمية وتحديد خيارات الحماية
    $volInfo = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$drive'"
    $options = Show-FormatOptionsDialog $volInfo.VolumeName
    if ($null -eq $options) {
        Write-Log "تم إلغاء عملية التهيئة."
        return
    }

    # 3. تأكيد نهائي قبل مسح البيانات
    $newLabel = if ($options.Label) { $options.Label } else { "USB_SHIELD" }
    $lockDesc = if ($options.UsePin) { "مع حماية برمز قفل جديد للتهيئة القادمة" } else { "بدون رمز قفل للتهيئة القادمة" }
    $roDesc   = if ($options.LockAfterFormat) { " + قفل كامل للقراءة فقط" } else { "" }

    $confirm = [System.Windows.Forms.MessageBox]::Show(
        "تحذير: سيتم مسح جميع البيانات على الفلاشة ($drive) وتهيئتها بنظام NTFS باسم [$newLabel] ($lockDesc$roDesc).`nهل أنت متأكد من المتابعة؟",
        "تأكيد التهيئة النهائية",
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    )
    if ($confirm -ne [System.Windows.Forms.DialogResult]::Yes) {
        Write-Log "تم إلغاء التهيئة بناءً على طلبك."
        return
    }

    try {
        $letter = $drive.Substring(0, 1)
        $disk = Get-Partition -DriveLetter $letter -ErrorAction Stop | Get-Disk -ErrorAction Stop

        if ($disk.IsSystem -or $disk.IsBoot) {
            Write-Log "تحذير أمني: ممنوع تهيئة قرص مرتبط بالنظام."
            return
        }

        # 4. فك القفل تلقائياً إذا كانت الفلاشة مقفلة عبر Diskpart
        if ($disk.IsReadOnly) {
            Write-Log "الفلاشة مقفلة — جاري فك القفل تلقائياً قبل التهيئة..."
            @("select disk $($disk.Number)", "attributes disk clear readonly", "exit") | diskpart.exe | Out-Null
            Start-Sleep -Seconds 1
        }

        # 5. تنفيذ التهيئة السريعة بنظام NTFS بالاسم الجديد
        Write-Log "جاري تهيئة الفلاشة $drive بنظام NTFS باسم [$newLabel]..."
        Format-Volume -DriveLetter $letter -FileSystem NTFS -NewFileSystemLabel $newLabel -Confirm:$false -Force | Out-Null
        Write-Log "اكتملت التهيئة بنجاح."

        # 6. حفظ رمز القفل الجديد (مشفّراً ومخفياً) إذا اختاره المستخدم
        if ($options.UsePin) {
            $newHash = Get-PinHash $options.NewPin
            Set-Content -LiteralPath $pinFile -Value $newHash -NoNewline -Force
            attrib +h +s +r "$pinFile" 2>$null
            Write-Log "تم حفظ رمز القفل (PIN) لحماية التهيئة في المرة القادمة."
        }

        # 7. إعادة التحصين وتطبيق قفل Diskpart تلقائياً إذا تم اختياره
        Invoke-Protect $drive
        if ($options.LockAfterFormat) {
            Set-DiskReadOnly $drive $true
        } else {
            Load-Drives $drive
        }
    } catch {
        Write-Log "خطأ أثناء التهيئة: $($_.Exception.Message)"
    }
}

function Invoke-SpeedTest($drive) {
    $testFile = $null
    try {
        $letter = $drive.Substring(0, 1)
        $disk = Get-Partition -DriveLetter $letter -ErrorAction Stop | Get-Disk -ErrorAction Stop

        if ($disk.IsReadOnly) {
            Write-Log "تنبيه: الفلاشة $drive مقفلة للقراءة فقط (Diskpart). يرجى فك القفل أولاً لقياس سرعة الكتابة."
            return
        }

        # استخدام مجلد MyFiles تلقائياً إذا كان موجوداً (لأن المسار الرئيسي محصّن للقراءة فقط)
        $targetDir = if (Test-Path "$drive\MyFiles") { "$drive\MyFiles" } else { "$drive\" }
        $testFile  = Join-Path $targetDir ".usb_speed_test.tmp"
        $sizeMB    = 50
        $chunkSize = 1MB
        $buffer    = New-Object byte[] $chunkSize
        (New-Object System.Random).NextBytes($buffer)

        Write-Log "جاري قياس سرعة الكتابة والقراءة على $drive ($sizeMB MB)... يرجى الانتظار."
        [System.Windows.Forms.Application]::DoEvents()

        $sw = [System.Diagnostics.Stopwatch]::new()

        # 1. قياس سرعة الكتابة (مع WriteThrough لتجاوز الكاش قدر الإمكان)
        $sw.Start()
        $fsWrite = New-Object System.IO.FileStream($testFile, [System.IO.FileMode]::Create, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None, $chunkSize, [System.IO.FileOptions]::WriteThrough)
        try {
            for ($i = 0; $i -lt $sizeMB; $i++) {
                $fsWrite.Write($buffer, 0, $chunkSize)
            }
            $fsWrite.Flush($true)
        } finally {
            $fsWrite.Close()
        }
        $sw.Stop()
        $writeSpeed = [math]::Round($sizeMB / $sw.Elapsed.TotalSeconds, 2)

        # 2. قياس سرعة القراءة
        $sw.Restart()
        $fsRead = New-Object System.IO.FileStream($testFile, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::None, $chunkSize)
        try {
            while ($fsRead.Read($buffer, 0, $chunkSize) -gt 0) {}
        } finally {
            $fsRead.Close()
        }
        $sw.Stop()
        $readSpeed = [math]::Round($sizeMB / $sw.Elapsed.TotalSeconds, 2)

        Write-Log "نتيجة الفحص ($drive): الكتابة = $writeSpeed MB/s | القراءة = $readSpeed MB/s"
    } catch {
        Write-Log "فشل قياس السرعة: $($_.Exception.Message)"
    } finally {
        if ($testFile -and (Test-Path -LiteralPath $testFile)) {
            Remove-Item -LiteralPath $testFile -Force -ErrorAction SilentlyContinue
        }
    }
}

# ربط الأحداث بالأزرار
$btnRefresh.Add_Click({ Load-Drives })
$btnCleanProtect.Add_Click({
    $d = Get-SelectedDrive
    if ($d) { Invoke-Clean $d; Invoke-Protect $d }
})
$btnCleanOnly.Add_Click({
    $d = Get-SelectedDrive
    if ($d) { Invoke-Clean $d }
})
$btnProtectOnly.Add_Click({
    $d = Get-SelectedDrive
    if ($d) { Invoke-Protect $d }
})
$btnUnprotect.Add_Click({
    $d = Get-SelectedDrive
    if ($d) { Invoke-Unprotect $d }
})
$btnLockRO.Add_Click({
    $d = Get-SelectedDrive
    if ($d) { Set-DiskReadOnly $d $true }
})
$btnUnlockRO.Add_Click({
    $d = Get-SelectedDrive
    if ($d) { Set-DiskReadOnly $d $false }
})
$btnFormat.Add_Click({
    $d = Get-SelectedDrive
    if ($d) { Invoke-SafeFormat $d }
})
$btnSpeedTest.Add_Click({
    $d = Get-SelectedDrive
    if ($d) { Invoke-SpeedTest $d }
})

# تحميل الفلاشات عند فتح النافذة
Load-Drives
[void]$form.ShowDialog()