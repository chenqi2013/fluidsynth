#!/bin/bash

# Build script for FluidSynth iOS static library
# This script builds a universal static library for iOS (arm64) and iOS Simulator (x86_64, arm64)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR"
BUILD_DIR="$PROJECT_DIR/build_ios"
OUTPUT_DIR="$PROJECT_DIR/output"

# Clean previous builds
echo "🧹 Cleaning previous builds..."
rm -rf "$BUILD_DIR"
rm -rf "$OUTPUT_DIR"
mkdir -p "$BUILD_DIR"
mkdir -p "$OUTPUT_DIR"

# Build configurations
CONFIGURATIONS=("Release")
PLATFORMS=("iphoneos" "iphonesimulator")
ARCHITECTURES_DEVICE=("arm64")
ARCHITECTURES_SIMULATOR=("x86_64" "arm64")

echo "🔨 Building FluidSynth static library for iOS..."

# Function to build for a specific platform and architecture
build_for_platform_arch() {
    local platform=$1
    local arch=$2
    local config=$3
    
    echo "📱 Building for $platform ($arch) - $config"
    
    local build_subdir="$BUILD_DIR/${platform}_${arch}_${config}"
    mkdir -p "$build_subdir"
    
    cd "$build_subdir"
    
    # Set up CMake arguments
    local cmake_args=(
        -DCMAKE_BUILD_TYPE="$config"
        -DCMAKE_SYSTEM_NAME=iOS
        -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0
        -DCMAKE_OSX_ARCHITECTURES="$arch"
        -DCMAKE_TOOLCHAIN_FILE="$PROJECT_DIR/ios.toolchain.cmake"
        -DPLATFORM="$platform"
        -DENABLE_BITCODE=OFF
        -DCMAKE_INSTALL_PREFIX="$build_subdir/install"
        -DCMAKE_C_FLAGS="-fPIC -DIOS -D__IOS__"
        -DCMAKE_CXX_FLAGS="-fPIC -DIOS -D__IOS__"
        -f "$PROJECT_DIR/CMakeLists_iOS.txt"
    )
    
    # Configure with CMake
    cmake "${cmake_args[@]}" "$PROJECT_DIR"
    
    # Build
    make -j$(sysctl -n hw.ncpu)
    
    # Install
    make install
    
    echo "✅ Successfully built for $platform ($arch)"
    
    cd "$PROJECT_DIR"
}

# Create iOS CMake toolchain file
create_ios_toolchain() {
    cat > "$PROJECT_DIR/ios.toolchain.cmake" << 'EOF'
# iOS CMake toolchain file

set(CMAKE_SYSTEM_NAME iOS)
set(CMAKE_SYSTEM_VERSION 11.0)

if(NOT DEFINED PLATFORM)
    set(PLATFORM "iphoneos")
endif()

if(PLATFORM STREQUAL "iphoneos")
    set(CMAKE_OSX_SYSROOT iphoneos)
elseif(PLATFORM STREQUAL "iphonesimulator")
    set(CMAKE_OSX_SYSROOT iphonesimulator)
endif()

set(CMAKE_C_COMPILER clang)
set(CMAKE_CXX_COMPILER clang++)
set(CMAKE_OBJC_COMPILER clang)
set(CMAKE_OBJCXX_COMPILER clang++)

set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)

set(CMAKE_C_FLAGS_INIT "-fPIC")
set(CMAKE_CXX_FLAGS_INIT "-fPIC")
EOF
}

# Create the iOS toolchain file
create_ios_toolchain

# Build for all configurations and platforms
for config in "${CONFIGURATIONS[@]}"; do
    # Build for device (arm64)
    for arch in "${ARCHITECTURES_DEVICE[@]}"; do
        PLATFORM="iphoneos" build_for_platform_arch "iphoneos" "$arch" "$config"
    done
    
    # Build for simulator (x86_64, arm64)
    for arch in "${ARCHITECTURES_SIMULATOR[@]}"; do
        PLATFORM="iphonesimulator" build_for_platform_arch "iphonesimulator" "$arch" "$config"
    done
done

echo "🔗 Creating universal binaries..."

# Create universal binaries for each configuration
for config in "${CONFIGURATIONS[@]}"; do
    echo "📦 Creating universal binary for $config"
    
    # Collect all static libraries
    libs=()
    for platform in "${PLATFORMS[@]}"; do
        if [ "$platform" = "iphoneos" ]; then
            archs=("${ARCHITECTURES_DEVICE[@]}")
        else
            archs=("${ARCHITECTURES_SIMULATOR[@]}")
        fi
        
        for arch in "${archs[@]}"; do
            lib_path="$BUILD_DIR/${platform}_${arch}_${config}/lib/libfluidsynth.a"
            if [ -f "$lib_path" ]; then
                libs+=("$lib_path")
            fi
        done
    done
    
    if [ ${#libs[@]} -gt 0 ]; then
        # Create universal binary
        universal_lib="$OUTPUT_DIR/libfluidsynth_universal_$config.a"
        lipo -create "${libs[@]}" -output "$universal_lib"
        
        echo "✅ Created universal library: $universal_lib"
        
        # Show architecture info
        echo "🔍 Architecture info:"
        lipo -info "$universal_lib"
        
        # Copy headers
        header_dir="$OUTPUT_DIR/include"
        mkdir -p "$header_dir"
        
        # Find the first successful build to copy headers from
        for platform in "${PLATFORMS[@]}"; do
            if [ "$platform" = "iphoneos" ]; then
                archs=("${ARCHITECTURES_DEVICE[@]}")
            else
                archs=("${ARCHITECTURES_SIMULATOR[@]}")
            fi
            
            for arch in "${archs[@]}"; do
                install_dir="$BUILD_DIR/${platform}_${arch}_${config}/install"
                if [ -d "$install_dir/include" ]; then
                    cp -R "$install_dir/include/"* "$header_dir/"
                    break 2
                fi
            done
        done
    else
        echo "❌ No libraries found for $config"
    fi
done

# Create a simple library for device-only if needed
device_only_libs=()
for arch in "${ARCHITECTURES_DEVICE[@]}"; do
    lib_path="$BUILD_DIR/iphoneos_${arch}_Release/lib/libfluidsynth.a"
    if [ -f "$lib_path" ]; then
        device_only_libs+=("$lib_path")
    fi
done

if [ ${#device_only_libs[@]} -gt 0 ]; then
    device_lib="$OUTPUT_DIR/libfluidsynth_device.a"
    if [ ${#device_only_libs[@]} -eq 1 ]; then
        cp "${device_only_libs[0]}" "$device_lib"
    else
        lipo -create "${device_only_libs[@]}" -output "$device_lib"
    fi
    echo "✅ Created device-only library: $device_lib"
    lipo -info "$device_lib"
fi

echo ""
echo "🎉 Build completed successfully!"
echo "📁 Output directory: $OUTPUT_DIR"
echo ""
echo "📋 Generated files:"
ls -la "$OUTPUT_DIR"

# Clean up toolchain file
rm -f "$PROJECT_DIR/ios.toolchain.cmake"

echo ""
echo "✨ FluidSynth iOS static library build complete!"
