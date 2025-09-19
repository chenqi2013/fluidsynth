#!/usr/bin/env ruby

# Ruby script to automatically configure iOS project for FluidSynth static library
require 'xcodeproj'

project_path = 'ios/Runner.xcodeproj'
project = Xcodeproj::Project.open(project_path)

# Find the Runner target
runner_target = project.targets.find { |target| target.name == 'Runner' }

if runner_target.nil?
  puts "❌ Could not find Runner target"
  exit 1
end

puts "🔧 Configuring iOS project for FluidSynth..."

# Add the static library
static_lib_path = '$(SRCROOT)/libfluidsynth_universal.a'
lib_ref = project.main_group.new_file(static_lib_path)
runner_target.frameworks_build_phase.add_file_reference(lib_ref)

# Add header search paths
runner_target.build_configurations.each do |config|
  config.build_settings['HEADER_SEARCH_PATHS'] ||= []
  config.build_settings['HEADER_SEARCH_PATHS'] << '$(SRCROOT)/include'
  
  # Add library search paths
  config.build_settings['LIBRARY_SEARCH_PATHS'] ||= []
  config.build_settings['LIBRARY_SEARCH_PATHS'] << '$(SRCROOT)'
  
  # Add required frameworks
  config.build_settings['OTHER_LDFLAGS'] ||= []
  config.build_settings['OTHER_LDFLAGS'] << '-framework AudioToolbox'
  config.build_settings['OTHER_LDFLAGS'] << '-framework CoreAudio'
  config.build_settings['OTHER_LDFLAGS'] << '-framework CoreFoundation'
end

# Save the project
project.save

puts "✅ iOS project configured successfully!"
puts "📝 Added FluidSynth static library and required frameworks"
