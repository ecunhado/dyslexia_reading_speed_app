import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';

import 'l10n/app_strings.dart';
import 'session/reading_session.dart';
import 'theme/brand.dart';
import 'ui/home_page.dart';
import 'ui/keep_screen_on.dart';

class ReadingSpeedApp extends StatefulWidget {
  const ReadingSpeedApp({
    super.key,
    this.session,
    this.initialLanguage,
    this.wakeLock,
  });

  /// Session to show; one is created if omitted. Tests pass their own to
  /// control the clock.
  final ReadingSession? session;

  /// Starting language; follows the device's languages if omitted.
  final AppLanguage? initialLanguage;

  /// Keeps the screen on while timing; the device's own lock if omitted.
  final ScreenWakeLock? wakeLock;

  @override
  State<ReadingSpeedApp> createState() => _ReadingSpeedAppState();
}

class _ReadingSpeedAppState extends State<ReadingSpeedApp> {
  late final ReadingSession _session = widget.session ?? ReadingSession();
  late AppLanguage _language =
      widget.initialLanguage ??
      AppStrings.languageFor(PlatformDispatcher.instance.locales);

  @override
  void dispose() {
    if (widget.session == null) _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(_language);
    return AppScope(
      language: _language,
      onLanguageChanged: (language) => setState(() => _language = language),
      child: MaterialApp(
        title: strings.appTitle,
        debugShowCheckedModeBanner: false,
        theme: buildBrandTheme(),
        locale: strings.locale,
        supportedLocales: const [
          Locale('pt', 'PT'),
          Locale('pt'),
          Locale('en'),
        ],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        // Large accessibility text is honoured up to the point where the
        // single-screen layout still fits.
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: child!,
        ),
        home: HomePage(session: _session, wakeLock: widget.wakeLock),
      ),
    );
  }
}
