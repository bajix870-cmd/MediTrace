import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App language (English / Arabic) for MediTrace.
///
/// The choice is persisted on this device and applied at the
/// MaterialApp level, so switching flips the whole UI direction
/// (RTL for Arabic) immediately. Strings are translated through
/// the [StringTranslation.tr] extension: `'Dashboard'.tr` returns
/// the Arabic wording when Arabic is active and the original
/// English otherwise. The backend phase will move users to
/// per-account language preferences.
enum AppLanguage { english, arabic }

extension AppLanguageX on AppLanguage {
  String get code => switch (this) {
    AppLanguage.english => 'en',
    AppLanguage.arabic => 'ar',
  };

  Locale get locale => Locale(code);

  bool get isArabic => this == AppLanguage.arabic;

  AppLanguage get toggled =>
      this == AppLanguage.arabic ? AppLanguage.english : AppLanguage.arabic;
}

class LanguageController extends ChangeNotifier {
  LanguageController._();

  static final LanguageController instance = LanguageController._();

  static const _storageKey = 'medi_trace_app_language_v1';

  AppLanguage _language = AppLanguage.english;

  AppLanguage get language => _language;

  bool get isArabic => _language.isArabic;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_storageKey);
      _language = saved == 'ar' ? AppLanguage.arabic : AppLanguage.english;
      notifyListeners();
    } catch (_) {
      // Broken stored data must never crash startup — English applies.
    }
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (_language == language) return;
    _language = language;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, language.code);
    } catch (_) {
      // Persistence is best-effort in this phase.
    }
  }

  Future<void> toggle() => setLanguage(_language.toggled);
}

/// Translates an English UI string when Arabic is active.
/// Unknown strings fall back to the original text, which keeps
/// dynamic content (names, numbers, IDs) untouched.
extension StringTranslation on String {
  String get tr {
    if (!LanguageController.instance.isArabic) return this;
    return _arabicTranslations[this] ?? this;
  }
}

