import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'screens.dart';

const appName = 'وزارياتي'; // غيّر الاسم هنا (واسم الأيقونة في build.yml)
const _apiKey = String.fromEnvironment('FB_API_KEY');
const _webClient = String.fromEnvironment('FB_WEB_CLIENT');

final guest = ValueNotifier(false);
bool firebaseReady = false;
final _google = GoogleSignIn(serverClientId: _webClient);

User? get user => firebaseReady ? FirebaseAuth.instance.currentUser : null;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (_apiKey.isNotEmpty) {
    try {
      await Firebase.initializeApp(
          options: const FirebaseOptions(
        apiKey: _apiKey,
        appId: String.fromEnvironment('FB_APP_ID'),
        messagingSenderId: String.fromEnvironment('FB_SENDER'),
        projectId: String.fromEnvironment('FB_PROJECT'),
      ));
      firebaseReady = true;
    } catch (e) {
      debugPrint('$e');
    }
  }
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    TextStyle f(double s, [FontWeight w = FontWeight.w400, Color c = CupertinoColors.white]) =>
        GoogleFonts.ibmPlexSansArabic(fontSize: s, fontWeight: w, color: c);
    return CupertinoApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: CupertinoThemeData(
        brightness: Brightness.dark,
        primaryColor: CupertinoColors.systemBlue,
        scaffoldBackgroundColor: CupertinoColors.black,
        textTheme: CupertinoTextThemeData(
          textStyle: f(17),
          navTitleTextStyle: f(17, FontWeight.w600),
          navLargeTitleTextStyle: f(34, FontWeight.w700),
          actionTextStyle: f(17, FontWeight.w400, CupertinoColors.systemBlue),
          navActionTextStyle: f(17, FontWeight.w400, CupertinoColors.systemBlue),
        ),
      ),
      builder: (_, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: ValueListenableBuilder(
        valueListenable: guest,
        builder: (_, isGuest, __) => StreamBuilder<User?>(
          stream: firebaseReady ? FirebaseAuth.instance.authStateChanges() : null,
          builder: (_, __) => user != null || isGuest ? const HomeScreen() : const LoginScreen(),
        ),
      ),
    );
  }
}

Future<void> signOut() async {
  if (user != null) {
    await _google.signOut();
    await FirebaseAuth.instance.signOut();
  }
  guest.value = false;
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen> {
  bool busy = false;
  String? error;

  Future<void> login() async {
    setState(() { busy = true; error = null; });
    try {
      if (!firebaseReady) throw 'Firebase غير مُعدّ';
      final account = await _google.signIn();
      if (account != null) {
        final a = await account.authentication;
        await FirebaseAuth.instance.signInWithCredential(
            GoogleAuthProvider.credential(idToken: a.idToken, accessToken: a.accessToken));
        guest.value = false;
      }
    } catch (e) {
      error = 'تعذّر تسجيل الدخول. تحقق من الاتصال وإعداد Firebase.\n$e';
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Spacer(),
              Text(appName,
                  textAlign: TextAlign.center,
                  style: CupertinoTheme.of(context).textTheme.navLargeTitleTextStyle.copyWith(fontSize: 48)),
              const Text('وزارياتك ومراجعك في مكان واحد',
                  textAlign: TextAlign.center, style: TextStyle(color: CupertinoColors.systemGrey)),
              const Spacer(),
              if (error != null)
                Text(error!, maxLines: 4, style: const TextStyle(color: CupertinoColors.systemRed, fontSize: 13)),
              const SizedBox(height: 12),
              CupertinoButton(
                color: CupertinoColors.white,
                borderRadius: BorderRadius.circular(14),
                onPressed: busy ? null : login,
                child: busy
                    ? const CupertinoActivityIndicator(color: CupertinoColors.black)
                    : const Text('G   المتابعة باستخدام Google',
                        style: TextStyle(color: CupertinoColors.black, fontWeight: FontWeight.w600)),
              ),
              CupertinoButton(onPressed: () => guest.value = true, child: const Text('الدخول كضيف')),
            ]),
          ),
        ),
      );
}
