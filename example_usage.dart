/// Example usage of FluidSynth FFI bindings in Flutter
///
/// This example demonstrates how to:
/// 1. Initialize FluidSynth
/// 2. Load a SoundFont
/// 3. Play MIDI notes
/// 4. Clean up resources

import 'dart:ffi' as ffi;
import 'dart:io';
import 'package:ffi/ffi.dart';

// Import the generated bindings (adjust path as needed)
// import 'package:your_app/fluidsynth/fluidsynth_ffi.dart';

class FluidSynthExample {
  late FluidSynthBindings _bindings;
  ffi.Pointer<fluid_settings_t>? _settings;
  ffi.Pointer<fluid_synth_t>? _synth;
  int _soundFontId = -1;

  /// Initialize FluidSynth
  bool initialize() {
    try {
      // Load the dynamic library
      final dylib = _loadLibrary();
      _bindings = FluidSynthBindings(dylib);

      // Create settings
      _settings = _bindings.new_fluid_settings();
      if (_settings == null || _settings!.address == 0) {
        print('Failed to create FluidSynth settings');
        return false;
      }

      // Configure settings (optional)
      _bindings.fluid_settings_setnum(
          _settings!, 'synth.sample-rate'.toNativeUtf8().cast(), 44100.0);
      _bindings.fluid_settings_setint(
          _settings!, 'synth.polyphony'.toNativeUtf8().cast(), 256);

      // Create synthesizer
      _synth = _bindings.new_fluid_synth(_settings!);
      if (_synth == null || _synth!.address == 0) {
        print('Failed to create FluidSynth synthesizer');
        return false;
      }

      print('FluidSynth initialized successfully');
      return true;
    } catch (e) {
      print('Error initializing FluidSynth: $e');
      return false;
    }
  }

  /// Load a SoundFont file
  bool loadSoundFont(String soundFontPath) {
    if (_synth == null) {
      print('Synthesizer not initialized');
      return false;
    }

    try {
      final pathPtr = soundFontPath.toNativeUtf8().cast<ffi.Char>();
      _soundFontId = _bindings.fluid_synth_sfload(_synth!, pathPtr, 1);
      malloc.free(pathPtr);

      if (_soundFontId == -1) {
        print('Failed to load SoundFont: $soundFontPath');
        return false;
      }

      print('SoundFont loaded successfully: $_soundFontId');
      return true;
    } catch (e) {
      print('Error loading SoundFont: $e');
      return false;
    }
  }

  /// Play a MIDI note
  bool playNote(int channel, int note, int velocity) {
    if (_synth == null) {
      print('Synthesizer not initialized');
      return false;
    }

    try {
      final result =
          _bindings.fluid_synth_noteon(_synth!, channel, note, velocity);
      if (result != 0) {
        print(
            'Failed to play note: channel=$channel, note=$note, velocity=$velocity');
        return false;
      }
      return true;
    } catch (e) {
      print('Error playing note: $e');
      return false;
    }
  }

  /// Stop a MIDI note
  bool stopNote(int channel, int note) {
    if (_synth == null) {
      print('Synthesizer not initialized');
      return false;
    }

    try {
      final result = _bindings.fluid_synth_noteoff(_synth!, channel, note);
      if (result != 0) {
        print('Failed to stop note: channel=$channel, note=$note');
        return false;
      }
      return true;
    } catch (e) {
      print('Error stopping note: $e');
      return false;
    }
  }

  /// Set program (instrument) for a channel
  bool setProgram(int channel, int program) {
    if (_synth == null) {
      print('Synthesizer not initialized');
      return false;
    }

    try {
      final result =
          _bindings.fluid_synth_program_change(_synth!, channel, program);
      if (result != 0) {
        print('Failed to set program: channel=$channel, program=$program');
        return false;
      }
      return true;
    } catch (e) {
      print('Error setting program: $e');
      return false;
    }
  }

  /// Generate audio samples
  /// This is a simplified example - in a real app, you'd integrate with an audio system
  List<double> generateAudio(int sampleCount) {
    if (_synth == null) {
      return [];
    }

    try {
      // Allocate memory for audio buffers
      final leftBuffer =
          malloc.allocate<ffi.Float>(sampleCount * ffi.sizeOf<ffi.Float>());
      final rightBuffer =
          malloc.allocate<ffi.Float>(sampleCount * ffi.sizeOf<ffi.Float>());

      // Generate audio
      _bindings.fluid_synth_write_float(_synth!, sampleCount, leftBuffer.cast(),
          0, 1, rightBuffer.cast(), 0, 1);

      // Convert to Dart list (interleaved stereo)
      final samples = <double>[];
      for (int i = 0; i < sampleCount; i++) {
        samples.add(leftBuffer[i]);
        samples.add(rightBuffer[i]);
      }

      // Clean up
      malloc.free(leftBuffer);
      malloc.free(rightBuffer);

      return samples;
    } catch (e) {
      print('Error generating audio: $e');
      return [];
    }
  }

