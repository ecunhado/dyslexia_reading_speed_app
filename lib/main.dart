import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';

void main() {
  LicenseRegistry.addLicense(_fontLicenses);
  runApp(const ReadingSpeedApp());
}

/// Lists the bundled fonts' SIL Open Font Licenses on the licenses page.
Stream<LicenseEntry> _fontLicenses() async* {
  const fonts = [
    ('Montserrat', 'assets/fonts/OFL-Montserrat.txt'),
    ('Source Sans 3', 'assets/fonts/OFL-SourceSans3.txt'),
  ];
  for (final (name, path) in fonts) {
    yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString(path));
  }
}
