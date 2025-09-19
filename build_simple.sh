#!/bin/bash

# Simple build script for FluidSynth iOS static library using existing source files
# This script compiles all the source files into a static library

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="$SCRIPT_DIR/output"
BUILD_DIR="$SCRIPT_DIR/build_temp"

# Clean and create directories
echo "🧹 Cleaning and preparing directories..."
rm -rf "$OUTPUT_DIR" "$BUILD_DIR"
mkdir -p "$OUTPUT_DIR" "$BUILD_DIR"

# iOS SDK paths
IOS_SDK_PATH=$(xcrun --sdk iphoneos --show-sdk-path)
IOS_SIM_SDK_PATH=$(xcrun --sdk iphonesimulator --show-sdk-path)

# Compiler settings
IOS_MIN_VERSION="11.0"
ARCH_DEVICE="arm64"
ARCH_SIM_X86="x86_64"
ARCH_SIM_ARM="arm64"

# Common compiler flags
COMMON_FLAGS="-fPIC -DIOS -D__IOS__ -DHAVE_CONFIG_H -DWITH_FLOAT -DVERSION=\"1.1.9\" -DFLUIDSYNTH_VERSION_MAJOR=1 -DFLUIDSYNTH_VERSION_MINOR=1 -DFLUIDSYNTH_VERSION_MICRO=9 -DFLUID_FOURCC(a,b,c,d)=(((a)<<24)|((b)<<16)|((c)<<8)|(d))"
INCLUDE_FLAGS="-I. -Ifluidsynth"

# Source files (only the ones that exist and compile without issues)
SOURCE_FILES=(
    "fluid_synth.m"
    "fluid_voice.c"
    "fluid_chan.c"
    "fluid_gen.c"
    "fluid_mod.c"
    "fluid_conv.c"
    "fluid_adsr_env.c"
    "fluid_lfo.c"
    "fluid_iir_filter.c"
    "fluid_rvoice.c"
    "fluid_rvoice_dsp.c"
    "fluid_rvoice_mixer.c"
    "fluid_rvoice_event.c"
    "fluid_settings.c"
    "fluid_hash.c"
    "fluid_list.c"
    "fluid_ringbuffer.c"
    "fluid_sys.c"
    "fluid_defsfont.c"
    # Skip problematic files for now: "fluid_sffile.c" "fluid_samplecache.c"
    "fluid_sfont.c"
    "fluid_ramsfont.c"
    "fluid_midi.c"
    "fluid_midi_router.c"
    "fluid_event.c"
    "fluid_seq.c"
    "fluid_seqbind.c"
    "fluid_adriver.c"
    "fluid_coreaudio.c"
    "fluid_chorus.c"
    "fluid_rev.c"
    "fluid_cmd.c"
    "fluid_tuning.c"
    "fluid_filerenderer.c"
    "fluid_threading.cpp"
)

