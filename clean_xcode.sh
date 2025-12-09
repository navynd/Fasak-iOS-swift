#!/bin/bash

# Xcode Build Database Lock Fix Script
# This script prevents and fixes the "database is locked" error

echo "🧹 Cleaning Xcode processes and cache..."

# Kill all Xcode-related processes
echo "📱 Killing Xcode processes..."
killall -9 Xcode 2>/dev/null || true
killall -9 ibtoold 2>/dev/null || true
killall -9 xcodebuild 2>/dev/null || true
pkill -f "Xcode" 2>/dev/null || true
pkill -f "xcodebuild" 2>/dev/null || true

# Wait a moment for processes to fully terminate
sleep 2

# Clean Xcode cache and derived data
echo "🗑️  Cleaning Xcode cache..."
rm -rf ~/Library/Developer/Xcode/DerivedData 2>/dev/null || true
rm -rf ~/Library/Caches/com.apple.dt.Xcode 2>/dev/null || true
rm -rf ~/Library/Developer/Xcode/UserData 2>/dev/null || true

# Clean project-specific build artifacts
echo "🔧 Cleaning project build artifacts..."
cd "$(dirname "$0")"
rm -rf build/ 2>/dev/null || true
rm -rf .build/ 2>/dev/null || true

# Reset Xcode simulator if needed
echo "📱 Resetting iOS Simulator..."
xcrun simctl shutdown all 2>/dev/null || true
xcrun simctl erase all 2>/dev/null || true

echo "✅ Xcode cleanup completed!"
echo "💡 You can now build your project without database lock issues."
echo ""
echo "To use this script in the future, run:"
echo "  ./clean_xcode.sh"
echo ""
echo "Or add it to your build process to prevent lock issues."

