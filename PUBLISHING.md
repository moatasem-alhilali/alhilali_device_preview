# Publishing

This fork is published under new package names to avoid confusion with the original packages:

1. `alhilali_device_frame`
2. `alhilali_device_preview`
3. `alhilali_device_preview_screenshot`

The original MIT license and copyright notices are preserved.

## Before Publishing

Create the GitHub repository:

```text
https://github.com/moatasem-alhilali/alhilali_device_preview
```

Sign in to pub.dev with the Google account that owns the packages, then optionally create the verified publisher:

```text
mostasem.dev
```

Pub.dev will give you a DNS TXT record. Add it in your domain DNS panel, then finish verification on pub.dev.

## Publish Order

Publish the packages in dependency order.

### 1. Device Frame

```powershell
cd device_frame
dart pub publish --dry-run
dart pub publish
```

### 2. Device Preview

Wait until `alhilali_device_frame` is visible on pub.dev, then:

```powershell
cd ..\device_preview
dart pub publish --dry-run
dart pub publish
```

### 3. Screenshot Plugin

Wait until `alhilali_device_preview` is visible on pub.dev, then:

```powershell
cd ..\plugins\device_preview_screenshot
dart pub publish --dry-run
dart pub publish
```

## Notes

- Publish from a clean git state after committing all changes.
- `devtools_device_preview` is marked `publish_to: none` and is not part of the first public release.
- The example at `examples/transparent_png_export_example` is for local testing and uses path dependencies.
