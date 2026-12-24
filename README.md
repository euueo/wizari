# وزارياتي 1.0.0

## الإعداد (مرة واحدة)
1. Firebase: أنشئ مشروعاً، وأضف تطبيق Android باسم الحزمة `com.wzariati.wzariati`.
2. Authentication ← Sign-in method ← فعّل Google.
3. أنشئ مفتاح توقيع ثابتاً (على الحاسوب أو Termux):
   `keytool -genkeypair -keystore debug.keystore -storepass android -keypass android -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -dname CN=Wzariati`
   - بصمته: `keytool -list -v -keystore debug.keystore -storepass android` ← أضف SHA-1 في إعدادات تطبيق Firebase.
   - `base64 -w0 debug.keystore` ← ضع الناتج في GitHub Secrets باسم `DEBUG_KEYSTORE_B64`. لا ترفع الملف نفسه.
4. نزّل `google-services.json` **بعد** إضافة SHA-1 وضعه في جذر المستودع.
5. ارفع الملفات (مع مجلد `.github`)، ثم Actions ← Build APK، ونزّل الـAPK من Artifacts.

## إضافة محتوى
ضع ملف md في `lib/contact` وأضف سطره في `weo.json`. الإلزامي: `title` و`path`.
الباقي اختياري: `description` `grade` `section` `ss_t` `cover_path` و`"format": "telegram"`.

التحديث يصل دون APK جديد **إذا كان المستودع عاماً** (اسحب الشاشة للأسفل). في المستودع الخاص شغّل البناء يدوياً.
