#!/usr/bin/env python3

import os
import re

def modify_pbxproj():
    """修改Xcode项目文件以添加静态库链接"""
    
    pbxproj_path = "ios/Runner.xcodeproj/project.pbxproj"
    
    if not os.path.exists(pbxproj_path):
        print("❌ 找不到project.pbxproj文件")
        return False
    
    print("🔧 正在配置Xcode项目...")
    
    # 读取项目文件
    with open(pbxproj_path, 'r') as f:
        content = f.read()
    
    # 检查是否已经添加了静态库
    if 'libfluidsynth_universal.a' in content:
        print("✅ 静态库已经添加到项目中")
        return True
    
    # 添加静态库引用
    # 找到文件引用部分
    file_refs_pattern = r'(\/\* Begin PBXFileReference section \*\/.*?\/\* End PBXFileReference section \*\/)'
    file_refs_match = re.search(file_refs_pattern, content, re.DOTALL)
    
    if file_refs_match:
        # 添加静态库文件引用
        lib_ref = '''		FLUIDLIB001 /* libfluidsynth_universal.a */ = {isa = PBXFileReference; lastKnownFileType = archive.ar; path = libfluidsynth_universal.a; sourceTree = "<group>"; };
'''
        new_file_refs = file_refs_match.group(1).replace('/* End PBXFileReference section */', lib_ref + '/* End PBXFileReference section */')
        content = content.replace(file_refs_match.group(1), new_file_refs)
    
    # 添加到链接阶段
    link_phase_pattern = r'(\/\* Begin PBXFrameworksBuildPhase section \*\/.*?files = \()(.*?)(\);)'
    link_phase_match = re.search(link_phase_pattern, content, re.DOTALL)
    
    if link_phase_match:
        # 添加静态库到链接阶段
        lib_build = '''				FLUIDLIB002 /* libfluidsynth_universal.a in Frameworks */,
'''
        new_link_phase = link_phase_match.group(1) + lib_build + link_phase_match.group(2) + link_phase_match.group(3)
        content = content.replace(link_phase_match.group(0), new_link_phase)
    
    # 添加构建文件引用
    build_files_pattern = r'(\/\* Begin PBXBuildFile section \*\/.*?)(\/\* End PBXBuildFile section \*\/)'
    build_files_match = re.search(build_files_pattern, content, re.DOTALL)
    
    if build_files_match:
        lib_build_file = '''		FLUIDLIB002 /* libfluidsynth_universal.a in Frameworks */ = {isa = PBXBuildFile; fileRef = FLUIDLIB001 /* libfluidsynth_universal.a */; };
'''
        new_build_files = build_files_match.group(1) + lib_build_file + build_files_match.group(2)
        content = content.replace(build_files_match.group(0), new_build_files)
    
    # 保存修改后的文件
    with open(pbxproj_path, 'w') as f:
        f.write(content)
    
    print("✅ 已添加静态库到Xcode项目")
    return True

def add_build_settings():
    """添加构建设置"""
    print("📝 请手动在Xcode中添加以下设置：")
    print("1. Build Settings > Other Linker Flags: 添加 -lc++")
    print("2. Build Settings > Library Search Paths: 添加 $(SRCROOT)")
    print("3. Build Settings > Header Search Paths: 添加 $(SRCROOT)")

if __name__ == "__main__":
    print("🚀 开始配置FluidSynth iOS项目...")
    
    if modify_pbxproj():
        add_build_settings()
        print("\n✅ 配置完成！请重新运行Flutter应用。")
    else:
        print("\n❌ 配置失败，请手动配置Xcode项目。")
