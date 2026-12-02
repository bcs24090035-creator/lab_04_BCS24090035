import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'aesthetic_screen.dart';
import 'auth_screen.dart';
import 'database.dart';
import 'models.dart';
import 'theme.dart';
import 'theme_prefs.dart';
import 'wardrobe_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  db = await AppDatabase.open();
  // Final task: read the saved theme before the first frame is drawn.
  final isDarkMode = await ThemePrefs.loadThemeMode();
  runApp(StyleApp(isDarkMode: isDarkMode));
}

class StyleApp extends StatefulWidget {
  const StyleApp({super.key, this.isDarkMode = true});

  /// The theme that was saved the last time the app was used.
  final bool isDarkMode;

  @override
  State<StyleApp> createState() => _StyleAppState();
}

class _StyleAppState extends State<StyleApp> {
  User? _user;
  bool _changingStyle = false;
  late bool _isDarkMode = widget.isDarkMode;

  void _onLogin(User u) => setState(() {
    _user = u;
    _changingStyle = false;
  });

  void _onAestheticSaved(String id) => setState(() {
    _user = User(_user!.id, _user!.email, id);
    _changingStyle = false;
  });

  void _logout() => setState(() => _user = null);

  /// Final task: switch Light/Dark and remember it in secure storage.
  void _toggleTheme() {
    setState(() => _isDarkMode = !_isDarkMode);
    ThemePrefs.saveThemeMode(_isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    final a = aestheticById(_user?.aesthetic);
    final accent = a == null ? AppColors.brand : Color(a.color);

    // Which screen to show: login -> picker -> wardrobe.
    Widget screen;
    if (_user == null) {
      screen = AuthScreen(onLogin: _onLogin);
    } else if (_user!.aesthetic == null || _changingStyle) {
      screen = AestheticPickerScreen(
        user: _user!,
        onSaved: _onAestheticSaved,
        onCancel: _user!.aesthetic == null
            ? null
            : () => setState(() => _changingStyle = false),
        onLogout: _logout,
      );
    } else {
      screen = WardrobeScreen(
        // New key when the style changes, so the wardrobe reloads.
        key: ValueKey('${_user!.id}-${_user!.aesthetic}'),
        user: _user!,
        isDarkMode: _isDarkMode,
        onToggleTheme: _toggleTheme,
        onChangeStyle: () => setState(() => _changingStyle = true),
        onLogout: _logout,
      );
    }

    // Status-bar icons: light on the dark theme, dark on the light theme.
    final overlay = _isDarkMode
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    return MaterialApp(
      title: 'StyleTS',
      debugShowCheckedModeBanner: false,
      theme: appTheme(accent, dark: false),
      darkTheme: appTheme(accent),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlay.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: _isDarkMode
              ? AppColors.bg
              : AppColors.lightBg,
          systemNavigationBarIconBrightness: _isDarkMode
              ? Brightness.light
              : Brightness.dark,
        ),
        child: child!,
      ),
      // Screens fade and slide in when they change.
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: screen,
      ),
    );
  }
}
