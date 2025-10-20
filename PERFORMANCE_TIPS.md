# Flutter Performance Optimization Guide

## Quick Commands for Better Performance

### 1. Clean Build (Run this first!)
```bash
flutter clean
flutter pub get
flutter run --release
```

### 2. Use Lighter Mode
```bash
# Profile mode - good balance between debug and release
flutter run --profile
```

### 3. Reduce Memory Usage
```bash
# Run with less memory overhead
flutter run --dart-define=FLUTTER_WEB_USE_SKIA=false
```

### 4. Check What's Slow
```bash
# Profile performance
flutter run --profile --trace-startup
```

## Emulator Optimization

### Best Emulator Settings:
- **Device:** Pixel 5 (smaller screen = faster)
- **API Level:** 33 (Android 13)
- **RAM:** 2048 MB (2 GB)
- **Graphics:** Hardware - GLES 2.0
- **Cold Boot:** Always (don't use snapshots)

### Commands to Restart Fresh
```bash
# Stop all emulators
adb kill-server
adb start-server

# Cold boot emulator
emulator -avd [your_avd_name] -no-snapshot-load
```

## Code Optimization Tips

### 1. Disable Google Maps Temporarily
In `lib/config/app_config.dart`:
```dart
static const bool enableGoogleMaps = false;
```

### 2. Use const Widgets
```dart
// Good
const Text('Hello');

// Bad
Text('Hello');
```

### 3. Avoid Rebuilds
```dart
// Use const constructors
const SizedBox(height: 20);

// Use keys for lists
ListView.builder(
  key: const ValueKey('my-list'),
  ...
)
```

## Alternative: Use Physical Device

### Connect Android Phone:
1. Enable Developer Options
2. Enable USB Debugging
3. Connect via USB
4. Run: `flutter devices`
5. Run: `flutter run`

**This is 5-10x faster than emulator!**

## Memory Management

### Current Heavy Dependencies:
- `google_maps_flutter` - 50+ MB
- `google_fonts` - Downloads fonts
- `fl_chart` - Heavy rendering
- `image_picker` - Memory intensive

### To Temporarily Disable:
Comment out in `pubspec.yaml` and run `flutter pub get`:
```yaml
# google_maps_flutter: ^2.2.5  # Temporarily disabled
```

## System Requirements Check

### Minimum for Good Performance:
- RAM: 8 GB (16 GB recommended)
- CPU: 4 cores (8 recommended)
- SSD: Required (not HDD)
- GPU: Dedicated graphics card (optional but helps)

### Check Your System:
```bash
# Windows
systeminfo | findstr /C:"Total Physical Memory"
systeminfo | findstr /C:"Processor"
```

## Quick Fixes Right Now

### Option 1: Physical Device (FASTEST)
```bash
flutter run
# Select your physical device from list
```

### Option 2: Release Mode (FAST)
```bash
flutter run --release
```

### Option 3: Clean Build (RELIABLE)
```bash
flutter clean
flutter pub get
flutter run
```

### Option 4: Smaller Emulator
- Create Pixel 5 emulator with 2GB RAM
- Use Android 13 (API 33)
- Hardware graphics

## Troubleshooting

### If Emulator Keeps Stopping:
```bash
# Kill all emulators
adb kill-server

# Start fresh
adb start-server
flutter run --release
```

### If Still Slow:
1. Use physical device (best option)
2. Run in release mode
3. Reduce emulator RAM to 2GB
4. Close other applications
5. Disable antivirus temporarily

## Performance Monitoring

### Check Performance:
```bash
flutter run --profile
# Press 'P' to show performance overlay
```

### Check Memory:
```bash
flutter run --profile
# Press 'M' to show memory usage
```
