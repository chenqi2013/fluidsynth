/// FluidSynth FFI bindings for Flutter
///
/// This library provides Dart FFI bindings for FluidSynth, allowing Flutter
/// applications to use the FluidSynth software synthesizer for MIDI playback
/// and audio synthesis.
library fluidsynth_ffi;

export 'src/fluidsynth_bindings.dart';

import 'dart:ffi' as ffi;
import 'dart:io' show Platform;
import 'src/fluidsynth_bindings.dart';

/// The dynamic library in which the symbols for [FluidSynthBindings] can be found.
const String _libName = 'fluidsynth';

/// The dynamic library in which the symbols for [FluidSynthBindings] can be found.
final ffi.DynamicLibrary _dylib = () {
  if (Platform.isMacOS || Platform.isIOS) {
    return ffi.DynamicLibrary.open('$_libName.framework/$_libName');
  }
  if (Platform.isAndroid || Platform.isLinux) {
    return ffi.DynamicLibrary.open('lib$_libName.so');
  }
  if (Platform.isWindows) {
    return ffi.DynamicLibrary.open('$_libName.dll');
  }
  throw UnsupportedError('Unknown platform: ${Platform.operatingSystem}');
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
      return versionPtr.cast<ffi.Utf8>().toDartString();
    } catch (e) {
      return null;
    }
  }

  /// Create a new FluidSynth settings object
  static ffi.Pointer<fluid_settings_t>? newSettings() {
    try {
      final settings = _bindings.new_fluid_settings();
      return settings.address != 0 ? settings : null;
    } catch (e) {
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
      ffi.Pointer<fluid_settings_t> settings) {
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
