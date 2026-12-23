// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'مدرسة أستو';

  @override
  String get welcome => 'مكان للتعلّم بتأنٍّ.';

  @override
  String get introduction =>
      'اجمع دروس القراءة ومواد الدراسة وتحديثات الحرم الجامعي في مكان واحد.';

  @override
  String get getStarted => 'ابدأ';

  @override
  String get home => 'الرئيسية';

  @override
  String get learningHub => 'مركز التعلّم الخاص بك';

  @override
  String get homeIntroduction =>
      'اختر مكانًا لمتابعة دراستك أو للبقاء على تواصل مع الحرم الجامعي.';

  @override
  String get study => 'الدراسة';

  @override
  String get campus => 'الحرم الجامعي';

  @override
  String get qirat => 'القراءة';

  @override
  String get qiratDescription => 'الكتب والإعلانات والمواد التعليمية';

  @override
  String get pdfReader => 'قارئ PDF';

  @override
  String get readerDescription => 'اقرأ كتابك وتابع';

  @override
  String get audioLessons => 'الدروس الصوتية';

  @override
  String get audioDescription => 'استمع إلى الدروس والتسجيلات';

  @override
  String get downloads => 'التنزيلات';

  @override
  String get downloadsDescription => 'مواد محفوظة للدراسة دون اتصال';

  @override
  String get schedule => 'الجدول';

  @override
  String get scheduleDescription => 'الحصص الأسبوعية وتحديثات القاعات';

  @override
  String get events => 'الفعاليّات';

  @override
  String get eventsDescription => 'التجمّعات القادمة في الحرم الجامعي';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get featureReady => 'هذا القسم جاهز لأول تنفيذ لميزته.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get linkOpenFailed => 'تعذّر فتح هذا الرابط على الجهاز.';

  @override
  String get errorRequestTimeout => 'انتهت مهلة الطلب. حاول مرة أخرى.';

  @override
  String get errorConnection =>
      'تعذّر الاتصال. تحقّق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get errorService => 'أعادت الخدمة خطأً. حاول مرة أخرى لاحقًا.';

  @override
  String get errorCanceled => 'تم إلغاء الطلب.';

  @override
  String get errorGeneric => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get installationSecretMissing => 'لم تُعِد واجهة API سرّ التثبيت.';

  @override
  String get homeAssociation => 'جمعية الطلاب المسلمين في أستو';

  @override
  String get homeLogoLabel => 'شعار جمعية الطلاب المسلمين في أستو';

  @override
  String get homeNotificationsTooltip => 'الإشعارات';

  @override
  String get homeAssalamu => 'السلام عليكم،';

  @override
  String homeDearName(String name) {
    return 'مرحبًا $name';
  }

  @override
  String get homeSeeAll => 'عرض الكل';

  @override
  String get homeUpcomingEvents => 'الفعاليّات القادمة';

  @override
  String get homeRecentEvents => 'الفعاليّات الأخيرة';

  @override
  String get homeNoEvents => 'لا توجد فعاليّات لعرضها الآن.';

  @override
  String get homeAnnouncements => 'الإعلانات';

  @override
  String get homeNoAnnouncements => 'لا توجد إعلانات جديدة.';

  @override
  String get homeKnowledgeTitle => 'العلم مفتاح النجاح';

  @override
  String get homeKnowledgeSubtitle => 'واصل التعلّم والنمو مع مدرسا.';

  @override
  String get homeExploreQirat => 'استكشف القراءة';

  @override
  String get homeContinueLearning => 'واصل التعلّم';

  @override
  String get homeWeeklySchedule => 'الجدول الأسبوعي للقراءة';

  @override
  String get homeWeeklyScheduleSubtitle =>
      'اطّلع على أوقات الحصص والقاعات والجلسة القادمة.';

  @override
  String get homeViewSchedule => 'عرض الجدول';

  @override
  String get homeUpcomingCampusEvents => 'الفعاليّات القادمة في الحرم الجامعي';

  @override
  String get homeStayConnected =>
      'ابقَ على تواصل مع التجمّعات في الحرم الجامعي.';

  @override
  String get homeViewEvents => 'عرض الفعاليّات';

  @override
  String get homeDetailsTba => 'سيتم الإعلان عن التفاصيل';

  @override
  String get qiratMaterialsTitle => 'مواد القراءة';

  @override
  String get qiratNoCurrentKitab => 'لا يوجد كتاب حالي منشور.';

  @override
  String get qiratNoPreviousKitabs => 'لا توجد كتب سابقة بعد.';

  @override
  String get qiratPreviousKitabs => 'الكتب السابقة';

  @override
  String get qiratAnnouncementsTitle => 'إعلانات القراءة';

  @override
  String get qiratNoAnnouncements => 'لا توجد إعلانات بعد.';

  @override
  String get qiratSearchHint => 'ابحث عن كتاب...';

  @override
  String get qiratFilterTooltip => 'تصفية';

  @override
  String get qiratPublished => 'منشور';

  @override
  String get qiratViewAll => 'عرض الكل';

  @override
  String get qiratAllCategories => 'كل الفئات';

  @override
  String get qiratNoResults => 'لا توجد كتب تطابق بحثك.';

  @override
  String qiratCurrentMeta(int count) {
    return 'الكتاب الحالي · $count دروس صوتية';
  }

  @override
  String get qiratPdfSuffix => ' · PDF';

  @override
  String get qiratProgramMaterial => 'مادة من برنامج القراءة';

  @override
  String get qiratOpenPdf => 'فتح PDF';

  @override
  String get qiratListenAudio => 'الاستماع إلى الصوت';

  @override
  String get qiratCompleted => 'مكتمل';

  @override
  String get qiratViewDetails => 'عرض التفاصيل';

  @override
  String get qiratViewWeeklySchedule => 'عرض الجدول الأسبوعي';

  @override
  String get qiratNoPdfUploaded => 'لم يتم رفع PDF لهذا الكتاب';

  @override
  String qiratMaterialFrom(String category) {
    return 'مادة $category من برنامج القراءة.';
  }

  @override
  String get qiratAudioTracks => 'المقاطع الصوتية';

  @override
  String get qiratNoAudioTracks => 'لم يتم رفع مقاطع صوتية لهذا الكتاب.';

  @override
  String get qiratPlayOpensPlayer => 'التشغيل يفتح مشغّل الصوت';

  @override
  String get qiratViewPdf => 'عرض PDF';

  @override
  String get qiratDownloadPdf => 'تنزيل PDF';

  @override
  String qiratLesson(String number) {
    return 'الدرس $number';
  }

  @override
  String get qiratPlay => 'تشغيل';

  @override
  String get qiratDownload => 'تنزيل';

  @override
  String get audioPlayerTitle => 'مشغّل الصوت';

  @override
  String get audioKitabDetails => 'تفاصيل الكتاب';

  @override
  String get audioLoading => 'جارٍ تحميل الصوت…';

  @override
  String get audioUnavailable => 'الصوت غير متاح';

  @override
  String get audioStreaming => 'يُبثّ من خادم مدرسا';

  @override
  String get audioLesson => 'درس صوتي';

  @override
  String get audioProgram => 'برنامج القراءة';

  @override
  String audioProgramWithKitab(String title) {
    return '$title • برنامج القراءة';
  }

  @override
  String get audioDownloadAudio => 'تنزيل الصوت';

  @override
  String audioDownloadAudioWithSize(String size) {
    return 'تنزيل الصوت • $size';
  }

  @override
  String get audioBack30 => 'رجوع 30 ثانية';

  @override
  String get audioForward30 => 'تقدّم 30 ثانية';

  @override
  String get audioFinished => '• انتهى';

  @override
  String get audioNowPlaying => '• يُشغَّل الآن';

  @override
  String get audioPaused => '• متوقّف مؤقتًا';

  @override
  String audioElapsed(String time) {
    return '$time المنقضي';
  }

  @override
  String audioTotal(String time) {
    return '$time الإجمالي';
  }

  @override
  String get audioNoTrack => 'لا يوجد مقطع صوتي متاح لهذا الكتاب.';

  @override
  String audioDownloadFailed(String error) {
    return 'فشل التنزيل: $error';
  }

  @override
  String get eventsTitle => 'فعاليّات المسجد';

  @override
  String eventsCount(int count) {
    return '$count فعاليّات · انقر على بطاقة لعرض تفاصيل الفعالية.';
  }

  @override
  String get eventsNone => 'لم تُنشر فعاليّات بعد.';

  @override
  String get eventsUpcomingTitle => 'الفعاليّات · القادمة';

  @override
  String eventsUpcomingCount(int count) {
    return '$count فعاليّات قادمة · بعد اليوم.';
  }

  @override
  String get eventsNoUpcoming => 'لا توجد فعاليّات قادمة بعد';

  @override
  String get eventsNoUpcomingBody =>
      'لا توجد فعاليّات منشورة بعد اليوم. اطّلع على فعاليّات هذا الأسبوع أو حدّث لاحقًا لتحديثات الحرم الجامعي.';

  @override
  String get eventsRefreshUpcoming => 'تحديث الفعاليّات القادمة';

  @override
  String get eventsViewThisWeek => 'عرض فعاليّات هذا الأسبوع';

  @override
  String get eventsThisWeek => 'هذا الأسبوع';

  @override
  String get eventsThisWeekSelected => 'هذا الأسبوع · محدّد';

  @override
  String get eventsUpcoming => 'القادمة';

  @override
  String get eventsUpcomingSelected => 'القادمة · محدّدة';

  @override
  String get eventsDetailsTitle => 'تفاصيل الفعالية';

  @override
  String get eventsDateLabel => 'التاريخ';

  @override
  String get eventsTimeLabel => 'الوقت';

  @override
  String get eventsLocationLabel => 'الموقع';

  @override
  String get eventsTypeLabel => 'النوع';

  @override
  String eventsCampusTime(String time) {
    return '$time · التوقيت المحلي للحرم الجامعي';
  }

  @override
  String get eventsPastNote => 'أُقيمت هذه الفعالية بالفعل.';

  @override
  String get eventsUpcomingNote =>
      'هذه الفعالية قادمة. تحقّق لاحقًا من التحديثات.';

  @override
  String eventsPosterType(String type) {
    return 'ملصق الفعالية · $type';
  }

  @override
  String eventsNoPosterType(String type) {
    return 'لا يوجد ملصق للفعالية · $type';
  }

  @override
  String eventsLocationValue(String location) {
    return 'الموقع: $location';
  }

  @override
  String eventsTypeValue(String type) {
    return 'النوع: $type';
  }

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsMarkAllRead => 'تعليم الكل كمقروء';

  @override
  String get notificationsNone => 'لا توجد إشعارات بعد.';

  @override
  String get notificationsMarkRead => 'تعليم كمقروء';

  @override
  String get notificationsMarkUnread => 'تعليم كغير مقروء';

  @override
  String notificationsUpdateFailed(String error) {
    return 'تعذّر التحديث: $error';
  }

  @override
  String get profileTitle => 'الملف الشخصي والإعدادات';

  @override
  String get profileDisplayName => 'الاسم المعروض';

  @override
  String get profileDisplayNameSubtitle => 'غيّر طريقة ظهور اسمك';

  @override
  String get profileEnterName => 'أدخل اسمك';

  @override
  String get profileLanguage => 'تفضيل اللغة';

  @override
  String get profileLanguageSubtitle => 'اختر لغتك المفضلة';

  @override
  String get profileNotifications => 'تفضيلات الإشعارات';

  @override
  String get profileNotificationsSubtitle => 'أدر إشعاراتك';

  @override
  String get profileQiratUpdates => 'تحديثات القراءة والمواد الجديدة';

  @override
  String get profileCampusReminders => 'تذكيرات فعاليّات الحرم الجامعي';

  @override
  String get profileSettings => 'الإعدادات';

  @override
  String get profileSettingsSubtitle => 'المظهر والمزيد';

  @override
  String get profileNightMode => 'الوضع الليلي';

  @override
  String get profileNightModeSubtitle => 'استخدم مظهرًا أغمق';

  @override
  String get profileSaveChanges => 'حفظ التغييرات';

  @override
  String get profileCancelEdits => 'إلغاء التعديلات';

  @override
  String get profileChangesNotSaved => 'لم تُحفظ التغييرات';

  @override
  String get profileValidationBody =>
      'يرجى تصحيح الاسم المعروض. ملفك الشخصي المحفوظ سابقًا لم يتغيّر.';

  @override
  String get profileNameError => 'أدخل اسمًا معروضًا (2–50 حرفًا).';

  @override
  String get profileSaved => 'تم حفظ الملف الشخصي.';

  @override
  String profileSaveFailed(String error) {
    return 'تعذّر حفظ الملف الشخصي: $error';
  }

  @override
  String profileAppearanceFailed(String error) {
    return 'تعذّر تحديث المظهر: $error';
  }

  @override
  String profileDeviceLabel(String platform) {
    return 'جهاز $platform · برنامج القراءة';
  }

  @override
  String get profileEnglish => 'الإنجليزية';

  @override
  String get profileAmharic => 'الأمهرية';

  @override
  String get profileArabic => 'العربية';

  @override
  String get profileStudent => 'طالب';

  @override
  String get profileQiratProgram => 'برنامج القراءة';

  @override
  String get downloadNoKitab => 'لم يتم اختيار كتاب.';

  @override
  String get downloadReady => 'جاهز — انقر أدناه لفتح PDF';

  @override
  String get downloadNoPdf => 'لا يوجد PDF متاح لهذا الكتاب';

  @override
  String get downloadStreamed => 'يُبثّ الملف بأمان من خادم مدرسا.';

  @override
  String get downloadPdfNotUploaded => 'لم يتم رفع PDF';

  @override
  String get downloadMaterial => 'تنزيل المادة';

  @override
  String get downloadDone => 'تم · تفاصيل الكتاب';

  @override
  String get downloadOpenPdfReader => 'فتح PDF · قارئ PDF';

  @override
  String downloadFileMeta(String name, String size) {
    return '$name · $size';
  }

  @override
  String downloadOpenFailed(String error) {
    return 'تعذّر فتح الملف: $error';
  }

  @override
  String get scheduleTitle => 'الجدول الأسبوعي للقراءة';

  @override
  String get schedulePreviousWeek => '< الأسبوع السابق';

  @override
  String get scheduleNextWeek => 'الأسبوع القادم >';

  @override
  String scheduleNoClasses(String day) {
    return 'لا توجد حصص قراءة مجدولة ليوم $day.';
  }

  @override
  String get scheduleUpdatedBy => 'يُحدَّث الجدول من قبل فريق برنامج القراءة.';

  @override
  String scheduleStatus(String status) {
    return 'الحالة: $status';
  }
}
