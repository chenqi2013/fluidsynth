import 'package:flutter/material.dart';
import 'dart:ffi' as ffi;
import 'dart:io';
import 'fluidsynth/fluidsynth_ffi.dart';
import 'simple_test.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FluidSynth Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const FluidSynthDemo(title: 'FluidSynth FFI Demo'),
    );
  }
}

class FluidSynthDemo extends StatefulWidget {
  const FluidSynthDemo({super.key, required this.title});

  final String title;

  @override
  State<FluidSynthDemo> createState() => _FluidSynthDemoState();
}

class _FluidSynthDemoState extends State<FluidSynthDemo> {
  String _status = 'Not initialized';
  String _version = 'Unknown';
  bool _isInitialized = false;
  ffi.Pointer<fluid_settings_t>? _settings;
  ffi.Pointer<fluid_synth_t>? _synth;

  @override
  void initState() {
    super.initState();
    // 首先运行简化测试
    testFluidSynth();
    _initializeFluidSynth();
  }

  @override
  void dispose() {
    _cleanupFluidSynth();
    super.dispose();
  }

  void _initializeFluidSynth() {
    try {
      setState(() {
        _status = 'Initializing...';
      });

      // 获取版本信息
      final version = FluidSynth.getVersion();
      if (version != null) {
        setState(() {
          _version = version;
        });
      }

      // 创建设置
      _settings = FluidSynth.newSettings();
      if (_settings == null || _settings!.address == 0) {
        setState(() {
          _status = 'Failed to create settings';
        });
        return;
      }

      // 创建合成器
      _synth = FluidSynth.newSynth(_settings!);
      if (_synth == null || _synth!.address == 0) {
        setState(() {
          _status = 'Failed to create synthesizer';
        });
        return;
      }

      setState(() {
        _status = 'Initialized successfully';
        _isInitialized = true;
      });
    } catch (e) {
      setState(() {
        _status = 'Error: $e';
      });
    }
  }

  void _cleanupFluidSynth() {
    try {
      if (_synth != null) {
        FluidSynth.deleteSynth(_synth!);
        _synth = null;
      }
      if (_settings != null) {
        FluidSynth.deleteSettings(_settings!);
        _settings = null;
      }
      setState(() {
        _status = 'Cleaned up';
        _isInitialized = false;
      });
    } catch (e) {
      setState(() {
        _status = 'Cleanup error: $e';
      });
    }
  }

  void _testBasicFunctions() {
    if (!_isInitialized || _synth == null) {
      setState(() {
        _status = 'Not initialized';
      });
      return;
    }

    try {
      // 测试一些基本功能
      final bindings = fluidSynth;

      // 获取合成器信息
      final polyphony = bindings.fluid_synth_get_polyphony(_synth!);
      final activeVoices = bindings.fluid_synth_get_active_voice_count(_synth!);
      final gain = bindings.fluid_synth_get_gain(_synth!);

      setState(() {
        _status =
            '''Test Results:
Polyphony: $polyphony
Active Voices: $activeVoices
Gain: ${gain.toStringAsFixed(2)}
Version: $_version
All functions working!''';
      });
    } catch (e) {
      setState(() {
        _status = 'Test error: $e';
      });
    }
  }

  void _playTestNote() {
    if (!_isInitialized || _synth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('FluidSynth not initialized')),
      );
      return;
    }

    try {
      final bindings = fluidSynth;

      // 播放一个测试音符 (中央C)
      final result = bindings.fluid_synth_noteon(_synth!, 0, 60, 100);

      if (result == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Note On command sent (no SoundFont loaded)'),
          ),
        );

        // 2秒后停止音符
        Future.delayed(const Duration(seconds: 2), () {
          bindings.fluid_synth_noteoff(_synth!, 0, 60);
        });
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to play note: $result')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error playing note: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FluidSynth Status',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _status,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Version: $_version',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Test Functions',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton(
                          onPressed: _initializeFluidSynth,
                          child: const Text('Reinitialize'),
                        ),
                        ElevatedButton(
                          onPressed: _testBasicFunctions,
                          child: const Text('Test Functions'),
                        ),
                        ElevatedButton(
                          onPressed: _playTestNote,
                          child: const Text('Play Test Note'),
                        ),
                        ElevatedButton(
                          onPressed: _cleanupFluidSynth,
                          child: const Text('Cleanup'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Platform Information',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text('Platform: ${Platform.operatingSystem}'),
                    Text('Version: ${Platform.operatingSystemVersion}'),
                    Text('Is iOS: ${Platform.isIOS}'),
                    Text('Is Android: ${Platform.isAndroid}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'About This Demo',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This demo tests the FluidSynth FFI bindings. '
                      'It initializes the FluidSynth library, creates a synthesizer, '
                      'and tests basic functionality.\n\n'
                      'Note: To actually hear sound, you would need to:\n'
                      '1. Load a SoundFont (.sf2) file\n'
                      '2. Set up audio output\n'
                      '3. Generate and play audio samples\n\n'
                      'This demo focuses on testing the FFI bindings themselves.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
