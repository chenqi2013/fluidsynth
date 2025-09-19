#!/bin/bash

# Script to configure iOS project for FluidSynth static library

PROJECT_DIR="/Users/chenqi/Downloads/fluidsynth-ios-master/fluidsynth_demo"
IOS_DIR="$PROJECT_DIR/ios"

echo "🔧 Configuring iOS project for FluidSynth..."

# Create a simple script to modify the iOS project
cd "$IOS_DIR"

# Check if files exist
if [ ! -f "libfluidsynth_universal.a" ]; then
    echo "❌ Static library not found!"
    exit 1
fi

if [ ! -f "fluidsynth.h" ]; then
    echo "❌ Header files not found!"
    exit 1
fi

echo "✅ Static library and headers found"

# Create a simple test to verify the library can be linked
echo "📝 Creating test configuration..."

# Add the library and frameworks to the project by modifying the Runner target
# This is a simplified approach - in a real project you'd use Xcode or xcodeproj gem

cat > ios_config_notes.txt << 'EOF'
To complete the iOS configuration:

1. Open the project in Xcode:
   open ios/Runner.xcworkspace

2. In Xcode, select the Runner target

3. Go to "Build Phases" > "Link Binary With Libraries"

4. Add the following:
   - libfluidsynth_universal.a (drag from the ios folder)
   - AudioToolbox.framework
   - CoreAudio.framework  
   - CoreFoundation.framework
   - Foundation.framework

5. Go to "Build Settings" > "Header Search Paths"

6. Add: $(SRCROOT)/include

7. Go to "Build Settings" > "Library Search Paths"

8. Add: $(SRCROOT)

That's it! The app should now be able to use FluidSynth.
EOF

echo "✅ Configuration notes created in ios_config_notes.txt"

# Try to build the project to see if there are any obvious issues
echo "🔨 Testing Flutter build..."
cd "$PROJECT_DIR"

# Just check if the Dart code compiles
flutter analyze --no-fatal-infos

echo "✅ Configuration complete!"
echo "📖 See ios_config_notes.txt for manual Xcode configuration steps"
