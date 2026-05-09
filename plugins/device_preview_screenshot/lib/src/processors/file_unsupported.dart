import 'processor.dart';

/// Saves screenshots to files on platforms with `dart:io` support.
ScreenshotProcessor screenshotAsFiles(Object directory) {
  throw UnsupportedError(
    'screenshotAsFiles is only available on platforms that support dart:io.',
  );
}
