# جرس المعلّم 6.2.0

تطبيق أندرويد للمعلمين لتنظيم الحصص وتنبيه بدايتها ونهايتها. الواجهة ومنطق الجدول مكتوبان بلغة Dart باستخدام Flutter. يتولى كود Kotlin التنبيهات المحلية ونغمات النظام والهزّاز وأداة الشاشة الرئيسية. تبقى بيانات الجدول والإعدادات على الجهاز.

[تنزيل APK الموقّع](https://github.com/test-iq11/bell/releases/download/v6.2.0/Bell-6.2.0.apk) · [الإصدار 6.2.0](https://github.com/test-iq11/bell/releases/tag/v6.2.0) · [حالة البناء](https://github.com/test-iq11/bell/actions/workflows/build-apk.yml)

## ملفات المشروع

يمكنك تصفّح [واجهة التطبيق](lib/main.dart) و[منطق الجدول](lib/domain.dart) و[خدمات أندرويد](android/app/src/main/kotlin/com/school/teacherbell) و[الاختبارات](test) مباشرة. يحدّد [pubspec.yaml](pubspec.yaml) الإصدار والتبعيات.

**Source for reviewers.** This repository contains the Flutter and Android source for Teacher Bell 6.2.0 (build 63). Start with [lib/](lib/), [android/](android/) and [assets/](assets/). The [build workflow](.github/workflows/build-apk.yml) runs from the repository root. Signed packages are available in [Releases](https://github.com/test-iq11/bell/releases/tag/v6.2.0).

## لقطات من التطبيق

<p>
  <img src="store/6.2.0/01-today.png" alt="الحصة الحالية" width="29%">
  <img src="store/6.2.0/02-schedule.png" alt="الجدول الأسبوعي" width="29%">
  <img src="store/6.2.0/06-night.png" alt="المظهر الليلي" width="29%">
</p>

[جميع اللقطات والأيقونة](store/6.2.0) · تعرض الصور جدولًا توضيحيًا.

## التثبيت

حمّل ملف APK من صفحة إصدار v6.2.0 لتثبيته مباشرة على هاتف أندرويد 7 أو أحدث. ملف AAB مخصّص للمتاجر التي تدعمه. يستخدم الإصدار توقيعًا خاصًا بالمشروع. إذا كان لديك إصدار تجريبي بتوقيع مختلف فلن يقبل أندرويد التحديث فوقه. احتفظ بجدولك قبل إزالة أي نسخة سابقة.

## النغمات والاهتزاز

- من «الإعدادات» افتح «نغمة الجرس» واختر «من نغمات الهاتف» لعرض قائمة رنّات أندرويد. لإضافة ملف شخصي اختر «ملف صوتي من الهاتف». الإلغاء لا يغيّر النغمة السابقة.
- لتخصيص حصة، اضغط مطوّلًا على الحصة في الجدول واختر «نغمة وتذكير هذه الحصة». جرّب الصوت ثم احفظ الاختيارات.
- من إعدادات الهزّاز اختر «تجربة النمط». تحقّق من عدد النبضات وزر الإيقاف. لفحص التنبيه عند قفل الشاشة، فعّل الإشعارات والتنبيهات الدقيقة ثم اختر «اختبار بعد دقيقة» واقفل الشاشة. قد تمنع إعدادات الهاتف أو قناة الإشعار الاهتزاز الفعلي.
- تتطلب نغمات النظام والاستجابة الفعلية لمحرك الاهتزاز التحقق على هاتف.

## البناء

معرّف الحزمة هو `com.school.teacherbell` ورقم البناء 63. استخدم Flutter 3.41.0 وDart 3.11.0 وJDK 17 وAndroid SDK 36 وNDK 28.2.13676358 وCMake 3.22.1 وGradle 8.14 عبر المشغّل المرفق. من مجلد المشروع شغّل الأوامر التالية.

```sh
flutter pub get --enforce-lockfile
flutter analyze --no-pub --fatal-infos
flutter test --no-pub test tool/ui_capture.dart
dart tool/check_domain.dart
flutter build apk --release --no-pub
flutter build appbundle --release --no-pub
(cd android && ./gradlew :app:testReleaseUnitTest)
```

يبني GitHub Actions المشروع مباشرة بعد كل تحديث للفرع الرئيسي. ينتج ملفات غير موقّعة للفحص. للتثبيت على الهاتف استخدم APK الموقّع من صفحة الإصدار.

## التوقيع المحلي

يحتاج التوقيع إلى مخزن PKCS12 بمفتاح اسمه `bell` وكلمة مرور واحدة للمخزن والمفتاح. احتفظ بالملفين خارج المستودع، واستعمل مفتاح النشر نفسه لكل تحديث. بدون المتغيرين ينتج Gradle ملفات غير موقّعة.

```sh
export BELL_KEYSTORE="/private/path/Bell-release.p12"
export BELL_PASSWORD_FILE="/private/path/Bell-password.txt"
flutter build apk --release --no-pub
flutter build appbundle --release --no-pub
```

راجع متطلبات المتجر قبل الإرسال وتحقّق من التوقيع ومعرّف التطبيق ورقم البناء. ملفات المفتاح وكلمة المرور غير مرفقة مع المصدر.