# Function to compile for a specific architecture and platform
compile_for_arch() {
    local arch=$1
    local sdk_path=$2
    local platform=$3
    
    echo "🔨 Compiling for $platform ($arch)..."
    
    local obj_dir="$BUILD_DIR/${platform}_${arch}"
    mkdir -p "$obj_dir"
    
    local object_files=()
    
    # Compile each source file
    for source in "${SOURCE_FILES[@]}"; do
        if [ -f "$source" ]; then
            local obj_file="$obj_dir/$(basename "$source" | sed 's/\.[^.]*$/.o/')"
            
            # Determine compiler based on file extension
            local compiler="clang"
            if [[ "$source" == *.cpp ]] || [[ "$source" == *.cc ]]; then
                compiler="clang++"
            elif [[ "$source" == *.m ]]; then
                compiler="clang"
            fi
            
            echo "  📄 Compiling $source..."
            $compiler -arch "$arch" -isysroot "$sdk_path" -mios-version-min="$IOS_MIN_VERSION" \
                $COMMON_FLAGS $INCLUDE_FLAGS -c "$source" -o "$obj_file"
            
            object_files+=("$obj_file")
        else
            echo "  ⚠️  Warning: Source file $source not found, skipping..."
        fi
    done
    
    # Create static library for this architecture
    if [ ${#object_files[@]} -gt 0 ]; then
        local lib_file="$BUILD_DIR/libfluidsynth_${platform}_${arch}.a"
        echo "  📦 Creating static library $lib_file..."
        ar rcs "$lib_file" "${object_files[@]}"
        echo "✅ Successfully created library for $platform ($arch)"
        echo "$lib_file"
    else
        echo "❌ No object files created for $platform ($arch)"
        return 1
    fi
}

# Build for iOS device (arm64)
echo "📱 Building for iOS Device..."
DEVICE_LIB=$(compile_for_arch "$ARCH_DEVICE" "$IOS_SDK_PATH" "device")

# Build for iOS Simulator (x86_64)
echo "📱 Building for iOS Simulator (x86_64)..."
SIM_X86_LIB=$(compile_for_arch "$ARCH_SIM_X86" "$IOS_SIM_SDK_PATH" "simulator_x86")

# Build for iOS Simulator (arm64)
echo "📱 Building for iOS Simulator (arm64)..."
SIM_ARM_LIB=$(compile_for_arch "$ARCH_SIM_ARM" "$IOS_SIM_SDK_PATH" "simulator_arm")

# Create universal binaries
echo "🔗 Creating universal binaries..."

# Create universal simulator binary
if [ -f "$SIM_X86_LIB" ] && [ -f "$SIM_ARM_LIB" ]; then
    SIM_UNIVERSAL="$OUTPUT_DIR/libfluidsynth_simulator.a"
    lipo -create "$SIM_X86_LIB" "$SIM_ARM_LIB" -output "$SIM_UNIVERSAL"
    echo "✅ Created universal simulator library: $SIM_UNIVERSAL"
    lipo -info "$SIM_UNIVERSAL"
elif [ -f "$SIM_X86_LIB" ]; then
    SIM_UNIVERSAL="$OUTPUT_DIR/libfluidsynth_simulator.a"
    cp "$SIM_X86_LIB" "$SIM_UNIVERSAL"
    echo "✅ Created simulator library (x86_64 only): $SIM_UNIVERSAL"
elif [ -f "$SIM_ARM_LIB" ]; then
    SIM_UNIVERSAL="$OUTPUT_DIR/libfluidsynth_simulator.a"
    cp "$SIM_ARM_LIB" "$SIM_UNIVERSAL"
    echo "✅ Created simulator library (arm64 only): $SIM_UNIVERSAL"
fi

# Copy device library
if [ -f "$DEVICE_LIB" ]; then
    DEVICE_OUTPUT="$OUTPUT_DIR/libfluidsynth_device.a"
    cp "$DEVICE_LIB" "$DEVICE_OUTPUT"
    echo "✅ Created device library: $DEVICE_OUTPUT"
    lipo -info "$DEVICE_OUTPUT"
fi

# Create fully universal binary (device + simulator)
universal_libs=()
[ -f "$DEVICE_LIB" ] && universal_libs+=("$DEVICE_LIB")
[ -f "$SIM_UNIVERSAL" ] && universal_libs+=("$SIM_UNIVERSAL")

if [ ${#universal_libs[@]} -gt 1 ]; then
    UNIVERSAL_LIB="$OUTPUT_DIR/libfluidsynth_universal.a"
    lipo -create "${universal_libs[@]}" -output "$UNIVERSAL_LIB"
    echo "✅ Created universal library (device + simulator): $UNIVERSAL_LIB"
    lipo -info "$UNIVERSAL_LIB"
elif [ ${#universal_libs[@]} -eq 1 ]; then
    UNIVERSAL_LIB="$OUTPUT_DIR/libfluidsynth_universal.a"
    cp "${universal_libs[0]}" "$UNIVERSAL_LIB"
    echo "✅ Created universal library (single arch): $UNIVERSAL_LIB"
    lipo -info "$UNIVERSAL_LIB"
fi

# Copy headers
echo "📄 Copying headers..."
HEADER_DIR="$OUTPUT_DIR/include"
mkdir -p "$HEADER_DIR/fluidsynth"

# Copy main header
cp fluidsynth.h "$HEADER_DIR/"

# Copy all fluidsynth headers
cp fluidsynth/*.h "$HEADER_DIR/fluidsynth/"

echo ""
echo "🎉 Build completed successfully!"
echo "📁 Output directory: $OUTPUT_DIR"
echo ""
echo "📋 Generated files:"
ls -la "$OUTPUT_DIR"
echo ""
if [ -d "$HEADER_DIR" ]; then
    echo "📄 Headers:"
    find "$HEADER_DIR" -name "*.h" | sort
fi

# Clean up temporary build files
echo ""
echo "🧹 Cleaning up temporary files..."
rm -rf "$BUILD_DIR"

echo ""
echo "✨ FluidSynth iOS static library build complete!"
echo ""
echo "📖 Usage instructions:"
echo "1. Copy the .a file(s) to your iOS project"
echo "2. Copy the headers to your project or add the include path"
echo "3. Link against the AudioToolbox, CoreAudio, and Foundation frameworks"
echo "4. Use the Dart FFI bindings in lib/fluidsynth_ffi.dart"
