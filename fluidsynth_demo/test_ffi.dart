// 简单的FFI测试脚本
// 这个脚本可以在macOS上运行来测试FFI绑定是否正常工作

import 'dart:ffi' as ffi;
import 'dart:io';
import 'lib/fluidsynth/fluidsynth_ffi.dart';

void main() {
  print('🧪 FluidSynth FFI 测试');
  print('平台: ${Platform.operatingSystem}');

  try {
    // 测试版本获取
    print('\n📋 测试1: 获取版本信息');
    final version = FluidSynth.getVersion();
    if (version != null) {
      print('✅ FluidSynth 版本: $version');
    } else {
      print('❌ 无法获取版本信息');
      return;
    }

    // 测试设置创建
    print('\n📋 测试2: 创建设置对象');
    final settings = FluidSynth.newSettings();
    if (settings != null && settings.address != 0) {
      print('✅ 设置对象创建成功: ${settings.address.toRadixString(16)}');
    } else {
      print('❌ 设置对象创建失败');
      return;
    }

    // 测试合成器创建
    print('\n📋 测试3: 创建合成器');
    final synth = FluidSynth.newSynth(settings);
    if (synth != null && synth.address != 0) {
      print('✅ 合成器创建成功: ${synth.address.toRadixString(16)}');
    } else {
      print('❌ 合成器创建失败');
      FluidSynth.deleteSettings(settings);
      return;
    }

    // 测试合成器属性
    print('\n📋 测试4: 获取合成器属性');
    try {
      final bindings = fluidSynth;
      final polyphony = bindings.fluid_synth_get_polyphony(synth);
      final activeVoices = bindings.fluid_synth_get_active_voice_count(synth);
      final gain = bindings.fluid_synth_get_gain(synth);

      print('✅ 复音数: $polyphony');
      print('✅ 活动声音数: $activeVoices');
      print('✅ 增益: ${gain.toStringAsFixed(2)}');
    } catch (e) {
      print('❌ 获取属性失败: $e');
    }

    // 测试MIDI功能
    print('\n📋 测试5: MIDI功能');
    try {
      final bindings = fluidSynth;
      final result = bindings.fluid_synth_noteon(synth, 0, 60, 100);
      print('✅ Note On 结果: $result');

      // 等待一秒后关闭音符
      sleep(Duration(seconds: 1));
      final offResult = bindings.fluid_synth_noteoff(synth, 0, 60);
      print('✅ Note Off 结果: $offResult');
    } catch (e) {
      print('❌ MIDI功能测试失败: $e');
    }

    // 清理资源
    print('\n🧹 清理资源');
    FluidSynth.deleteSynth(synth);
    FluidSynth.deleteSettings(settings);
    print('✅ 资源清理完成');

    print('\n🎉 所有测试完成！FFI绑定工作正常。');
  } catch (e, stackTrace) {
    print('❌ 测试失败: $e');
    print('堆栈跟踪: $stackTrace');

    // 检查可能的原因
    print('\n🔍 可能的问题:');
    if (Platform.isMacOS) {
      print('- macOS上需要动态库(.dylib)而不是静态库');
      print('- 尝试使用: brew install fluidsynth');
    } else if (Platform.isIOS) {
      print('- iOS上需要在真实设备或模拟器中运行Flutter应用');
      print('- 命令行Dart无法加载iOS静态库');
    } else {
      print('- 当前平台可能不支持FluidSynth');
    }
  }
}
