# Setup Instructions

## ⚠️ IMPORTANT: Open the Correct File

**✅ OPEN THIS:** `NewApp.xcodeproj`  
**❌ DO NOT OPEN:** `NewApp.xcworkspace` (deleted - was for CocoaPods)

## 🚀 Quick Setup

1. **Clone the repository:**
   ```bash
   git clone <your-repo-url>
   cd NewApp
   ```

2. **Clean build environment (recommended):**
   ```bash
   rm -rf ~/Library/Developer/Xcode/DerivedData/*
   ```

3. **Open the project:**
   ```bash
   open NewApp.xcodeproj
   ```

4. **Clean build folder in Xcode:**
   - Product → Clean Build Folder (⇧⌘K)

5. **Configure CometChat Credentials:**
   - Open `NewApp/Configuration/Constants.swift`
   - Update:
     ```swift
     static let appID = "YOUR_APP_ID"
     static let region = "YOUR_REGION"  // us, eu, or in
     static let authKey = "YOUR_AUTH_KEY"
     ```

6. **Build and Run:**
   - Select a simulator or device
   - Press `Cmd + R`
   - Xcode will automatically download Swift packages on first build

## 📦 Swift Packages (Already Configured)

The project already includes these packages via SPM:
- ✅ **CometChatSDK** v4.x (git@github.com:cometchat/chat-sdk-ios.git)
- ✅ **CometChatCallsSDK** v4.x (git@github.com:cometchat/calls-sdk-ios.git)

No manual installation needed - Xcode downloads them automatically!

## 🔧 Troubleshooting

### Error: "Unable to load contents of file list: Pods-NewApp..."
**Solution:** 
1. Close Xcode completely
2. Clean derived data: `rm -rf ~/Library/Developer/Xcode/DerivedData/*`
3. Open `NewApp.xcodeproj` (NOT .xcworkspace)
4. Product → Clean Build Folder (⇧⌘K)
5. Build again

### Error: "NewApp.entitlements could not be opened"
**Solution:** The entitlements file is at `NewApp/Configuration/NewApp.entitlements` - this should already be configured correctly.

### Error: "Module 'CometChatSDK' not found"
**Solution:** 
1. Check File → Packages → Resolve Package Versions
2. Wait for packages to download
3. Build again

### Packages downloading v5.0.0 instead of v4.x
**Solution:** The project is configured for v4.x. If you see v5, check Package.resolved file or re-add packages with "Up to Next Major Version" from 4.0.0

### Build fails with "Command PhaseScriptExecution failed"
**Solution:** This is usually a Pods-related error. Make sure you're opening `.xcodeproj` not `.xcworkspace`

## ✅ Verification

After setup, you should see:
- ✅ No build errors
- ✅ CometChatSDK and CometChatCallsSDK in Package Dependencies
- ✅ App builds successfully
- ✅ Login screen appears when you run

## 📝 Notes

- This project uses **Swift Package Manager** (SPM), not CocoaPods
- No `pod install` needed
- Packages are automatically downloaded by Xcode
- Make sure you're using Xcode 13.0+
