/// FluidSynth FFI bindings for Flutter
///
/// This library provides Dart FFI bindings for FluidSynth, allowing Flutter
/// applications to use the FluidSynth software synthesizer for MIDI playback
/// and audio synthesis.
library fluidsynth_ffi;

export 'src/fluidsynth_bindings.dart';

import 'dart:ffi' as ffi;
import 'dart:io' show Platform;
import 'package:ffi/ffi.dart';
import 'src/fluidsynth_bindings.dart';

/// The dynamic library in which the symbols for [FluidSynthBindings] can be found.
const String _libName = 'libfluidsynth_universal';

/// The dynamic library in which the symbols for [FluidSynthBindings] can be found.
final ffi.DynamicLibrary _dylib = () {
  print('🚀 正在加载FluidSynth库...');
  print('📱 平台: ${Platform.operatingSystem}');

  try {
    if (Platform.isIOS) {
      // On iOS, the static library is linked into the app bundle
      print('📦 iOS: 使用进程内静态库');
      final lib = ffi.DynamicLibrary.process();
      print('✅ 库加载成功');
      return lib;
    }
    if (Platform.isMacOS) {
      print('🖥️ macOS: 尝试加载框架');
      return ffi.DynamicLibrary.open('$_libName.framework/$_libName');
    }
    if (Platform.isAndroid || Platform.isLinux) {
      print('🐧 Android/Linux: 尝试加载共享库');
      return ffi.DynamicLibrary.open('lib$_libName.so');
    }
    if (Platform.isWindows) {
      print('🪟 Windows: 尝试加载DLL');
      return ffi.DynamicLibrary.open('$_libName.dll');
    }
    throw UnsupportedError('Unknown platform: ${Platform.operatingSystem}');
  } catch (e) {
    print('❌ 库加载失败: $e');
    rethrow;
  }
}();

/// The bindings to the native functions in [_dylib].
final FluidSynthBindings fluidSynth = FluidSynthBindings(_dylib);

/// FluidSynth wrapper class providing a high-level Dart API
class FluidSynth {
  static final FluidSynthBindings _bindings = fluidSynth;

  /// Get the FluidSynth version string
  static String? getVersion() {
    try {
      final versionPtr = _bindings.fluid_version_str();
      if (versionPtr.address == 0) return null;
      return versionPtr.cast<Utf8>().toDartString();
    } catch (e) {
      return null;
    }
  }

  /// Create a new FluidSynth settings object
  static ffi.Pointer<fluid_settings_t>? newSettings() {
    try {
      print('🔧 尝试创建FluidSynth设置...');
      final settings = _bindings.new_fluid_settings();
      print('📍 new_fluid_settings返回地址: ${settings.address.toRadixString(16)}');
      if (settings.address == 0) {
        print('❌ 设置对象地址为0');
        return null;
      }
      print('✅ 设置对象创建成功');
      return settings;
    } catch (e) {
      print('❌ 创建设置时发生异常: $e');
      return null;
    }
  }

  /// Delete a FluidSynth settings object
  static void deleteSettings(ffi.Pointer<fluid_settings_t> settings) {
    try {
      _bindings.delete_fluid_settings(settings);
    } catch (e) {
      // Handle error silently
    }
  }

  /// Create a new FluidSynth synthesizer
  static ffi.Pointer<fluid_synth_t>? newSynth(
    ffi.Pointer<fluid_settings_t> settings,
  ) {
    try {
      final synth = _bindings.new_fluid_synth(settings);
      return synth.address != 0 ? synth : null;
    } catch (e) {
      return null;
    }
  }

  /// Delete a FluidSynth synthesizer
  static void deleteSynth(ffi.Pointer<fluid_synth_t> synth) {
    try {
      _bindings.delete_fluid_synth(synth);
    } catch (e) {
      // Handle error silently
    }
  }
}