const Map<String, String> _arabicTranslations = {
  // ---------------------------------------------------------- shell / nav
  'Dashboard': 'لوحة التحكم',
  'Patients': 'المرضى',
  'Medications': 'الأدوية',
  'Medication Orders': 'أوامر الأدوية',
  'Medication Tracking': 'تتبع الأدوية',
  'History': 'السجل',
  'Wristbands': 'الأساور الذكية',
  'Smart Wristbands': 'الأساور الذكية',
  'Users & Permissions': 'المستخدمون والصلاحيات',
  'Settings': 'الإعدادات',
  'OVERVIEW': 'نظرة عامة',
  'MANAGEMENT': 'الإدارة',
  'OPERATIONS': 'العمليات',
  'SYSTEM': 'النظام',
  'Workspace': 'مساحة العمل',
  'ACCOUNT': 'الحساب',
  'My Account': 'حسابي',
  'Search patients, medications...': 'ابحث عن المرضى والأدوية...',
  'Priority Queue': 'قائمة الأولويات',
  'Demo Environment': 'بيئة تجريبية',
  'Simulated hospital data — frontend demo build.':
      'بيانات تجريبية — نسخة عرض أمامية.',
  'Sign Out': 'تسجيل الخروج',
  'This section is not available for your role.': 'هذا القسم غير متاح لدورك.',
  'Results for': 'نتائج البحث عن',

  // ---------------------------------------------------------- login
  'Welcome Back': 'مرحباً بعودتك',
  'Sign in to your MediTrace account.': 'سجّل الدخول إلى حسابك في MediTrace.',
  'Email Address': 'البريد الإلكتروني',
  'Enter your email': 'أدخل بريدك الإلكتروني',
  'Password': 'كلمة المرور',
  'Enter your password': 'أدخل كلمة المرور',
  'Please enter your email.': 'أدخل بريدك الإلكتروني.',
  'Please enter a valid email address.': 'أدخل بريداً إلكترونياً صحيحاً.',
  'Please enter your password.': 'أدخل كلمة المرور.',
  'Remember me': 'تذكّرني',
  'Forgot password?': 'نسيت كلمة المرور؟',
  'Sign In': 'تسجيل الدخول',
  'Sign in as': 'الدخول بصفة',
  'Doctor': 'طبيب',
  'Nurse': 'ممرض',
  'Pharmacist': 'صيدلي',
  'Admin': 'مسؤول',
  'Light Mode': 'الوضع الفاتح',
  'Dark Mode': 'الوضع الغامق',
  'Show password': 'إظهار كلمة المرور',
  'Hide password': 'إخفاء كلمة المرور',
  'MediTrace Healthcare Management System':
      'نظام MediTrace لإدارة الرعاية الصحية',
  'A smarter approach to patient identification and medication verification.':
      'نهج أذكى للتعرف على المرضى والتحقق من الأدوية.',
  'Reliable patient verification': 'تحقق موثوق من هوية المريض',
  'Medication safety management': 'إدارة سلامة الأدوية',
  'Connected clinical devices': 'أجهزة طبية متصلة',
  'A safer approach to clinical verification': 'نهج أكثر أماناً للتحقق الطبي',

  // ---------------------------------------------------------- common
  'Save': 'حفظ',
  'Cancel': 'إلغاء',
  'Close': 'إغلاق',
  'Search': 'بحث',
  'Actions': 'إجراءات',
  'Status': 'الحالة',
  'Active': 'نشط',
  'Inactive': 'غير نشط',
  'Available': 'متوفر',
  'Low Stock': 'مخزون منخفض',
  'Out of Stock': 'نفد المخزون',
  'View': 'عرض',
  'Edit': 'تعديل',
  'Delete': 'حذف',
  'Add': 'إضافة',
  'Save Changes': 'حفظ التغييرات',
  'Update Password': 'تحديث كلمة المرور',
  'High': 'عالية',
  'Review': 'مراجعة',
  'Urgent': 'عاجل',
  'STAT': 'فوري',
  'Routine': 'روتيني',
  'Pending': 'معلق',

  // ---------------------------------------------------------- dashboard
  'Total Patients': 'إجمالي المرضى',
  'Doses Administered': 'الجرعات المعطاة',
  'Needs Follow-up': 'تحتاج متابعة',
  'Follow-up Needed': 'تحتاج متابعة',
  'Follow-up needed': 'تحتاج متابعة',
  'Patients in the patients page': 'مرضى صفحة المرضى',
  'Medications in inventory': 'أدوية المخزون',
  'Confirmed by nurses': 'أكّدها الممرضون',
  'Refused or missed doses': 'جرعات مرفوضة أو فائتة',
  'Demo ward': 'جناح تجريبي',
  'Demo stock': 'مخزون تجريبي',
  'Live tracking': 'تتبع مباشر',
  'None': 'لا يوجد',
  'Medication Activity': 'نشاط الأدوية',
  'Doses given and follow-ups this week':
      'الجرعات المعطاة والمتابعات هذا الأسبوع',
  'Dose Given': 'الجرعة المعطاة',
  'Follow-up': 'متابعة',
  'Medication Results': 'نتائج الأدوية',
  'Distribution of dose outcomes': 'توزيع نتائج الجرعات',
  'Dose success': 'نجاح الجرعات',
  'Dose Success': 'نجاح الجرعات',
  'Awaiting dose': 'بانتظار الجرعة',
  'System Activity': 'نشاط النظام',
  'Tracking events throughout the day': 'أحداث التتبع خلال اليوم',
  'Tracking Events': 'أحداث التتبع',
  'Open Treatments': 'علاجات مفتوحة',
  'Cases requiring attention': 'حالات تحتاج انتباه',
  'No cases need attention right now.': 'لا توجد حالات تحتاج انتباه الآن.',
  'Recent Activity': 'النشاط الأخير',
  'Wristband Status': 'حالة الأساور',
  'Due Now': 'مستحق الآن',
  'Pending Orders': 'أوامر معلقة',
  'Your Orders': 'أوامرك',
  'Treatments waiting for nurse administration': 'علاجات بانتظار إعطاء الممرض',
  'Orders waiting for pharmacy review and dispensing':
      'أوامر بانتظار مراجعة الصيدلية والصرف',
  'Latest orders and their pharmacy status': 'أحدث الأوامر وحالة الصيدلية',
  'No treatments are waiting for the nurse right now.':
      'لا توجد علاجات بانتظار الممرض الآن.',
  'The pharmacy queue is empty.': 'قائمة الصيدلية فارغة.',
  'No prescriptions yet.': 'لا توجد وصفات بعد.',
  'At pharmacy': 'لدى الصيدلية',
  'With nurse': 'لدى الممرض',
  'Completed': 'مكتمل',
  'Cancelled': 'ملغي',
  'On hold': 'موقوف مؤقتاً',

  // ---------------------------------------------------------- dashboard detail
  'Patients — Full Details': 'المرضى — التفاصيل الكاملة',
  'Medications — Full Details': 'الأدوية — التفاصيل الكاملة',
  'Doses Administered — Details': 'الجرعات المعطاة — التفاصيل',
  'Needs Follow-up — Details': 'تحتاج متابعة — التفاصيل',
  'Medication Activity — Details': 'نشاط الأدوية — التفاصيل',
  'Medication Results — Details': 'نتائج الأدوية — التفاصيل',
  'System Activity — Details': 'نشاط النظام — التفاصيل',
  'Priority Queue — Full Details': 'قائمة الأولويات — التفاصيل الكاملة',
  'Recent Activity — Full List': 'النشاط الأخير — القائمة الكاملة',
  'Smart Wristbands — Full Details': 'الأساور الذكية — التفاصيل الكاملة',
  'Due Now — Full List': 'مستحق الآن — القائمة الكاملة',
  'Pending Pharmacy Orders': 'أوامر الصيدلية المعلقة',
  'My Orders — Full List': 'أوامري — القائمة الكاملة',
  'All registered patients, wards, allergies and wristband links':
      'كل المرضى المسجلين والأجنحة والحساسية وربط الأساور',
  'Stock levels, reserved quantities and availability status':
      'مستويات المخزون والكميات المحجوزة وحالة التوفر',
  'Doses confirmed administered by nurses': 'جرعات أكّد الممرضون إعطاءها',
  'Doses that need doctor follow-up (refused / missed / overdue)':
      'جرعات تحتاج متابعة الطبيب (مرفوضة / فائتة / متأخرة)',
  'Doses given and follow-ups per day this week':
      'الجرعات المعطاة والمتابعات يومياً هذا الأسبوع',
  'How dose outcomes are distributed': 'كيفية توزيع نتائج الجرعات',
  'Tracking events per hour today and peak times':
      'أحداث التتبع بالساعة اليوم وأوقات الذروة',
  'Every case that currently requires attention':
      'كل حالة تحتاج انتباهاً حالياً',
  'The latest treatment tracking activity, newest first':
      'أحدث نشاط تتبع العلاجات، الأحدث أولاً',
  'Every smart wristband: patient, light, battery and connection':
      'كل الأساور الذكية: المريض والإضاءة والبطارية والاتصال',
  'Treatments confirmed by pharmacy, waiting for the nurse':
      'علاجات أكدتها الصيدلية وتنتظر الممرض',
  'Prescriptions waiting for pharmacy confirmation':
      'وصفات بانتظار تأكيد الصيدلية',
  'Latest prescriptions and their current status':
      'أحدث الوصفات وحالتها الحالية',
  'Registered Patients': 'المرضى المسجلون',
  'The same six demo patients as the Patients page':
      'نفس المرضى الستة التجريبيين في صفحة المرضى',
  'Currently active': 'نشطون حالياً',
  'Marked inactive': 'غير نشطين',
  'Medication Stock': 'مخزون الأدوية',
  'The same six demo medications as the Medications page':
      'نفس الأدوية الستة التجريبية في صفحة الأدوية',
  'Low / Out': 'منخفض / نفد',
  'At or below minimum stock': 'عند الحد الأدنى للمخزون أو دونه',
  'Above minimum stock': 'فوق الحد الأدنى للمخزون',
  'Recent Administrations': 'آخر الإعطاءات',
  'Each confirmation turns the wristband green until the next dose':
      'كل تأكيد يجعل السوار أخضر حتى الجرعة التالية',
  'Administered': 'تم الإعطاء',
  'Recorded in medication tracking': 'مسجلة في تتبع الأدوية',
  'Of recorded dose outcomes': 'من نتائج الجرعات المسجلة',
  'Cases Requiring Attention': 'حالات تحتاج انتباه',
  'Live follow-up cases from medication tracking':
      'حالات متابعة حية من تتبع الأدوية',
  'Doctor review required': 'تحتاج مراجعة الطبيب',
  'More than 30 minutes late': 'متأخرة أكثر من 30 دقيقة',
  'Dose Given (Week)': 'الجرعات المعطاة (أسبوع)',
  'Follow-up (Week)': 'المتابعات (أسبوع)',
  'Best Day': 'أفضل يوم',
  'Doses administered this week': 'جرعات أُعطيت هذا الأسبوع',
  'No doses recorded yet': 'لا توجد جرعات مسجلة بعد',
  'Daily Breakdown': 'التفصيل اليومي',
  'Teal bar = dose given · Amber bar = follow-up':
      'الشريط التركوازي = جرعة معطاة · الكهرماني = متابعة',
  'Given of all tracked doses': 'المعطاة من كل الجرعات المتتبعة',
  'Total Outcomes': 'إجمالي النتائج',
  'Given + follow-up doses': 'الجرعات المعطاة + المتابعة',
  'Awaiting Dose': 'بانتظار الجرعة',
  'Doses still to give with the nurse': 'جرعات متبقية لدى الممرض',
  'Outcome Distribution': 'توزيع النتائج',
  'Percentages with matching counts (live tracking data)':
      'نسب مئوية مع أعداد مطابقة (بيانات تتبع حية)',
  'What Each Outcome Means': 'ماذا تعني كل نتيجة',
  'How the workflow treats each result': 'كيف يتعامل سير العمل مع كل نتيجة',
  'Total Events': 'إجمالي الأحداث',
  'Prescriptions, confirmations and doses today': 'وصفات وتأكيدات وجرعات اليوم',
  'Dose Events': 'أحداث الجرع',
  'Administrations recorded today': 'إعطاءات سُجلت اليوم',
  'Peak Hour': 'ساعة الذروة',
  'No events recorded today': 'لا توجد أحداث مسجلة اليوم',
  'Hourly Tracking Events': 'أحداث التتبع بالساعة',
  'Events per hour today — from the live audit trail':
      'أحداث كل ساعة اليوم — من سجل التدقيق الحي',
  'Open Cases': 'حالات مفتوحة',
  'High Severity': 'خطورة عالية',
  'Act on these first': 'تصرّف بها أولاً',
  'Waiting for pharmacy confirmation': 'بانتظار تأكيد الصيدلية',
  'All Priority Cases': 'كل حالات الأولوية',
  'Live priority cases from medication tracking':
      'حالات أولوية حية من تتبع الأدوية',

  // ---------------------------------------------------------- account
  'Edit Profile': 'تعديل الملف الشخصي',
  'Professional Information': 'المعلومات المهنية',
  'Account Information': 'معلومات الحساب',
  'Security & Preferences': 'الأمان والتفضيلات',
  'Your clinical profile in MediTrace.': 'ملفك المهني في MediTrace.',
  'Your administrator scope in MediTrace.': 'صلاحياتك الإدارية في MediTrace.',
  'User ID': 'معرفة المستخدم',
  'Full Name': 'الاسم الكامل',
  'Full name': 'الاسم الكامل',
  'Account Role': 'دور الحساب',
  'Created At': 'تاريخ الإنشاء',
  'Account Status': 'حالة الحساب',
  'Member since': 'عضو منذ',
  'Signed in on': 'سُجّل الدخول على',
  'Current password': 'كلمة المرور الحالية',
  'New password': 'كلمة مرور جديدة',
  'Confirm new password': 'تأكيد كلمة المرور الجديدة',
  'Change': 'تغيير',
  'Notifications': 'الإشعارات',
  'This device': 'هذا الجهاز',
  'Current session on this device': 'الجلسة الحالية على هذا الجهاز',
  'Doctor workstation': 'محطة الطبيب',
  'Administrator console': 'وحدة تحكم المسؤول',
  'iPad — Nurse station': 'آيباد — محطة التمريض',
  'Pharmacy terminal': 'محطة الصيدلية',
  'Specialty': 'الاختصاص',
  'Department': 'القسم',
  'Medical license': 'الإجازة الطبية',
  'Ward rounds': 'جولات الجناح',
  'Ward': 'الجناح',
  'Shift': 'الوردية',
  'Nursing license': 'إجازة التمريض',
  'Station': 'المحطة',
  'Pharmacy': 'الصيدلية',
  'Dispensing station': 'محطة الصرف',
  'Pharmacist license': 'إجازة الصيدلة',
  'Current queue': 'القائمة الحالية',
  'System scope': 'نطاق النظام',
  'Admin level': 'مستوى المسؤول',
  'User accounts': 'حسابات المستخدمين',
  'Access': 'الوصول',
  'Demo professional details until the backend profile is connected.':
      'تفاصيل مهنية تجريبية إلى أن يُربط ملف الباك إند.',
  'Pharmacy confirmed a prescription': 'أكّدت الصيدلية وصفة طبية',
  'When the pharmacist confirms your treatment': 'عندما تؤكد الصيدلية علاجك',
  'Dose overdue': 'جرعة متأخرة',
  'When a dose passes its scheduled time': 'عندما تتجاوز الجرعة موعدها',
  'When a patient refuses or misses a dose':
      'عندما يرفض المريض جرعة أو يفوّتها',
  'New prescription waiting': 'وصفة جديدة بانتظار التأكيد',
  'When a doctor sends a treatment to the pharmacy':
      'عندما يرسل الطبيب علاجاً إلى الصيدلية',
  'Urgent and STAT orders': 'أوامر عاجلة وفورية',
  'Priority orders that need fast confirmation':
      'أوامر أولوية تحتاج تأكيداً سريعاً',
  'Low stock warnings': 'تنبيهات انخفاض المخزون',
  'When available medication runs low': 'عندما ينخفض الدواء المتوفر',
  'Dose due soon': 'جرعة مستحقة قريباً',
  'Reminder before the next scheduled dose':
      'تذكير قبل الجرعة التالية المجدولة',
  'Overdue dose': 'جرعة متأخرة',
  'When a dose is more than 30 minutes late':
      'عندما تتأخر الجرعة أكثر من 30 دقيقة',
  'Follow-up alerts': 'تنبيهات المتابعة',
  'Refused or missed doses needing review':
      'جرعات مرفوضة أو فائتة تحتاج مراجعة',
  'New user accounts': 'حسابات مستخدمين جديدة',
  'When an administrator creates an account': 'عندما ينشئ المسؤول حساباً',
  'Permission changes': 'تغييرات الصلاحيات',
  'When role permissions are edited': 'عندما تُعدّل صلاحيات الأدوار',
  'System activity summary': 'ملخص نشاط النظام',
  'Daily summary of hospital activity': 'ملخص يومي لنشاط المستشفى',
  'Notification toggles are demo preferences stored on this device until the backend is connected.': 'مفاتيح الإشعارات تفضيلات تجريبية محفوظة على هذا الجهاز إلى أن يُربط الباك إند.',
  'Password, session and alerts for this account.':
      'كلمة المرور والجلسة والتنبيهات لهذا الحساب.',
  'Your current password is required to change it.':
      'كلمة المرور الحالية مطلوبة لتغييرها.',
  'Role and account status are managed by the administrator.':
      'الدور وحالة الحساب يُداران من قبل المسؤول.',
  'Last sign-in': 'آخر تسجيل دخول',

  // ---------------------------------------------------------- settings
  'Regional Preferences': 'التفضيلات الإقليمية',
  'Configure language and regional formatting.': 'ضبط اللغة وتنسيقات المنطقة.',
  'Application Language': 'لغة التطبيق',
  'Choose your preferred language.': 'اختر لغتك المفضلة.',
  'Date Format': 'تنسيق التاريخ',
  'Choose how dates are displayed.': 'اختر طريقة عرض التواريخ.',
  'Appearance': 'المظهر',
  'Theme Mode': 'وضع العرض',
  'General': 'عام',
  'Security': 'الأمان',

  // ---------------------------------------------------------- clinical pages
  'System Users': 'مستخدمو النظام',
  'Role Permissions': 'صلاحيات الأدوار',
  'Add User': 'إضافة مستخدم',
  'Reset demo accounts': 'إعادة تعيين الحسابات التجريبية',
  'Reset all': 'إعادة تعيين الكل',
  'Reset defaults': 'استعادة الافتراضي',
  'Email': 'البريد الإلكتروني',
  'Role': 'الدور',
  'Account active': 'الحساب مفعّل',
  'Full system access — fixed. In medication tracking the clinical steps stay with their roles: doctor prescribes → pharmacist confirms → nurse administers.': 'وصول كامل للنظام — ثابت. في تتبع الأدوية تبقى الخطوات السريرية لأدوارها: الطبيب يصف ← الصيدلي يؤكد ← الممرض يعطي.',
  'No wristbands found': 'لا توجد أساور',
  'Try a different search or filter.': 'جرّب بحثاً أو فلتراً مختلفاً.',
  'Registered Wristbands': 'الأساور المسجلة',
  'wristbands displayed — connection is simulated in this phase; live BLE pairing arrives with the hardware integration.': 'أساور معروضة — الاتصال محاكى في هذه المرحلة؛ الربط المباشر BLE سيأتي مع ربط الهاردوير.',
  'Back': 'رجوع',
  'Confirm': 'تأكيد',
  'Resume Prescription': 'استئناف الوصفة',
  'Cancel Treatment': 'إلغاء العلاج',
  'Request Clarification': 'طلب استيضاح',
  'Confirm & Reserve Stock': 'تأكيد وحجز المخزون',
  'Refused': 'مرفوض',
  'Missed': 'فائت',
  'Confirm Administered — Give Dose': 'تأكيد الإعطاء — إعطاء الجرعة',
  'Doctor prescribes → pharmacist confirms availability → nurse confirms administration. The wristband turns GREEN after the dose and stays green until the next dose.': 'يصف الطبيب ← يؤكد الصيدلي التوفر ← يؤكد الممرض الإعطاء. يتحول السوار إلى الأخضر بعد الجرعة ويبقى أخضر حتى الجرعة التالية.',
  'Patient Management': 'إدارة المرضى',
  'Manage and monitor registered patients.': 'إدارة ومتابعة المرضى المسجلين.',
  'View and manage patient records.': 'عرض وإدارة سجلات المرضى.',
  'Search patients...': 'ابحث عن المرضى...',
  'Add New Patient': 'إضافة مريض جديد',
  'Manage medication inventory and availability.':
      'إدارة مخزون الأدوية وتوفرها.',
  'Monitor medication stock and expiry dates.':
      'متابعة مخزون الأدوية وتواريخ انتهائها.',
  'Medication Inventory': 'مخزون الأدوية',
  'Add Medication': 'إضافة دواء',
  'Search name, category, manufacturer...':
      'ابحث بالاسم أو التصنيف أو الشركة...',
  'Track prescriptions and treatment schedules.': 'تتبع الوصفات وجداول العلاج.',
  'Medication Order Records': 'سجلات أوامر الأدوية',
  'New Order': 'أمر جديد',
  'Search patient, medication, doctor or order ID...':
      'ابحث عن المريض أو الدواء أو الطبيب أو رقم الأمر...',
  'New Prescription': 'وصفة جديدة',
  'Medication History': 'سجل الأدوية',
  'Every prescription, confirmation and dose from medication tracking.':
      'كل وصفة وتأكيد وجرعة من تتبع الأدوية.',
  'Search by patient, medication, operator or record ID...':
      'ابحث بالمريض أو الدواء أو المسؤول أو رقم السجل...',
  'Total Records': 'إجمالي السجلات',
  'All medication tracking events': 'كل أحداث تتبع الأدوية',
  'Doses Given': 'الجرعات المعطاة',
  'Administered by nurses': 'أعطاها الممرضون',
  'Successful verifications': 'التحققات الناجحة',
  'Doses given of all events': 'الجرعات المعطاة من كل الأحداث',
  'Prescribed': 'موصوف',
  'Pharmacy Confirmed': 'مؤكد من الصيدلية',
  'Clarification': 'استيضاح',
  'Resumed': 'مستأنف',
  'Wristband Light Guide': 'دليل إضاءة السوار',
  'Ready for nurse': 'جاهز للممرض',
  'Follow-up / overdue': 'متابعة / متأخر',
  'Patient': 'المريض',
  'Allergies': 'الحساسية',
  'Regimen': 'النظام العلاجي',
  'Progress': 'التقدم',
  'Priority': 'الأولوية',
  'Next dose': 'الجرعة التالية',
  'Prescribed by': 'وصفه',
  'Pharmacy confirmed': 'تأكيد الصيدلية',
  'Wristband': 'السوار الذكي',
  'Notes': 'ملاحظات',

  // ---------------------------------------------------------- table headers
  'PATIENT': 'المريض',
  'PATIENT ID': 'معرفة المريض',
  'AGE / GENDER': 'العمر / الجنس',
  'BLOOD GROUP': 'فصيلة الدم',
  'CONTACT': 'التواصل',
  'STATUS': 'الحالة',
  'ACTIONS': 'إجراءات',
  'MEDICATION': 'الدواء',
  'CATEGORY': 'التصنيف',
  'DOSAGE': 'الجرعة',
  'FORM': 'الشكل',
  'MANUFACTURER': 'الشركة المصنعة',
  'STOCK': 'المخزون',
  'EXPIRY DATE': 'تاريخ الانتهاء',
  'ORDER ID': 'رقم الأمر',
  'FREQUENCY': 'التكرار',
  'START DATE': 'تاريخ البدء',
  'END DATE': 'تاريخ الانتهاء',
  'Record ID': 'رقم السجل',
  'Medication': 'الدواء',
  'Date & Time': 'التاريخ والوقت',
  'Operator': 'المسؤول',
  'Result': 'النتيجة',
  'Action': 'إجراء',
  'All': 'الكل',
  'Success Rate': 'نسبة النجاح',
  'Total Wristbands': 'إجمالي الأساور',
  'Registered in system': 'مسجلة في النظام',
  'Connected': 'متصل',
  'Currently online': 'متصلة الآن',
  'Disconnected': 'غير متصل',
  'Low Battery': 'بطارية منخفضة',
  'Low battery': 'بطارية منخفضة',
  'Below 20% — charge soon': 'دون 20% — اشحن قريباً',
  'Search wristbands': 'بحث الأساور',
  'Serial or patient name': 'الرقم التسلسلي أو اسم المريض',
  'One smart wristband per patient. Its light mirrors the treatment: amber at pharmacy, teal when ready, green after the nurse\'s dose until the next scheduled dose.': 'سوار ذكي لكل مريض. إضاءته تعكس العلاج: كهرماني لدى الصيدلية، تركوازي عند الجاهزية، وأخضر بعد جرعة الممرض حتى الجرعة التالية.',
  'You do not have permission to access this section.':
      'ليس لديك صلاحية للوصول إلى هذا القسم.',
  'Account': 'الحساب',
  'System': 'النظام',
  'Change Password': 'تغيير كلمة المرور',
  'Are you sure you want to sign out of MediTrace?':
      'هل أنت متأكد من تسجيل الخروج من MediTrace؟',
  'Demo data — will be replaced by database/backend data.':
      'بيانات تجريبية — ستُستبدل ببيانات قاعدة البيانات/الباك إند.',
  'Track prescriptions from doctor to pharmacy to nurse.':
      'تتبّع الوصفات من الطبيب إلى الصيدلية إلى الممرض.',
  'System Operational': 'النظام يعمل بنجاح',
  'View All': 'عرض الكل',
  'View Wristbands': 'عرض الأساور',
  'Smart wristbands': 'الأساور الذكية',
  'Light follows the treatment workflow (simulation)':
      'الإضاءة تتبع سير عمل العلاج (محاكاة)',
  'RESULT': 'النتيجة',
  'TIME': 'الوقت',
  'WRISTBAND': 'السوار',
  'This Week': 'هذا الأسبوع',
  'Today': 'اليوم',
  'Overview': 'نظرة عامة',
  'Latest treatment tracking activity': 'أحدث نشاط لتتبع العلاج',
  'Dose given': 'أُعطيت الجرعة',
  'Green now (dose given)': 'أخضر الآن (أُعطيت الجرعة)',
  'One smart wristband per patient': 'سوار ذكي واحد لكل مريض',
  'Wristbands Status': 'حالة الأساور',
  'CLINICAL VERIFICATION': 'التحقق السريري',
  'No matches in the demo tracking data.':
      'لا توجد نتائج مطابقة في بيانات التتبع التجريبية.',
  'This section is under development.': 'هذا القسم قيد التطوير.',
  'Cases': 'حالة',
  'online': 'متصل',
  'records': 'سجل',
  'Showing': 'عرض',
  'of': 'من',
  'orders': 'طلب',
  'medications': 'دواء',
  'patients': 'مريض',
  'Export': 'تصدير',
  'Verification Records': 'سجلات التحقق',
  'Audit log of previous verification attempts.':
      'سجل تدقيق محاولات التحقق السابقة.',
  'View Details': 'عرض التفاصيل',
  'View details': 'عرض التفاصيل',
  'No records found': 'لا توجد سجلات',
  'No medication tracking records match your search or filter.':
      'لا توجد سجلات تتبع أدوية مطابقة لبحثك أو الفلتر.',
  'Verification Details': 'تفاصيل التحقق',
  'Complete verification audit record': 'سجل تدقيق التحقق الكامل',
  'Export functionality will be connected in a future update.':
      'سيتم ربط وظيفة التصدير في تحديث قادم.',
  'Reset Filters': 'إعادة تعيين الفلاتر',
  'Reset filters': 'إعادة تعيين الفلاتر',
  'Clear search': 'مسح البحث',
  'A Verified result confirms that the patient, medication and medical order matched. It does not indicate that the medication was administered.': 'تؤكد نتيجة «تم التحقق» تطابق المريض والدواء وأمر الطبيب. ولا تعني أن الدواء قد أُعطي.',
  'Note: The wristband light stays green after an administered dose until the next scheduled dose.': 'ملاحظة: يبقى ضوء السوار أخضر بعد الجرعة المُعطاة حتى موعد الجرعة التالية.',
  'Forgot Password?': 'نسيت كلمة المرور؟',
  'Enter your registered email address to request password recovery.':
      'أدخل بريدك المسجل لطلب استعادة كلمة المرور.',
  'Enter your registered email': 'أدخل بريدك المسجل',
  'Submit Request': 'إرسال الطلب',
  'Request Submitted': 'تم إرسال الطلب',
  'Your email address is registered. Password recovery will be available after connecting the authentication backend.':
      'بريدك مسجل. ستتوفر استعادة كلمة المرور بعد ربط باك إند المصادقة.',
  'Back to Sign In': 'العودة إلى تسجيل الدخول',
  'No account found.': 'لا يوجد حساب بهذا البريد.',
  'Healthcare Management & Verification System':
      'نظام إدارة الرعاية الصحية والتحقق',
  'Manage your application preferences and account settings.':
      'إدارة تفضيلات التطبيق وإعدادات الحساب.',
  'Select your preferred application theme.': 'اختر مظهر التطبيق المفضل.',
  'Email Notifications': 'إشعارات البريد الإلكتروني',
  'Receive important updates by email.':
      'تلقّي التحديثات المهمة عبر البريد الإلكتروني.',
  'System Notifications': 'إشعارات النظام',
  'Receive system alerts and updates.': 'تلقّي تنبيهات النظام وتحديثاته.',
  'Security Notifications': 'إشعارات الأمان',
  'Receive alerts about security events.': 'تلقّي تنبيهات أحداث الأمان.',
  'Compact Layout': 'تخطيط مضغوط',
  'Use a more compact interface layout.': 'استخدام تخطيط أكثر إحكاماً للواجهة.',
  'Clinical Hybrid Design': 'التصميم السريري الهجين',
  'MediTrace uses a clinical interface with medical teal accents to maintain a clear and consistent healthcare experience.': 'يستخدم MediTrace واجهة سريرية بلمسات طبية تركوازية لتجربة رعاية صحية واضحة ومتسقة.',
  'Update your account password.': 'تحديث كلمة مرور حسابك.',
  'Two-Factor Authentication': 'المصادقة الثنائية',
  'Manage additional account protection.': 'إدارة حماية إضافية للحساب.',
  'Sign out from your MediTrace account.':
      'تسجيل الخروج من حسابك في MediTrace.',
  'Sign out action is not connected yet.': 'إجراء تسجيل الخروج غير مربوط بعد.',
  'About MediTrace': 'عن MediTrace',
  'MediTrace is a clinical medication verification system designed to support patient identity verification, medication identification, and medication order matching.': 'MediTrace نظام سريري للتحقق من الأدوية يدعم التحقق من هوية المريض وتحديد الدواء ومطابقة أوامر الأدوية.',
  'Clinical Verification System · Version 1.0.0':
      'النظام السريري للتحقق · الإصدار 1.0.0',
  'Clinical Administrator': 'مشرف سريري',
  'This feature will be available in a future release.':
      'ستتوفر هذه الميزة في إصدار قادم.',
  'Light': 'فاتح',
  'Dark': 'داكن',
  'Confirmed treatments': 'علاجات مؤكدة',
  'My prescriptions': 'وصفاتي',
  'Treatments you created': 'العلاجات التي أنشأتها',
  'Not confirmed yet': 'غير مؤكدة بعد',
  'Waiting at pharmacy': 'بانتظار الصيدلية',
  'Pharmacy queue': 'قائمة الصيدلية',
  'Confirmed by me': 'أكّدتها بنفسي',
  'Sent to the nurse': 'أُرسلت إلى الممرض',
  'Ready for administration': 'جاهزة للإعطاء',
  'With nurse now': 'مع الممرض الآن',
  'Due with nurse': 'مستحقة عند الممرض',
  'Treatments to give': 'علاجات للإعطاء',
  'Administered by me': 'أعطيتها بنفسي',
  'Doses you confirmed': 'جرعات أكّدتها',
  'Needs follow-up': 'تحتاج متابعة',
  'Open treatments': 'علاجات مفتوحة',
  'In progress right now': 'قيد التنفيذ الآن',
  'Active users': 'مستخدمون نشطون',
  'Accounts on this hospital': 'حسابات في هذا المستشفى',
  'Administrators': 'المسؤولون',
  'Full-access accounts': 'حسابات بوصول كامل',
  'No authenticated account found.': 'لا يوجد حساب مسجّل الدخول.',
  'Go to Sign In': 'الذهاب إلى تسجيل الدخول',
  'Manage accounts and what each role can do in MediTrace.':
      'إدارة الحسابات وصلاحيات كل دور في MediTrace.',
  'Edit account': 'تعديل الحساب',
  'Delete User': 'حذف المستخدم',
  'Reset Demo Users': 'إعادة تعيين الحسابات التجريبية',
  'Reset Permissions': 'إعادة تعيين الصلاحيات',
  'Restore the four original demo accounts? Accounts you added or edited will be replaced.': 'استعادة الحسابات التجريبية الأربعة الأصلية؟ سيتم استبدال الحسابات التي أضفتها أو عدّلتها.',
  'Restore the default permission set for doctor, nurse and pharmacist roles?':
      'استعادة مجموعة الصلاحيات الافتراضية لأدوار الطبيب والممرض والصيدلي؟',
  'Demo accounts restored.': 'تمت استعادة الحسابات التجريبية.',
  'Permissions restored to defaults.': 'تمت استعادة الصلاحيات الافتراضية.',
  'Account updated.': 'تم تحديث الحساب.',
  'Toggle a permission and it applies immediately. Clinical steps can only belong to their own role.':
      'بدّل أي صلاحية وستُطبّق فوراً. الخطوات السريرية تبقى لدورها فقط.',
  'Changes are saved on this device. In the backend phase, users and permissions move server-side and every change is re-checked on the server.': 'تُحفظ التغييرات على هذا الجهاز. في مرحلة الباك إند تنتقل الحسابات والصلاحيات إلى الخادم ويُعاد فحص كل تغيير هناك.',
  'Delete the account for': 'حذف حساب',
  'deleted.': 'تم الحذف.',
  'deactivated.': 'تم التعطيل.',
  'activated.': 'تم التفعيل.',
  'added as': 'أُضيف كـ',
  'accounts': 'حساب',
  'active — add, edit, deactivate or delete any account':
      'نشط — أضف أو عدّل أو عطّل أو احذف أي حساب',
  'Permissions': 'الصلاحيات',
  'since': 'منذ',
  'member since': 'عضو منذ',
  'Please enter the full name.': 'يرجى إدخال الاسم الكامل.',
  'Please enter the email.': 'يرجى إدخال البريد الإلكتروني.',
  'Password must be at least 6 characters.':
      'يجب أن تكون كلمة المرور 6 أحرف على الأقل.',
  'An account with this email already exists.': 'يوجد حساب بهذا البريد مسبقاً.',
  'User not found.': 'المستخدم غير موجود.',
  'Cannot deactivate the last active administrator.':
      'لا يمكن تعطيل آخر مسؤول نشط.',
  'Cannot delete the last active administrator.': 'لا يمكن حذف آخر مسؤول نشط.',
  'This account is inactive.': 'هذا الحساب غير مفعّل.',
  'Invalid email or password.': 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
  'No account found with this email.': 'لا يوجد حساب بهذا البريد الإلكتروني.',
  'Delete Patient': 'حذف المريض',
  'Delete patient': 'حذف المريض',
  'Edit Patient': 'تعديل المريض',
  'Edit patient': 'تعديل المريض',
  'Patient Details': 'تفاصيل المريض',
  'Patient Status': 'حالة المريض',
  'Age': 'العمر',
  'Phone Number': 'رقم الهاتف',
  'Gender': 'الجنس',
  'Blood Group': 'فصيلة الدم',
  'Registered records': 'سجلات مسجلة',
  'Active Patients': 'المرضى النشطون',
  'Inactive Patients': 'المرضى غير النشطين',
  'Currently inactive': 'غير نشط حالياً',
  'No patients found': 'لا يوجد مرضى',
  'Try changing your search or filters.': 'جرّب تغيير البحث أو الفلاتر.',
  'Are you sure you want to delete': 'هل أنت متأكد من حذف',
  'This action cannot be undone.': 'لا يمكن التراجع عن هذا الإجراء.',
  'yrs': 'سنة',
  'Please enter the patient name.': 'يرجى إدخال اسم المريض.',
  'Name must contain at least 3 characters.':
      'يجب أن يحتوي الاسم على 3 أحرف على الأقل.',
  'Enter a valid age (1–120).': 'أدخل عمراً صحيحاً (1–120).',
  'Enter a valid email address.': 'أدخل بريداً إلكترونياً صحيحاً.',
  'Delete Medication': 'حذف الدواء',
  'All Medications': 'كل الأدوية',
  'Total Medications': 'إجمالي الأدوية',
  'Registered medications': 'أدوية مسجلة',
  'Sufficient stock': 'مخزون كافٍ',
  'Requires restocking': 'يحتاج إعادة طلب',
  'Currently unavailable': 'غير متوفر حالياً',
  'Stock Status': 'حالة المخزون',
  'Category': 'الفئة',
  'Form': 'الشكل',
  'Expiry Date': 'تاريخ الانتهاء',
  'Expiry date must be in the future.':
      'يجب أن يكون تاريخ الانتهاء في المستقبل.',
  'No medications found': 'لا توجد أدوية',
  'units': 'وحدة',
  'Min:': 'الحد الأدنى:',
  'This field is required': 'هذا الحقل مطلوب',
  'Enter a valid whole number': 'أدخل رقماً صحيحاً',
  'Enter at least': 'أدخل على الأقل',
  'characters': 'حرف',
  'Create and manage patient medication orders.':
      'إنشاء وإدارة أوامر أدوية المرضى.',
  'All Orders': 'كل الأوامر',
  'Active Orders': 'الأوامر النشطة',
  'Completed Orders': 'الأوامر المكتملة',
  'Expired Orders': 'الأوامر المنتهية',
  'Currently in progress': 'قيد التنفيذ حالياً',
  'Successfully completed': 'اكتملت بنجاح',
  'Past their end date': 'تجاوزت تاريخ انتهائها',
  'Awaiting activation': 'بانتظار التفعيل',
  'Expired': 'منتهٍ',
  'Order Status': 'حالة الأمر',
  'Clinical Notes': 'ملاحظات سريرية',
  'Administration Route': 'طريق الإعطاء',
  'Start Date': 'تاريخ البدء',
  'End Date': 'تاريخ الانتهاء',
  'No medication orders found': 'لا توجد أوامر أدوية',
  'Delete Medication Order': 'حذف أمر الدواء',
  'Try changing your search or filter criteria.':
      'جرّب تغيير معايير البحث أو الفلتر.',
  'Enter at least 2 characters': 'أدخل حرفين على الأقل',
  'Journey Timeline': 'الخط الزمني للعلاج',
  'Needs doctor follow-up — a dose was refused or missed (wristband red steady).':
      'يحتاج متابعة الطبيب — رُفضت جرعة أو فاتت (السوار أحمر ثابت).',
  'The wristband is GREEN — the dose was given and it will stay green until the next dose at':
      'السوار أخضر — أُعطيت الجرعة وسيبقى أخضر حتى الجرعة التالية في',
  'At Pharmacy': 'لدى الصيدلية',
  'Waiting for confirmation': 'بانتظار التأكيد',
  'With Nurse': 'مع الممرض',
  'Confirmed — ready to give': 'مؤكد — جاهز للإعطاء',
  'Overdue Doses': 'جرعات متأخرة',
  'Search treatments': 'بحث العلاجات',
  'Treatment ID, patient, medication, or status':
      'رقم العلاج أو المريض أو الدواء أو الحالة',
  'No treatments found': 'لا توجد علاجات',
  'Treatments will appear here.': 'ستظهر العلاجات هنا.',
  'Select a treatment': 'اختر علاجاً',
  'Choose a treatment to see its journey.': 'اختر علاجاً لعرض رحلته.',
  'Dose amount': 'مقدار الجرعة',
  'Quantity (doses)': 'الكمية (جرعات)',
  'Frequency': 'التكرار',
  'First dose': 'الجرعة الأولى',
  'Notes (optional)': 'ملاحظات (اختياري)',
  'Route': 'طريق الإعطاء',
  'Oral': 'فموي',
  'Intravenous': 'وريدي',
  'Intramuscular': 'عضلي',
  'Subcutaneous': 'تحت الجلد',
  'Available:': 'المتوفر:',
  'Reserved:': 'المحجوز:',
  'ALLERGY CONFLICT:': 'تعارض حساسية:',
  'is allergic to': 'لديه حساسية من',
  'This prescription is blocked.': 'هذه الوصفة محظورة.',
  'Course:': 'الخطة:',
  'doses': 'جرعة',
  'first': 'الأولى',
  'last': 'الأخيرة',
  'pharmacy SLA': 'مهلة الصيدلية',
  '5 minutes': '5 دقائق',
  '15 minutes': '15 دقيقة',
  'given': 'مُعطاة',
  'Please select a patient and a medication.': 'يرجى اختيار مريض ودواء.',
  'Allergy conflict — prescription blocked.': 'تعارض حساسية — الوصفة محظورة.',
  'Sent back to the doctor for clarification.': 'أُعيد إلى الطبيب للاستيضاح.',
  'Treatment cancelled.': 'تم إلغاء العلاج.',
  'Treatment resumed — back at pharmacy.': 'استؤنف العلاج — عاد إلى الصيدلية.',
  'Reason': 'السبب',
  'Cancel treatment': 'إلغاء العلاج',
  'Dose refused': 'جرعة مرفوضة',
  'Dose missed': 'جرعة فائتة',
  'e.g. Prescription changed': 'مثال: تغيّرت الوصفة',
  'e.g. Patient refused': 'مثال: رفض المريض',
  'Prescription': 'الوصفة',
  'sent to pharmacy — wristband: at pharmacy (amber).':
      'أُرسلت إلى الصيدلية — السوار: لدى الصيدلية (كهرماني).',
  'Select a patient': 'اختر مريضاً',
  'Select a medication': 'اختر دواءً',
  'Enter the dose amount': 'أدخل مقدار الجرعة',
  'Enter a valid quantity': 'أدخل كمية صحيحة',
  'Battery': 'البطارية',
  'Save Link': 'حفظ الربط',
  'Link': 'ربط',
  'Unassigned': 'غير مُسند',
  'Smart wristband': 'سوار ذكي',
  'bands green now': 'أساور خضراء الآن',
  'All Prescriptions': 'كل الوصفات',
  'Doctor → pharmacy → nurse, with current status':
      'الطبيب ← الصيدلية ← الممرض، مع الحالة الحالية',
  'All Recent Activity': 'كل النشاط الأخير',
  'Newest first — patient, medication, result, time, wristband':
      'الأحدث أولاً — المريض، الدواء، النتيجة، الوقت، السوار',
  'Every Wristband': 'كل الأساور',
  'Green now:': 'أخضر الآن:',
  'band(s) — green means dose given until next dose':
      'سوار — الأخضر يعني أُعطيت الجرعة حتى الجرعة التالية',
  'Nurse administered the dose. The wristband turns green until the next dose.':
      'أعطى الممرض الجرعة. يتحول السوار إلى الأخضر حتى الجرعة التالية.',
  'Pharmacy confirmed the treatment and the next dose is scheduled with the nurse.':
      'أكّد الصيدلي العلاج والجرعة التالية مجدولة مع الممرض.',
  'The patient refused or missed a dose. Doctor follow-up is required.':
      'رفض المريض جرعة أو فاتته. متابعة الطبيب مطلوبة.',
  'Treatments Waiting for the Nurse': 'علاجات بانتظار الممرض',
  'Pharmacy confirmed — nurse administration is the final step':
      'أكّدت الصيدلية — إعطاء الممرض هو الخطوة الأخيرة',
  'Nothing waiting': 'لا شيء بانتظار',
  'No treatments are currently with the nurse.':
      'لا توجد علاجات مع الممرض حالياً.',
  'Waiting for Pharmacy Confirmation': 'بانتظار تأكيد الصيدلية',
  'Doctor prescribed — wristband is amber until confirmed':
      'وصفة الطبيب — السوار كهرماني حتى التأكيد',
  'Queue is clear': 'القائمة فارغة',
  'No prescriptions are waiting at the pharmacy.':
      'لا توجد وصفات بانتظار الصيدلية.',
  'Patient:': 'المريض:',
  'Waiting': 'بانتظار',
  'Stock': 'المخزون',
  'min': 'الحد الأدنى',
  'Totals:': 'المجموع:',
  'doses given,': 'جرعة مُعطاة،',
  'follow-ups this week.': 'متابعة هذا الأسبوع.',
  'Off': 'مطفأة',
  'Last seen': 'آخر ظهور',
  'Patient ·': 'المريض ·',
  'Medication ·': 'الدواء ·',
  'available': 'المتوفر',
  'Reset': 'إعادة تعيين',
  'PRIORITY': 'الأولوية',
  'Welcome to MediTrace': 'مرحباً بك في MediTrace',
  'e.g. 500 mg': 'مثال: 500 ملغ',
  '30 minutes': '30 دقيقة',
  'skipped': 'تم تخطيها',
  'Link patient': 'ربط مريض',
  'Re-link': 'إعادة ربط',
  'Every 8 hours': 'كل 8 ساعات',
  'Every 12 hours': 'كل 12 ساعة',
  'Once daily': 'مرة يومياً',
  'Twice daily': 'مرتين يومياً',
  'Male': 'ذكر',
  'Female': 'أنثى',
  'Reason:': 'السبب:',
  'Light:': 'الإضاءة:',
  'Next:': 'التالي:',
  'next dose': 'الجرعة التالية',
  'Profile updated.': 'تم تحديث الملف الشخصي.',
  'Password updated.': 'تم تحديث كلمة المرور.',
  'Login failed.': 'فشل تسجيل الدخول.',
  'The selected account type does not match your account.':
      'نوع الحساب المختار لا يطابق حسابك.',
};