  /// Clean up resources
  void dispose() {
    try {
      // Unload SoundFont
      if (_soundFontId != -1 && _synth != null) {
        _bindings.fluid_synth_sfunload(_synth!, _soundFontId, 1);
        _soundFontId = -1;
      }

      // Delete synthesizer
      if (_synth != null) {
        _bindings.delete_fluid_synth(_synth!);
        _synth = null;
      }

      // Delete settings
      if (_settings != null) {
        _bindings.delete_fluid_settings(_settings!);
        _settings = null;
      }

      print('FluidSynth disposed successfully');
    } catch (e) {
      print('Error disposing FluidSynth: $e');
    }
  }

  /// Load the appropriate dynamic library for the platform
  ffi.DynamicLibrary _loadLibrary() {
    if (Platform.isIOS) {
      // On iOS, the static library is linked into the app bundle
      return ffi.DynamicLibrary.process();
    } else if (Platform.isAndroid) {
      return ffi.DynamicLibrary.open('libfluidsynth.so');
    } else if (Platform.isMacOS) {
      return ffi.DynamicLibrary.open('libfluidsynth.dylib');
    } else if (Platform.isWindows) {
      return ffi.DynamicLibrary.open('fluidsynth.dll');
    } else if (Platform.isLinux) {
      return ffi.DynamicLibrary.open('libfluidsynth.so.3');
    } else {
      throw UnsupportedError(
          'Platform ${Platform.operatingSystem} is not supported');
    }
  }
}

/// Example usage in a Flutter app
void main() async {
  final fluidSynth = FluidSynthExample();

  try {
    // Initialize FluidSynth
    if (!fluidSynth.initialize()) {
      print('Failed to initialize FluidSynth');
      return;
    }

    // Load a SoundFont (you need to provide a valid .sf2 file)
    // if (!fluidSynth.loadSoundFont('assets/soundfonts/FluidR3_GM.sf2')) {
    //   print('Failed to load SoundFont');
    //   return;
    // }

    // Set program (piano)
    fluidSynth.setProgram(0, 0);

    // Play some notes
    print('Playing C major chord...');
    fluidSynth.playNote(0, 60, 100); // C4
    fluidSynth.playNote(0, 64, 100); // E4
    fluidSynth.playNote(0, 67, 100); // G4

    // Wait a bit (in a real app, you'd handle this differently)
    await Future.delayed(Duration(seconds: 2));

    // Stop notes
    fluidSynth.stopNote(0, 60);
    fluidSynth.stopNote(0, 64);
    fluidSynth.stopNote(0, 67);

    print('Notes stopped');

    // Generate some audio samples (example)
    final samples = fluidSynth.generateAudio(1024);
    print('Generated ${samples.length} audio samples');
  } finally {
    // Always clean up
    fluidSynth.dispose();
  }
}

/// Helper class for MIDI note utilities
class MidiNote {
  static const Map<String, int> noteNames = {
    'C': 0,
    'C#': 1,
    'Db': 1,
    'D': 2,
    'D#': 3,
    'Eb': 3,
    'E': 4,
    'F': 5,
    'F#': 6,
    'Gb': 6,
    'G': 7,
    'G#': 8,
    'Ab': 8,
    'A': 9,
    'A#': 10,
    'Bb': 10,
    'B': 11
  };

  /// Convert note name and octave to MIDI note number
  /// Example: noteToMidi('C', 4) returns 60 (Middle C)
  static int noteToMidi(String noteName, int octave) {
    final noteValue = noteNames[noteName.toUpperCase()];
    if (noteValue == null) {
      throw ArgumentError('Invalid note name: $noteName');
    }
    return (octave + 1) * 12 + noteValue;
  }

  /// Convert MIDI note number to note name and octave
  /// Example: midiToNote(60) returns ['C', 4]
  static List<dynamic> midiToNote(int midiNote) {
    final octave = (midiNote ~/ 12) - 1;
    final noteValue = midiNote % 12;
    final noteName =
        noteNames.entries.firstWhere((entry) => entry.value == noteValue).key;
    return [noteName, octave];
  }
}

/// Example instrument definitions (General MIDI)
class GMInstruments {
  // Piano
  static const int acousticGrandPiano = 0;
  static const int brightAcousticPiano = 1;
  static const int electricGrandPiano = 2;
  static const int honkyTonkPiano = 3;
  static const int electricPiano1 = 4;
  static const int electricPiano2 = 5;

  // Organ
  static const int drawbarOrgan = 16;
  static const int percussiveOrgan = 17;
  static const int rockOrgan = 18;
  static const int churchOrgan = 19;

  // Guitar
  static const int acousticGuitarNylon = 24;
  static const int acousticGuitarSteel = 25;
  static const int electricGuitarJazz = 26;
  static const int electricGuitarClean = 27;

  // Bass
  static const int acousticBass = 32;
  static const int electricBassFinger = 33;
  static const int electricBassPick = 34;

  // Strings
  static const int violin = 40;
  static const int viola = 41;
  static const int cello = 42;
  static const int contrabass = 43;

  // Brass
  static const int trumpet = 56;
  static const int trombone = 57;
  static const int tuba = 58;
  static const int frenchHorn = 60;

  // Percussion (Channel 9)
  static const int drumKit = 128; // Special value for channel 9
}
