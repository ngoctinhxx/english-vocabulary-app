import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

void registerBrandLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Lucide Icons',
    ], await rootBundle.loadString('assets/icons/lucide/LICENSE'));
    yield LicenseEntryWithLineBreaks([
      'Be Vietnam Pro',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
}
