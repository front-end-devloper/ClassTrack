// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تتبع الصف';

  @override
  String get loginTitle => 'تسجيل الدخول إلى تتبع الصف';

  @override
  String get welcome => 'مرحبًا بك في تتبع الصف';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get registerPrompt => 'ليس لديك حساب؟ إنشاء حساب';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get accountType => 'نوع الحساب';

  @override
  String get student => 'طالب';

  @override
  String get teacher => 'معلم';

  @override
  String get studentId => 'الرقم الجامعي';

  @override
  String get register => 'تسجيل';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get language => 'اللغة';

  @override
  String get english => 'الإنجليزية';

  @override
  String get arabic => 'العربية';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get loading => 'جارٍ التحميل...';

  @override
  String get noClasses => 'لا توجد صفوف بعد';

  @override
  String get createFirstClass => 'أنشئ صفك الأول';

  @override
  String get noSessions => 'لا توجد جلسات حضور نشطة.';

  @override
  String get attendanceResults => 'نتائج الحضور';

  @override
  String get myClasses => 'صفوفي';

  @override
  String get studentDashboard => 'لوحة الطالب';

  @override
  String get teacherDashboard => 'لوحة المعلم';
}
