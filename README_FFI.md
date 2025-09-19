# FluidSynth iOS FFI Bindings

This project provides Dart FFI bindings for FluidSynth and compiled iOS static libraries for Flutter integration.

## 📦 Generated Files

### 1. Dart FFI Bindings
- **File**: `lib/fluidsynth_ffi.dart` - Main library export
- **File**: `lib/src/fluidsynth_bindings.dart` - Generated FFI bindings
- **Configuration**: `ffigen.yaml` - FFigen configuration file

### 2. iOS Static Libraries
Located in the `output/` directory:

- **`libfluidsynth_ios_device.a`** - iOS Device library (arm64)
- **`libfluidsynth_ios_simulator_x86_64.a`** - iOS Simulator library (x86_64)
- **`libfluidsynth_universal.a`** - Universal library (arm64 + x86_64)
- **`include/`** - Header files for C/C++ integration

### 3. Build Scripts
- **`build_simple.sh`** - Simple command-line build script
- **`build_ios_static.sh`** - Advanced build script with CMake
- **`CMakeLists_iOS.txt`** - CMake configuration for iOS

## 🚀 Usage in Flutter

### 1. Add Dependencies

Add to your `pubspec.yaml`:

```yaml
dependencies:
  ffi: ^2.0.0
```

### 2. Copy Files to Your Flutter Project

```bash
# Copy the Dart bindings
cp -r lib/ your_flutter_project/lib/fluidsynth/

# Copy the static library (choose one)
cp output/libfluidsynth_universal.a your_flutter_project/ios/
# OR for device-only
cp output/libfluidsynth_ios_device.a your_flutter_project/ios/

# Copy headers
cp -r output/include/ your_flutter_project/ios/
```

### 3. Configure iOS Project

In your Flutter project's `ios/Runner.xcodeproj`:

1. **Add the static library**:
   - Drag `libfluidsynth_universal.a` into your Xcode project
   - Add to "Link Binary With Libraries"

2. **Add system frameworks**:
   - AudioToolbox.framework
   - CoreAudio.framework
   - CoreFoundation.framework
   - Foundation.framework

3. **Add header search paths**:
   - Add the path to the `include/` directory

### 4. Use in Dart Code

```dart
import 'package:your_app/fluidsynth/fluidsynth_ffi.dart';

void example() {
  // Get FluidSynth version
  String? version = FluidSynth.getVersion();
  print('FluidSynth version: $version');
  
  // Create settings
  final settings = FluidSynth.newSettings();
  if (settings != null) {
    // Create synthesizer
    final synth = FluidSynth.newSynth(settings);
    if (synth != null) {
      // Use the synthesizer...
      
      // Clean up
      FluidSynth.deleteSynth(synth);
    }
    FluidSynth.deleteSettings(settings);
  }
}
```

## 🔧 Advanced Usage

### Direct FFI Bindings

For advanced usage, you can use the generated bindings directly:

```dart
import 'dart:ffi' as ffi;
import 'package:your_app/fluidsynth/src/fluidsynth_bindings.dart';

void advancedExample() {
  final bindings = FluidSynthBindings(ffi.DynamicLibrary.open('libfluidsynth.dylib'));
  
  // Use bindings directly
  final settings = bindings.new_fluid_settings();
  final synth = bindings.new_fluid_synth(settings);
  
  // Load a SoundFont
  final sfontId = bindings.fluid_synth_sfload(
    synth, 
    'path/to/soundfont.sf2'.toNativeUtf8().cast<ffi.Char>(), 
    1
  );
  
  // Play a note
  bindings.fluid_synth_noteon(synth, 0, 60, 100); // Channel 0, Middle C, Velocity 100
  
  // Clean up
  bindings.delete_fluid_synth(synth);
  bindings.delete_fluid_settings(settings);
}
```

## 🏗️ Building from Source

### Prerequisites
- Xcode 12.0 or later
- Flutter SDK
- Dart SDK with FFigen

### Regenerate FFI Bindings

```bash
# Install FFigen
flutter pub get

# Generate bindings
dart run ffigen --config ffigen.yaml
```

### Rebuild Static Libraries

```bash
# Using Xcode (recommended)
xcodebuild -project fluid.xcodeproj -scheme fluid -configuration Release -sdk iphoneos -arch arm64 build
xcodebuild -project fluid.xcodeproj -scheme fluid -configuration Release -sdk iphonesimulator -arch x86_64 build

# Using the build script
./build_simple.sh
```

## 📋 Library Architecture Support

| Library | iOS Device | iOS Simulator |
|---------|------------|---------------|
| `libfluidsynth_ios_device.a` | arm64 | ❌ |
| `libfluidsynth_ios_simulator_x86_64.a` | ❌ | x86_64 |
| `libfluidsynth_universal.a` | arm64 | x86_64 |

## ⚠️ Important Notes

1. **SoundFont Files**: You'll need SoundFont (.sf2) files for audio synthesis
2. **Audio Permissions**: Make sure your app requests appropriate audio permissions
3. **Background Audio**: Configure your app for background audio if needed
4. **Memory Management**: Always clean up FluidSynth objects to prevent memory leaks

## 🐛 Troubleshooting

### Common Issues

1. **Library not found**: Make sure the static library is properly linked in Xcode
2. **Missing symbols**: Ensure all required frameworks are linked
3. **Architecture mismatch**: Use the universal library for both device and simulator support

### Build Issues

If you encounter build issues:

1. Clean the Xcode build folder
2. Ensure all dependencies are properly configured
3. Check that header search paths are correct
4. Verify that the static library architecture matches your target

## 📚 FluidSynth Documentation

For detailed FluidSynth API documentation, refer to:
- [FluidSynth Official Documentation](http://www.fluidsynth.org/)
- [FluidSynth API Reference](http://www.fluidsynth.org/api/)

## 📄 License

This project maintains the same license as FluidSynth (LGPL 2.1). See the original FluidSynth license for details.

---

**Generated with ffigen and built with Xcode**  
FluidSynth version: 1.1.9 (iOS modified)
