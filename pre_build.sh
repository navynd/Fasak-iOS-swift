#!/bin/bash

# Pre-build script to prevent Xcode database lock issues
# This script should be run before building the project

echo "🔧 Pre-build cleanup to prevent database lock..."

# Check if any Xcode processes are running
XCODE_PROCESSES=$(ps aux | grep -i xcode | grep -v grep | wc -l)

if [ "$XCODE_PROCESSES" -gt 0 ]; then
    echo "⚠️  Found $XCODE_PROCESSES Xcode processes running. Cleaning up..."
    
    # Kill Xcode processes
    killall -9 Xcode 2>/dev/null || true
    killall -9 ibtoold 2>/dev/null || true
    killall -9 xcodebuild 2>/dev/null || true
    pkill -f "Xcode" 2>/dev/null || true
    pkill -f "xcodebuild" 2>/dev/null || true
    
    # Wait for processes to terminate
    sleep 3
    
    # Clean cache
    rm -rf ~/Library/Developer/Xcode/DerivedData 2>/dev/null || true
    rm -rf ~/Library/Caches/com.apple.dt.Xcode 2>/dev/null || true
    
    echo "✅ Cleanup completed"
else
    echo "✅ No conflicting Xcode processes found"
fi

echo "🚀 Ready to build!"

