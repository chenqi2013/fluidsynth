// Manual FFI bindings for FluidSynth
// This is a simplified version for demonstration purposes

import 'dart:ffi' as ffi;
import 'package:ffi/ffi.dart';

// FluidSynth opaque types
final class fluid_settings_t extends ffi.Opaque {}

final class fluid_synth_t extends ffi.Opaque {}

final class fluid_sfont_t extends ffi.Opaque {}

// FluidSynth bindings class
class FluidSynthBindings {
  final ffi.DynamicLibrary _lib;

  FluidSynthBindings(this._lib);

  // Version functions
  late final ffi.Pointer<ffi.Char> Function() fluid_version_str = _lib
      .lookup<ffi.NativeFunction<ffi.Pointer<ffi.Char> Function()>>(
        'fluid_version_str',
      )
      .asFunction();

  // Settings functions
  late final ffi.Pointer<fluid_settings_t> Function() new_fluid_settings = _lib
      .lookup<ffi.NativeFunction<ffi.Pointer<fluid_settings_t> Function()>>(
        'new_fluid_settings',
      )
      .asFunction();

  late final void Function(ffi.Pointer<fluid_settings_t>)
  delete_fluid_settings = _lib
      .lookup<
        ffi.NativeFunction<ffi.Void Function(ffi.Pointer<fluid_settings_t>)>
      >('delete_fluid_settings')
      .asFunction();

  // Synth functions
  late final ffi.Pointer<fluid_synth_t> Function(ffi.Pointer<fluid_settings_t>)
  new_fluid_synth = _lib
      .lookup<
        ffi.NativeFunction<
          ffi.Pointer<fluid_synth_t> Function(ffi.Pointer<fluid_settings_t>)
        >
      >('new_fluid_synth')
      .asFunction();

  late final void Function(ffi.Pointer<fluid_synth_t>) delete_fluid_synth = _lib
      .lookup<
        ffi.NativeFunction<ffi.Void Function(ffi.Pointer<fluid_synth_t>)>
      >('delete_fluid_synth')
      .asFunction();

  late final int Function(ffi.Pointer<fluid_synth_t>)
  fluid_synth_get_polyphony = _lib
      .lookup<ffi.NativeFunction<ffi.Int Function(ffi.Pointer<fluid_synth_t>)>>(
        'fluid_synth_get_polyphony',
      )
      .asFunction();

  late final int Function(ffi.Pointer<fluid_synth_t>)
  fluid_synth_get_active_voice_count = _lib
      .lookup<ffi.NativeFunction<ffi.Int Function(ffi.Pointer<fluid_synth_t>)>>(
        'fluid_synth_get_active_voice_count',
      )
      .asFunction();

  late final double Function(ffi.Pointer<fluid_synth_t>) fluid_synth_get_gain =
      _lib
          .lookup<
            ffi.NativeFunction<ffi.Float Function(ffi.Pointer<fluid_synth_t>)>
          >('fluid_synth_get_gain')
          .asFunction();

  late final int Function(ffi.Pointer<fluid_synth_t>, double, int)
  fluid_synth_set_gain = _lib
      .lookup<
        ffi.NativeFunction<
          ffi.Int Function(ffi.Pointer<fluid_synth_t>, ffi.Float, ffi.Int)
        >
      >('fluid_synth_set_gain')
      .asFunction<int Function(ffi.Pointer<fluid_synth_t>, double, int)>();

  // MIDI functions
  late final int Function(ffi.Pointer<fluid_synth_t>, int, int, int)
  fluid_synth_noteon = _lib
      .lookup<
        ffi.NativeFunction<
          ffi.Int Function(
            ffi.Pointer<fluid_synth_t>,
            ffi.Int,
            ffi.Int,
            ffi.Int,
          )
        >
      >('fluid_synth_noteon')
      .asFunction();

  late final int Function(ffi.Pointer<fluid_synth_t>, int, int)
  fluid_synth_noteoff = _lib
      .lookup<
        ffi.NativeFunction<
          ffi.Int Function(ffi.Pointer<fluid_synth_t>, ffi.Int, ffi.Int)
        >
      >('fluid_synth_noteoff')
      .asFunction();

  late final int Function(ffi.Pointer<fluid_synth_t>, int, int, int)
  fluid_synth_cc = _lib
      .lookup<
        ffi.NativeFunction<
          ffi.Int Function(
            ffi.Pointer<fluid_synth_t>,
            ffi.Int,
            ffi.Int,
            ffi.Int,
          )
        >
      >('fluid_synth_cc')
      .asFunction();

  late final int Function(ffi.Pointer<fluid_synth_t>, int, int)
  fluid_synth_program_change = _lib
      .lookup<
        ffi.NativeFunction<
          ffi.Int Function(ffi.Pointer<fluid_synth_t>, ffi.Int, ffi.Int)
        >
      >('fluid_synth_program_change')
      .asFunction();

  // SoundFont functions
  late final int Function(
    ffi.Pointer<fluid_synth_t>,
    ffi.Pointer<ffi.Char>,
    int,
  )
  fluid_synth_sfload = _lib
      .lookup<
        ffi.NativeFunction<
          ffi.Int Function(
            ffi.Pointer<fluid_synth_t>,
            ffi.Pointer<ffi.Char>,
            ffi.Int,
          )
        >
      >('fluid_synth_sfload')
      .asFunction();

  late final int Function(ffi.Pointer<fluid_synth_t>, int, int)
  fluid_synth_sfunload = _lib
      .lookup<
        ffi.NativeFunction<
          ffi.Int Function(ffi.Pointer<fluid_synth_t>, ffi.Int, ffi.Int)
        >
      >('fluid_synth_sfunload')
      .asFunction();

  // Audio generation functions
  late final int Function(
    ffi.Pointer<fluid_synth_t>,
    int,
    ffi.Pointer<ffi.Float>,
    int,
    int,
    ffi.Pointer<ffi.Float>,
    int,
    int,
  )
  fluid_synth_write_float = _lib
      .lookup<
        ffi.NativeFunction<
          ffi.Int Function(
            ffi.Pointer<fluid_synth_t>,
            ffi.Int,
            ffi.Pointer<ffi.Float>,
            ffi.Int,
            ffi.Int,
            ffi.Pointer<ffi.Float>,
            ffi.Int,
            ffi.Int,
          )
        >
      >('fluid_synth_write_float')
      .asFunction();
}
