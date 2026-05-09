# alhilali_device_preview_screenshot

Screenshot export plugin for [Flutter Device Preview Plus](https://pub.dev/packages/alhilali_device_preview).

Plugin for [Device Preview](https://pub.dev/packages/alhilali_device_preview) that adds a menu action to export the currently previewed device as a transparent PNG.

The exported PNG contains the device frame, screen content, bezels, notches, dynamic islands, and other visible device decorations. It captures only the device preview render layer, so the Device Preview workspace, toolbar, overlays, and editor/app canvas background are excluded.

## Install

Declare it as any other dependency in your `pubspec.yaml` file.

```yaml
dependencies:
  alhilali_device_preview_screenshot: <latest version>
```

Then, add a `DevicePreviewScreenshot` to your `DevicePreview`'s `tools` property.

```dart
import 'package:alhilali_device_preview_screenshot/alhilali_device_preview_screenshot.dart';

DevicePreview(
    // ...
    tools: [
        ...DevicePreview.defaultTools,
        const DevicePreviewScreenshot(),
    ],
),
```

## Usage

Click **Export transparent PNG** from the Device Preview toolbar to create a high-resolution capture of the current device preview.

By default, screenshots are rendered with the selected device pixel ratio. You can override this for larger marketing-ready exports:

```dart
DevicePreviewScreenshot(
  pixelRatio: 4,
  onScreenshot: screenshotAsFiles(outputDirectory),
)
```

### Screenshot storage

You can customize the way your screenshots are saved by updating the `onScreenshot` property of the plugin.

By default, screenshots are displayed as base64 PNG image data in the console *(and saved in your Clipboard)*.

You can also choose to save the screenshot in the local storage of your device by using `screenshotAsFiles(Directory directory)` , or to implement a custom `ScreenshotProcessor`.
