# CometChat iOS Demo App

> A production-ready iOS messaging and calling app built with CometChat SDK v4.x

[![iOS](https://img.shields.io/badge/iOS-13.0+-blue.svg)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.0+-orange.svg)](https://swift.org/)
[![CometChat](https://img.shields.io/badge/CometChat-v4.x-purple.svg)](https://www.cometchat.com/)

## 📱 Features

- ✅ **User Authentication** - Login with CometChat UID
- ✅ **Real-time Messaging** - One-on-one and group chats
- ✅ **Voice & Video Calls** - High-quality audio/video calls
- ✅ **Push Notifications** - APNs and VoIP push support
- ✅ **CallKit Integration** - Native iOS call experience
- ✅ **Call History** - Track all incoming/outgoing calls
- ✅ **Dark Theme** - Beautiful CometChat Connect dark theme
- ✅ **Custom UI** - No UIKit dependency, fully custom interface

## 🏗️ Architecture

```
NewApp/
├── Core/                          # App lifecycle
│   ├── AppDelegate.swift         # Main app delegate with CometChat setup
│   └── SceneDelegate.swift       # Scene management
│
├── ViewControllers/              # Screen controllers
│   ├── LoginViewController.swift           # Login with sample users
│   ├── ContactsViewController.swift        # Users & groups list
│   ├── CallHistoryViewController.swift     # Call logs
│   ├── OutgoingCallViewController.swift    # Outgoing call UI
│   └── CredentialsViewController.swift     # App credentials config
│
├── Views/                        # Custom UI components
│   └── (Custom views go here)
│
├── Models/                       # Data models
│   └── (Model classes go here)
│
├── Managers/                     # Business logic
│   └── (Manager classes go here)
│
├── Utilities/                    # Helper classes
│   └── DesignSystem.swift       # Design tokens & styling
│
├── Configuration/                # App configuration
│   ├── Constants.swift          # CometChat credentials
│   ├── Info.plist              # App permissions & settings
│   └── NewApp.entitlements     # App capabilities
│
└── Resources/                    # Assets & resources
    ├── Assets/                  # Images, colors, icons
    └── Storyboards/            # Launch screen
```

## 🚀 Getting Started

### Prerequisites

- Xcode 13.0+
- iOS 13.0+
- Swift 5.0+
- CometChat account ([Sign up here](https://app.cometchat.com/signup))

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/cometchat-ios-demo.git
   cd cometchat-ios-demo/NewApp
   ```

2. **Open in Xcode**
   ```bash
   open NewApp.xcodeproj
   ```

3. **Install Dependencies**
   - Dependencies are managed via Swift Package Manager (SPM)
   - Xcode will automatically resolve packages on first build
   - Required packages:
     - CometChatSDK v4.x
     - CometChatCallsSDK v4.x

4. **Configure CometChat Credentials**
   
   Open `Configuration/Constants.swift` and update:
   ```swift
   struct CometChatConstants {
       static let appID = "YOUR_APP_ID"
       static let region = "YOUR_REGION"  // us, eu, or in
       static let authKey = "YOUR_AUTH_KEY"
   }
   ```

5. **Add CometChatPNkit Framework**
   - Drag `CometChatPNkit.xcframework` into your project
   - Set to "Embed & Sign" in Target → General → Frameworks

6. **Build and Run**
   - Select a simulator or device
   - Press `Cmd + R` to build and run

## 📝 Configuration

### Info.plist Permissions

The app requires the following permissions (already configured):

```xml
<key>NSMicrophoneUsageDescription</key>
<string>We need access to your microphone for voice calls</string>

<key>NSCameraUsageDescription</key>
<string>We need access to your camera for video calls</string>

<key>UIBackgroundModes</key>
<array>
    <string>audio</string>
    <string>voip</string>
    <string>remote-notification</string>
</array>
```

### Push Notifications Setup

1. **Enable Push Notifications** in Xcode:
   - Target → Signing & Capabilities
   - Add "Push Notifications" capability

2. **Enable Background Modes**:
   - Add "Audio, AirPlay, and Picture in Picture"
   - Add "Voice over IP"
   - Add "Remote notifications"

3. **Configure in CometChat Dashboard**:
   - Upload APNs certificate
   - Upload VoIP certificate
   - Get Provider ID and update in Constants.swift

## 🎨 Design System

The app uses a custom design system with CometChat Connect dark theme:

- **Background**: `#141414`
- **Card Background**: `#1A1A1A`
- **Primary/Accent**: `#8C78F0` (Purple)
- **Borders**: `#383838`, `#272727`
- **Text**: White, `#989898`, `#858585`

All design tokens are centralized in `Utilities/DesignSystem.swift`.

## 🧪 Testing

### Manual Testing Checklist

- [ ] User can login with sample user
- [ ] User can login with custom UID
- [ ] User can view contacts list
- [ ] User can initiate audio call
- [ ] User can initiate video call
- [ ] User can receive incoming call (foreground)
- [ ] User can receive incoming call (background)
- [ ] User can accept/reject calls
- [ ] User can view call history
- [ ] User can logout
- [ ] Push notifications work
- [ ] Badge count updates

### Test Users

Sample users are loaded from CometChat's sample data API:
- `https://assets.cometchat.io/sampleapp/sampledata.json`

Or create your own users in the CometChat dashboard.

## 📚 Documentation

- [CometChat iOS SDK Docs](https://www.cometchat.com/docs/ios-chat-sdk/overview)
- [CometChat Calls SDK Docs](https://www.cometchat.com/docs/ios-calls-sdk/overview)
- [Integration Guide](.kiro/skills/cometchat-push-notifications-integration.md)

## 🐛 Troubleshooting

### Common Issues

**Issue: Build fails with "Module not found"**
- Solution: File → Packages → Reset Package Caches

**Issue: Push notifications not working**
- Solution: Check APNs certificate in CometChat dashboard
- Verify Info.plist permissions
- Check device token registration in console

**Issue: Calls not connecting**
- Solution: Verify CometChat credentials in Constants.swift
- Check internet connection
- Ensure microphone/camera permissions granted

**Issue: "Already on a call - busy" error**
- Solution: This is fixed in the current implementation
- Ensure `endCallKitSession()` is called when ending calls

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- [CometChat](https://www.cometchat.com/) - Real-time messaging and calling platform
- [Apple CallKit](https://developer.apple.com/documentation/callkit) - Native call integration

## 📞 Support

For issues or questions:
- 📧 Email: support@example.com
- 💬 CometChat Support: https://www.cometchat.com/support
- 📖 Documentation: https://www.cometchat.com/docs

## 🔗 Links

- [CometChat Website](https://www.cometchat.com/)
- [CometChat Dashboard](https://app.cometchat.com/)
- [iOS SDK GitHub](https://github.com/cometchat/cometchat-chat-sdk-ios)
- [Calls SDK GitHub](https://github.com/cometchat/cometchat-calls-sdk-ios)

---

**Built with ❤️ using CometChat**
