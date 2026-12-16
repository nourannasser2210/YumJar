# تشغيل YumJar على Windows بأقل استهلاك عملي

## أول تشغيل

افتح فولدر التطبيق نفسه في VS Code وثبت إضافتي Flutter وDart. شغّل الأوامر دي في PowerShell. إعدادات المسارات دي للجلسة الحالية فقط وعلى الجهاز اللي اتفحص.

```powershell
Set-Location 'D:\mobile app\uni\YumJar\YumJar_Assets\yumjar'
$env:ANDROID_HOME = 'D:\Android\Sdk'
$env:JAVA_HOME = 'C:\Program Files\Eclipse Adoptium\jdk-25.0.3.9-hotspot'
$env:Path = "$env:JAVA_HOME\bin;$env:ANDROID_HOME\platform-tools;$env:Path"
flutter doctor -v
flutter pub get
flutter devices
flutter run -d chrome --web-port=7357
```

في Chrome استخدم زر Shake the Jar. أول تحميل محتاج إنترنت. في التيرمينال اضغط r بعد حفظ الكود لتحديث الواجهة، وR لإعادة تشغيل التطبيق، وq للإيقاف. من VS Code اختار الجهاز من شريط الحالة وبعدها F5. لو عدلت حزمة فيها كود Android اقفل التشغيل وابدأ تاني.

## Android

الجهاز أظهر حوالي 16 جيجا ذاكرة و12 معالج منطقي. المحاكي الموجود Medium_Phone بنظام x86_64 ومخصص له 2048 ميجا و4 أنوية. ابدأ بالموجود. لو بطيء جرّب تشغيله بنواتين وذاكرة 2048 ميجا، أو موبايل صغير بدقة 720p وصورة Android 35 أو 36 لو متاحة. تجنب فتح أكتر من محاكي. المشروع محدد Gradle بعاملين وذاكرة heap لحد 2 جيجا. حجم التطبيق لوحده مش ضمان إن المحاكي يشتغل.

```powershell
flutter emulators
flutter emulators --launch Medium_Phone
flutter devices
```

لو المحاكي بطيء اقفله الأول وجرب الأمر ده من نافذة PowerShell فيها نفس إعدادات المسارات.

```powershell
& "$env:ANDROID_HOME\emulator\emulator.exe" -avd Medium_Phone -cores 2 -memory 2048
```

بعد ما يفتح شغّل من نافذة المشروع الأمر التالي مع استبدال المعرف لو مختلف.

```powershell
flutter run -d emulator-5554
```

للموبايل فعّل USB debugging واستخدم كابل بيانات ووافق على اتصال الكمبيوتر الموثوق من الموبايل. شغّل adb devices وبعدها flutter devices وخد المعرف مكان DEVICE_ID في flutter run -d DEVICE_ID. لو ظهر unauthorized راجع رسالة الموبايل. جرّب الهز على Home وبعدين افتح Profile واتأكد إن الهز مش بيغير الوصفة.

## لو ظهر خطأ

- JAVA_HOME كان بيشاور على JDK 17 مش موجود. تأكد من ناتج java -version وflutter doctor -v بعد الأوامر فوق. المشروع بيستخدم Gradle 9.1.0 وAGP 9.0.1 وبيستهدف Java 17 في الكود. تجنب تغيير Gradle عشوائياً.
- Android SDK موجود في D:\Android\Sdk. فحص Flutter أبلغ إن Android SDK Command-line Tools ناقصة. استخدم SDK Manager لو موجود أو [أدوات Android المستقلة](https://developer.android.com/studio#command-line-tools-only) وحطها بحيث يبقى عندك cmdline-tools\latest\bin\sdkmanager.bat تحت SDK. شغّل flutter doctor --android-licenses وراجع التراخيص، وبعدها flutter doctor -v. المشروع بيستخدم compileSdk 36 وminSdk 24.
- لو Gradle أو pub فشلوا في تنزيل حزمة، اتأكد من الاتصال بـ pub.dev وGoogle Maven وMaven Central وstorage.googleapis.com. شغّل flutter pub get وبعدها flutter build apk --debug. للمحاكي x86_64 فقط استخدم flutter build apk --debug --target-platform android-x64.
- لو Hive تعذر فتحه اقفل النسخ التانية وراجع المساحة ورسالة Hive startup في التيرمينال واضغط Retry. متحذفش ملفات البيانات. اختبار التخزين موجود في flutter test وبيستخدم فولدر مؤقت منفصل.
- لو الصور مش ظاهرة راجع الاتصال بالـ CDN. لو الوصفات مش بتتحمل جرّب فتح https://dummyjson.com/recipes?limit=0 من نفس الجهاز. التطبيق بيعرض آخر قائمة محفوظة لو موجودة.

