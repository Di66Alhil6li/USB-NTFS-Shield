<div align="center">

# 🛡️ USB NTFS Shield

**أداة سطح مكتب خفيفة ومحصّنة لإدارة وحماية وفحص وحدات التخزين (USB Flash Drives) على نظام ويندوز**

[![Latest Release](https://img.shields.io/github/v/release/Di66Alhil6li/USB-NTFS-Shield?style=for-the-badge&color=00E5FF&logo=github&logoColor=0F172A)](https://github.com/Di66Alhil6li/USB-NTFS-Shield/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/Di66Alhil6li/USB-NTFS-Shield/total?style=for-the-badge&color=52338D&logo=github&logoColor=F8FAFC)](https://github.com/Di66Alhil6li/USB-NTFS-Shield/releases)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11-00E5FF?style=for-the-badge&logo=windows&logoColor=0F172A)](https://www.microsoft.com/windows)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-52338D?style=for-the-badge&logo=powershell&logoColor=F8FAFC)](https://docs.microsoft.com/powershell/)
[![License](https://img.shields.io/badge/License-MIT-0F172A?style=for-the-badge)](LICENSE)
[![Developer](https://img.shields.io/badge/Developer-Eng.%20Diaa%20Alhilali-0F172A?style=for-the-badge&logo=github&logoColor=00E5FF)](https://github.com/Di66Alhil6li)

</div>

---

<div dir="rtl">

## 📌 نبذة عن الأداة

**USB NTFS Shield** هي أداة رسومية (GUI) مبنية بلغة **PowerShell** وواجهة **Windows Forms** بدعم كامل للغة العربية (RTL)، صُمّمت لحماية الفلاشات من فيروسات الاختصارات (`Shortcut Viruses`) ومنع الكتابة العشوائية أو التهيئة غير المقصودة عبر استغلال صلاحيات نظام الملفات **NTFS (`icacls`)** وأوامر **`Diskpart`**، مع أدوات مدمجة للتهيئة الذكية وفحص السرعة.

---

## ✨ المميزات الرئيسية

- **تنظيف وإظهار الملفات المخفية:** إزالة سمات الإخفاء والنظام (`-h -r -s`) وحذف الملفات الخبيثة الشائعة (`*.lnk`, `*.vbs`, `*.vbe`, `autorun.inf`).
- **تحصين NTFS الذكي:** قفل المسار الرئيسي للفلاشة للقراءة فقط (`Read & Execute`) مع إنشاء مجلد `MyFiles` مفتوح للكتابة الكاملة لمنع انتشار الفيروسات في الجذر.
- **قفل كامل للقراءة فقط (Diskpart):** تفعيل أو إلغاء سمة `Read-Only` على مستوى القرص لمنع أي تعديل أو تهيئة تقليدية من ويندوز.
- **تهيئة ذكية محمية برمز (PIN):**
  - إعادة تسمية الفلاشة وتهيئتها بنظام **NTFS** مع إعادة التحصين تلقائياً.
  - إمكانية تعيين رمز قفل (`PIN`) للتهيئة القادمة، يُحفظ مشفّراً بخوارزمية **SHA-256** داخل ملف مخفي ومحمي (`.shield_pin`).
  - خيار قفل الفلاشة بالكامل للقراءة فقط تلقائياً فور انتهاء التهيئة.
- **قياس سرعة القراءة والكتابة (50 MB):** اختبار أداء واقعي باستخدام `WriteThrough` لتجاوز الذاكرة المؤقتة (Cache) وعرض النتيجة بـ `MB/s` داخل سجل العمليات.
- **كشف نوع الاتصال والحالة:** عرض نظام الملفات، نوع اتصال المنفذ (**USB 2.0 / USB 3.0**)، وحالة القفل (`مفتوحة` / `مقفلة للقراءة فقط`) في القائمة وفي سجل العمليات.
- **بناء وتوقيع تلقائي:** تحويل السكربت إلى ملف تنفيذي مستقل (`USB_NTFS_Shield.exe`) موقّع رقمياً مع أرشفة تلقائية للإصدارات.

---

## 📂 هيكل المشروع

<div dir="ltr">

```text
USB_NTFS_Shield/
├── USB_NTFS_Shield.ps1           # الكود المصدري الرئيسي للأداة (GUI + Logic)
├── Build_Shield.ps1              # سكربت التحويل إلى EXE والتوقيع الرقمي والأرشفة
├── Build.bat                     # مشغّل سريع لبدء البناء بنقرة مزدوجة
├── shield.ico                    # أيقونة الأداة (اختياري)
├── version.txt                   # ملف تتبع رقم الإصدار التلقائي
├── Releases/                     # مجلد أرشفة النسخ المبنية
├── USAGE.md                      # دليل الاستخدام التفصيلي للأزرار والوظائف
├── LICENSE                       # رخصة الاستخدام (MIT)
└── README.md                     # ملف التوثيق الرئيسي
```

</div>

---

## ⚙️ متطلبات التشغيل (Requirements)

### للمستخدم العادي (تشغيل الملف التنفيذي `EXE`)

- **نظام التشغيل:** Windows 10 أو Windows 11 (معمارية 64-bit).
- **الصلاحيات:** صلاحيات المسؤول (**Administrator / UAC**) لتنفيذ أوامر `icacls` و `Diskpart` (تطلبها الأداة تلقائياً عند التشغيل).
- **وحدة التخزين:** فلاشة (USB Flash Drive) مهيأة بنظام **NTFS** للاستفادة من ميزة التحصين (ويمكن تحويلها من داخل الأداة مباشرة).

### للمطور (البناء من الكود المصدري)

- **PowerShell:** الإصدار `5.1` أو أحدث.
- **وحدة التحويل:** تثبيت أداة `ps2exe` لتحويل السكربت إلى ملف تنفيذي (`Install-Module ps2exe -Scope CurrentUser`).
- **ترميز الملفات:** حفظ ملف `USB_NTFS_Shield.ps1` بترميز **UTF-8 with BOM** لضمان عرض النصوص العربية بشكل سليم.

---

## 🚀 طريقة الاستخدام

### التشغيل المباشر (EXE)

1. حمّل أحدث نسخة من **`USB_NTFS_Shield.exe`** من قسم **[Releases](https://github.com/Di66Alhil6li/USB-NTFS-Shield/releases/latest)**.
2. شغّل الأداة (ستطلب صلاحيات المسؤول `Administrator` تلقائياً لتنفيذ أوامر `icacls` و `Diskpart`).
3. اختر الفلاشة من القائمة المنسدلة واختر العملية المطلوبة، وتابع التفاصيل في مربع سجل العمليات.

### البناء من الكود المصدري (Build from Source)

1. تأكد من تثبيت وحدة **`ps2exe`** في PowerShell:

<div dir="ltr">

```powershell
Install-Module ps2exe -Scope CurrentUser
```

</div>

2. شغّل **`Build.bat`** بنقرة مزدوجة، أو نفّذ الأمر التالي داخل مجلد المشروع:

<div dir="ltr">

```powershell
powershell -ExecutionPolicy Bypass -File .\Build_Shield.ps1
```

</div>

> 📖 **دليل الاستخدام المفصّل:** لشرح كل زر في الواجهة وسيناريوهات الحماية اليومية خطوة بخطوة، تصفّح [دليل الاستخدام الكامل (`USAGE.md`)](USAGE.md).

---

## ⚠️ ملاحظات أمنية وتقنية

- **النسخ الاحتياطي:** عملية التهيئة (`Format`) تمسح جميع البيانات على الفلاشة المختارة بشكل نهائي؛ تأكد من اختيار القرص الصحيح قبل التأكيد.
- **نطاق حماية القفل:** قفل `Diskpart` ورمز التهيئة (`PIN`) يحميان الفلاشة من التهيئة العشوائية والاستخدام اليومي في ويندوز، لكنهما لا يمنعان المسح القسري من أنظمة خارجية مثل Linux أو أدوات إدارة الأقسام المتقدمة.
- **قرص النظام محمي:** تمنع الأداة برمجياً تنفيذ أي عملية على قرص النظام (`C:`) أو أي قرص يحتوي على ملفات الإقلاع (`IsSystem` / `IsBoot`).

---

## 👨‍💻 المطوّر والترخيص

- **المطوّر:** م. ضياء صادق الهلالي — **Eng. Diaa Alhilali**
- **حساب GitHub:** [@Di66Alhil6li](https://github.com/Di66Alhil6li)
- **الترخيص:** هذا المشروع مرخّص بموجب رخصة **MIT** — يمكنك استخدامه وتعديله وتوزيعه بحرية مع الإشارة إلى المصدر.

</div>
