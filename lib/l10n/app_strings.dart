import 'package:flutter/widgets.dart';

enum AppLanguage { pt, en }

/// All user-facing text, in European Portuguese and English.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  static AppStrings of(BuildContext context) => AppScope.of(context).strings;

  /// The first supported language in the user's preferred [locales].
  static AppLanguage languageFor(Iterable<Locale> locales) {
    for (final locale in locales) {
      switch (locale.languageCode) {
        case 'pt':
          return AppLanguage.pt;
        case 'en':
          return AppLanguage.en;
      }
    }
    return AppLanguage.en;
  }

  bool get _pt => language == AppLanguage.pt;

  Locale get locale => _pt ? const Locale('pt', 'PT') : const Locale('en');

  String get decimalSeparator => _pt ? ',' : '.';

  String get appTitle => _pt ? 'Velocidade de Leitura' : 'Reading Speed';

  String get appTitleTwoLines =>
      _pt ? 'Velocidade\nde leitura' : 'Reading\nspeed';

  String get clinicName => 'Clínica de Dislexia — Dra. Paula Teles';

  // Section titles: a light part followed by a bold part, as on the website.
  (String, String) get timeTitle =>
      _pt ? ('Tempo de', 'leitura') : ('Reading', 'time');
  (String, String) get wordsTitle =>
      _pt ? ('Palavras', 'lidas') : ('Words', 'read');
  (String, String) get scoreTitle =>
      _pt ? ('Palavras', 'por minuto') : ('Words', 'per minute');

  String get start => _pt ? 'Iniciar' : 'Start';
  String get stop => _pt ? 'Parar' : 'Stop';
  String get resume => _pt ? 'Continuar' : 'Continue';
  String get reset => _pt ? 'Repor' : 'Reset';
  String get calculate => _pt ? 'Calcular' : 'Calculate';

  String get statusReady => _pt ? 'Pronto' : 'Ready';
  String get statusRunning => _pt ? 'A cronometrar' : 'Timing';
  String get statusPaused => _pt ? 'Em pausa' : 'Paused';

  String get wpmUnit => _pt ? 'ppm' : 'wpm';
  String get clearWords => _pt ? 'Limpar palavras' : 'Clear words';
  String get deleteDigit => _pt ? 'Apagar último dígito' : 'Delete last digit';

  // Next step, shown under the score until there is one.
  String get hintStart => _pt ? 'Inicie o cronómetro' : 'Start the timer';
  String get hintStop =>
      _pt ? 'Pare no fim da leitura' : 'Stop when reading ends';
  String get hintWords =>
      _pt ? 'Introduza as palavras lidas' : 'Enter the words read';
  String get hintCalculate => _pt ? 'Toque em Calcular' : 'Tap Calculate';
  String get resultOutdated =>
      _pt ? 'Valores alterados — recalcule' : 'Values changed — recalculate';
  String resultBasis(int words, String time) => _pt
      ? '$words ${words == 1 ? 'palavra' : 'palavras'} em $time'
      : '$words ${words == 1 ? 'word' : 'words'} in $time';
  String scoreSemantics(int wordsPerMinute) => _pt
      ? '$wordsPerMinute palavras por minuto'
      : '$wordsPerMinute words per minute';
  String timeSemantics(Duration elapsed) {
    final minutes = elapsed.inMinutes;
    final seconds = elapsed.inSeconds % 60;
    return _pt
        ? 'Tempo de leitura: $minutes min $seconds s'
        : 'Reading time: $minutes min $seconds s';
  }

  String get needTime => _pt
      ? 'Cronometre a leitura antes de calcular.'
      : 'Time the reading before calculating.';
  String get needWords => _pt
      ? 'Introduza o número de palavras lidas.'
      : 'Enter the number of words read.';
  String get sessionCleared => _pt
      ? 'Tempo, palavras e resultado repostos.'
      : 'Time, words and result cleared.';
  String get undo => _pt ? 'Anular' : 'Undo';

  String get languageLabel => _pt ? 'Idioma' : 'Language';
  String languageName(AppLanguage language) =>
      language == AppLanguage.pt ? 'Português' : 'English';
  String languageCode(AppLanguage language) =>
      language == AppLanguage.pt ? 'PT' : 'EN';

  // "How it works" sheet.
  String get howItWorks => _pt ? 'Como funciona' : 'How it works';
  String get aboutIntro => _pt
      ? 'Meça a velocidade de leitura, em palavras por minuto, durante a avaliação.'
      : 'Measure reading speed, in words per minute, during an assessment.';
  List<String> get aboutSteps => _pt
      ? const [
          'Toque em Iniciar quando a leitura começar.',
          'Toque em Parar quando terminar. Se houver uma interrupção, pode continuar depois.',
          'Introduza no teclado o número de palavras lidas.',
          'Toque em Calcular para obter as palavras por minuto.',
        ]
      : const [
          'Tap Start when the reading begins.',
          'Tap Stop when it ends. If the reading is interrupted, you can continue later.',
          'Enter the number of words read on the keypad.',
          'Tap Calculate to get the words per minute.',
        ];
  String get formula => _pt
      ? 'ppm = palavras lidas ÷ tempo de leitura (minutos)'
      : 'wpm = words read ÷ reading time (minutes)';
  String get formulaExample => _pt
      ? 'Exemplo: 150 palavras em 1 min 30 s = 100 ppm'
      : 'Example: 150 words in 1 min 30 s = 100 wpm';
  String get wholeSecondsNote => _pt
      ? 'O cálculo usa os segundos completos do cronómetro: qualquer tempo '
            'entre 00:16,0 e 00:16,9 conta como 16 segundos.'
      : 'The calculation uses the stopwatch\'s whole seconds: any time from '
            '00:16.0 to 00:16.9 counts as 16 seconds.';
  String get shortcutsTitle =>
      _pt ? 'Atalhos de teclado' : 'Keyboard shortcuts';
  List<(String, String)> get shortcuts => _pt
      ? const [
          ('Espaço', 'iniciar / parar'),
          ('0 – 9', 'palavras'),
          ('⌫', 'apagar dígito'),
          ('Delete', 'limpar palavras'),
          ('Enter', 'calcular'),
        ]
      : const [
          ('Space', 'start / stop'),
          ('0 – 9', 'words'),
          ('⌫', 'delete digit'),
          ('Delete', 'clear words'),
          ('Enter', 'calculate'),
        ];
  String get licenses => _pt ? 'Licenças' : 'Licenses';
  String get close => _pt ? 'Fechar' : 'Close';
  String get artworkCredit => _pt
      ? 'Logótipo e ilustrações © Clínica de Dislexia Dra. Paula Teles.'
      : 'Logo and illustrations © Clínica de Dislexia Dra. Paula Teles.';
}

/// Makes the current language, and a way to change it, available below.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.language,
    required this.onLanguageChanged,
    required super.child,
  });

  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  AppStrings get strings => AppStrings(language);

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope above this widget.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => oldWidget.language != language;
}
