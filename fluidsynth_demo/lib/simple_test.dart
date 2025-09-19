// 简化的FluidSynth测试
import 'dart:ffi' as ffi;
import 'dart:io';

// 简单的C函数绑定测试
typedef FluidVersionNative = ffi.Pointer<ffi.Char> Function();
typedef FluidVersionDart = ffi.Pointer<ffi.Char> Function();

void testFluidSynth() {
  print('🧪 开始FluidSynth符号测试');

  try {
    // 获取进程内的动态库
    final lib = ffi.DynamicLibrary.process();
    print('✅ 成功获取进程库');

    // 尝试查找fluid_version_str符号
    try {
      final versionFunc = lib.lookup<ffi.NativeFunction<FluidVersionNative>>(
        'fluid_version_str',
      );
      print(
        '✅ 找到fluid_version_str符号: ${versionFunc.address.toRadixString(16)}',
      );

      // 尝试调用函数
      final dartFunc = versionFunc.asFunction<FluidVersionDart>();
      final result = dartFunc();
      print('✅ 函数调用成功，返回地址: ${result.address.toRadixString(16)}');

      if (result.address != 0) {
        // 尝试读取字符串
        print('🎉 FluidSynth函数调用成功，返回了非空指针');
      } else {
        print('⚠️ 函数返回空指针');
      }
    } catch (e) {
      print('❌ 查找或调用fluid_version_str失败: $e');
    }

    // 尝试查找new_fluid_settings符号
    try {
      final settingsFunc = lib
          .lookup<ffi.NativeFunction<ffi.Pointer<ffi.Opaque> Function()>>(
            'new_fluid_settings',
          );
      print(
        '✅ 找到new_fluid_settings符号: ${settingsFunc.address.toRadixString(16)}',
      );
    } catch (e) {
      print('❌ 查找new_fluid_settings失败: $e');
    }
  } catch (e) {
    print('❌ 测试失败: $e');
  }
}
