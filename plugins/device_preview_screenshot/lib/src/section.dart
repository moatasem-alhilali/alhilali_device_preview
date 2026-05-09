import 'package:alhilali_device_preview/alhilali_device_preview.dart';
import 'package:flutter/material.dart';

import 'processors/base64.dart';
import 'processors/processor.dart';

/// A plugin that allows the user to take screenshots of its preview.
///
/// To activate the plugin, add a [DevicePreviewScreenshot] instance to
/// the `tools` property of the [DevicePreview].
///
/// This sample shows how to define an app with the plugin.
///
/// ```dart
/// DevicePreview(
///   builder: (context) => MaterialApp(
///      useInheritedMediaQuery: true,
///      locale: DevicePreview.locale(context),
///      builder: DevicePreview.appBuilder,
///      theme: ThemeData.light(),
///      darkTheme: ThemeData.dark(),
///      home: const Home(),
///    ),
///   tools: [
///      ...DevicePreview.defaultTools,
///      const DevicePreviewScreenshot(),
///   ]
/// )
/// ```
class DevicePreviewScreenshot extends StatefulWidget {
  const DevicePreviewScreenshot({
    super.key,
    this.onScreenshot = screenshotAsBase64,
    this.multipleScreenshots = false,
    this.pixelRatio,
  });

  final ScreenshotProcessor onScreenshot;

  /// If enabled, a new item is added to the menu which allows screenshots to be
  /// taken for all available device.
  ///
  /// Make sure to have an adapted [onScreenshot] processor for this ([screenshotAsBase64] won't
  /// be really useful in this case).
  final bool multipleScreenshots;

  /// The pixel ratio used to render exported PNGs.
  ///
  /// When omitted, the currently selected device pixel ratio is used. Increase
  /// this value to export larger marketing-ready screenshots.
  final double? pixelRatio;

  @override
  State<DevicePreviewScreenshot> createState() =>
      _DevicePreviewScreenshotState();
}

class _DevicePreviewScreenshotState extends State<DevicePreviewScreenshot> {
  bool _isLoading = false;

  Future<void> _exportCurrentDevice() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final result = await DevicePreview.screenshot(
        context,
        pixelRatio: widget.pixelRatio,
      );
      if (!mounted) return;
      await widget.onScreenshot(context, result);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _exportAllDevices() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final initialDevice = DevicePreview.selectedDevice(context);
      final devices = DevicePreview.availableDeviceIdentifiers(context);
      for (var device in devices) {
        if (!mounted) break;
        DevicePreview.selectDevice(context, device);
        await Future.delayed(const Duration(milliseconds: 500));
        if (!mounted) break;
        final result = await DevicePreview.screenshot(
          context,
          pixelRatio: widget.pixelRatio,
        );
        if (!mounted) break;
        await widget.onScreenshot(context, result);
      }
      if (!mounted) return;
      DevicePreview.selectDevice(context, initialDevice.identifier);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ToolPanelSection(
      title: 'Screenshot',
      children: [
        ListTile(
          key: const Key('single-screenshot'),
          leading: const Icon(Icons.photo_camera_outlined),
          title: const Text('Export transparent PNG'),
          subtitle: const Text('Current device frame and screen'),
          trailing: _isLoading ? const CircularProgressIndicator() : null,
          onTap: _isLoading ? null : _exportCurrentDevice,
        ),
        if (widget.multipleScreenshots)
          ListTile(
            key: const Key('muliple-screenshot'),
            leading: const Icon(Icons.collections_outlined),
            title: const Text('Export all devices'),
            subtitle: const Text('Transparent PNG for each device'),
            trailing: _isLoading ? const CircularProgressIndicator() : null,
            onTap: _isLoading ? null : _exportAllDevices,
          ),
      ],
    );
  }
}
