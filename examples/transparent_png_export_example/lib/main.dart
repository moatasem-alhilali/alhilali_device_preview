import 'dart:io';
import 'dart:ui';

import 'package:alhilali_device_preview_screenshot/alhilali_device_preview_screenshot.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path_provider/path_provider.dart';

const _androidExportFolder = 'DevicePreviewExports';

final _mediaStore = MediaStore();
late final Directory fallbackExportDirectory;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final documentsDirectory = await getApplicationDocumentsDirectory();
  fallbackExportDirectory = Directory(
    '${documentsDirectory.path}${Platform.pathSeparator}device_preview_exports',
  );
  await fallbackExportDirectory.create(recursive: true);

  if (Platform.isAndroid) {
    await MediaStore.ensureInitialized();
    MediaStore.appFolder = _androidExportFolder;
  }

  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      tools: [
        ...DevicePreview.defaultTools,
        DevicePreviewScreenshot(
          pixelRatio: 4,
          multipleScreenshots: true,
          onScreenshot: _screenshotAsPublicImage(),
        ),
      ],
      builder: (context) => const MarketingPreviewApp(),
    ),
  );
}

ScreenshotProcessor _screenshotAsPublicImage() {
  return (context, screenshot) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = '${screenshot.device.identifier}_$timestamp.png';

    if (!Platform.isAndroid) {
      await screenshotAsFiles(fallbackExportDirectory)(context, screenshot);
      return;
    }

    if (screenshot.format != ImageByteFormat.png) {
      throw UnsupportedError('MediaStore export expects PNG screenshot bytes.');
    }

    final tempDirectory = await getTemporaryDirectory();
    final tempFile = File(
      '${tempDirectory.path}${Platform.pathSeparator}$fileName',
    );
    await tempFile.writeAsBytes(screenshot.bytes, flush: true);

    final saveInfo = await _mediaStore.saveFile(
      tempFilePath: tempFile.path,
      dirType: DirType.photo,
      dirName: DirName.pictures,
    );

    if (saveInfo == null) {
      throw StateError('MediaStore did not return save information.');
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Saved to Pictures/$_androidExportFolder/${saveInfo.name}',
          ),
        ),
      );
    }
  };
}

class MarketingPreviewApp extends StatelessWidget {
  const MarketingPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Transparent PNG Export Example',
      // ignore: deprecated_member_use
      useInheritedMediaQuery: true,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006D77)),
        useMaterial3: true,
      ),
      home: const PreviewHomePage(),
    );
  }
}

class PreviewHomePage extends StatefulWidget {
  const PreviewHomePage({super.key});

  @override
  State<PreviewHomePage> createState() => _PreviewHomePageState();
}

class _PreviewHomePageState extends State<PreviewHomePage> {
  int _downloads = 1280;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBF8),
      appBar: AppBar(title: const Text('Launch Metrics'), centerTitle: false),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Marketing screenshot demo',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Use Device Preview to export this framed screen as a transparent PNG.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          _MetricCard(
            icon: Icons.download_rounded,
            label: 'Downloads',
            value: _downloads.toString(),
            color: const Color(0xFF006D77),
          ),
          const SizedBox(height: 12),
          const _MetricCard(
            icon: Icons.star_rounded,
            label: 'Average rating',
            value: '4.9',
            color: Color(0xFFE29578),
          ),
          const SizedBox(height: 12),
          const _MetricCard(
            icon: Icons.trending_up_rounded,
            label: 'Weekly growth',
            value: '+24%',
            color: Color(0xFF83C5BE),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: () => setState(() => _downloads += 37),
            icon: const Icon(Icons.add_chart_rounded),
            label: const Text('Simulate activity'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(_exportLocationLabel())),
              );
            },
            icon: const Icon(Icons.folder_open_rounded),
            label: const Text('Show export path'),
          ),
        ],
      ),
    );
  }
}

String _exportLocationLabel() {
  if (Platform.isAndroid) {
    return 'Exports folder: Pictures/$_androidExportFolder';
  }

  return 'Exports folder: ${fallbackExportDirectory.path}';
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2ECE8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF5A6864),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
