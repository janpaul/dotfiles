#!/usr/bin/env zsh

xcrun simctl delete all                            # alle simulator-devices
sudo rm -rf /Library/Developer/CoreSimulator/Caches  # dyld-caches per runtime, ook flink groot
rm -rf ~/Library/Developer/Xcode/DerivedData
rm -rf ~/Library/Developer/Xcode/iOS\ DeviceSupport