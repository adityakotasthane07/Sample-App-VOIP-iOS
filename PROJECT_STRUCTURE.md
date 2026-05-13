# Project Structure

This document explains the organization of the CometChat iOS Demo App.

## 📁 Folder Structure

```
NewApp/
│
├── 📄 README.md                      # Project overview and setup guide
├── 📄 CONTRIBUTING.md                # Contribution guidelines
├── 📄 LICENSE                        # MIT License
├── 📄 CHANGELOG.md                   # Version history
├── 📄 PROJECT_STRUCTURE.md           # This file
├── 📄 .gitignore                     # Git ignore rules
│
├── 📦 NewApp.xcodeproj/              # Xcode project file
│
├── 🎯 NewApp/                        # Main app target
│   │
│   ├── 🔧 Core/                      # App lifecycle & core functionality
│   │   ├── AppDelegate.swift        # Main app delegate
│   │   │   • CometChat SDK initialization
│   │   │   • Push notifications setup
│   │   │   • CallKit integration
│   │   │   • All delegate implementations
│   │   │
│   │   └── SceneDelegate.swift      # Scene management
│   │       • Window setup
│   │       • Navigation flow
│   │
│   ├── 📱 ViewControllers/           # Screen controllers
│   │   ├── LoginViewController.swift
│   │   │   • Sample user grid (3 columns)
│   │   │   • Manual UID entry
│   │   │   • Single-touch selection
│   │   │   • Dark theme styling
│   │   │
│   │   ├── ContactsViewController.swift
│   │   │   • Users & groups list
│   │   │   • Search functionality
│   │   │   • Audio/video call buttons
│   │   │   • Segmented control (Users/Groups)
│   │   │
│   │   ├── CallHistoryViewController.swift
│   │   │   • Call logs display
│   │   │   • Filter options
│   │   │   • Call status indicators
│   │   │
│   │   ├── OutgoingCallViewController.swift
│   │   │   • Outgoing call UI
│   │   │   • Cancel call option
│   │   │
│   │   └── CredentialsViewController.swift
│   │       • App ID configuration
│   │       • Auth key input
│   │       • Region selection (US/EU/IN)
│   │
│   ├── 🎨 Views/                     # Custom UI components
│   │   └── (Custom views go here)
│   │       • Reusable UI components
│   │       • Custom cells
│   │       • Custom controls
│   │
│   ├── 📊 Models/                    # Data models
│   │   └── (Model classes go here)
│   │       • User models
│   │       • Message models
│   │       • Call models
│   │
│   ├── 🔨 Managers/                  # Business logic
│   │   └── (Manager classes go here)
│   │       • Network managers
│   │       • Cache managers
│   │       • State managers
│   │
│   ├── 🛠️ Utilities/                 # Helper classes
│   │   └── DesignSystem.swift       # Design tokens & styling
│   │       • Colors (dark theme)
│   │       • Typography
│   │       • Spacing
│   │       • Corner radius
│   │       • Shadows
│   │       • UIColor hex extension
│   │       • UIButton extensions
│   │       • UITextField extensions
│   │
│   ├── ⚙️ Configuration/             # App configuration
│   │   ├── Constants.swift          # CometChat credentials
│   │   │   • App ID
│   │   │   • Region
│   │   │   • Auth Key
│   │   │
│   │   ├── Info.plist              # App permissions & settings
│   │   │   • Microphone permission
│   │   │   • Camera permission
│   │   │   • Background modes
│   │   │
│   │   └── NewApp.entitlements     # App capabilities
│   │       • Push notifications
│   │       • Background modes
│   │
│   └── 📦 Resources/                 # Assets & resources
│       ├── Assets/                  # Images, colors, icons
│       │   └── Assets.xcassets/
│       │       ├── AppIcon.appiconset/
│       │       └── AccentColor.colorset/
│       │
│       └── Storyboards/            # Launch screen
│           └── Base.lproj/
│               └── LaunchScreen.storyboard
│
└── 🔌 Frameworks/                    # External frameworks
    └── CometChatPNkit.xcframework   # Push notifications framework
```

## 🎯 File Responsibilities

### Core Files

| File | Purpose | Key Features |
|------|---------|--------------|
| `AppDelegate.swift` | App lifecycle & CometChat setup | SDK initialization, push notifications, CallKit, delegates |
| `SceneDelegate.swift` | Scene management | Window setup, navigation flow |

### View Controllers

| File | Purpose | Key Features |
|------|---------|--------------|
| `LoginViewController.swift` | User authentication | Sample user grid, manual UID, dark theme |
| `ContactsViewController.swift` | Contacts list | Users/groups, search, call buttons |
| `CallHistoryViewController.swift` | Call logs | History display, filters, status |
| `OutgoingCallViewController.swift` | Outgoing calls | Call UI, cancel option |
| `CredentialsViewController.swift` | App configuration | Credentials input, region selection |

### Utilities

| File | Purpose | Key Features |
|------|---------|--------------|
| `DesignSystem.swift` | Design tokens | Colors, typography, spacing, extensions |

### Configuration

| File | Purpose | Key Features |
|------|---------|--------------|
| `Constants.swift` | CometChat credentials | App ID, region, auth key |
| `Info.plist` | App permissions | Microphone, camera, background modes |
| `NewApp.entitlements` | App capabilities | Push notifications, background modes |

## 🔄 Data Flow

```
┌─────────────────────────────────────────────────────────────┐
│                        User Action                          │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                     ViewController                          │
│  • Handle user input                                        │
│  • Update UI                                                │
│  • Call CometChat SDK                                       │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    CometChat SDK                            │
│  • Process request                                          │
│  • Network communication                                    │
│  • Return result                                            │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    AppDelegate Delegates                    │
│  • UNUserNotificationCenterDelegate                         │
│  • CallsEventsDelegate                                      │
│  • CometChatCallDelegate                                    │
│  • CometChatPushNotificationsDelegate                       │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    Update UI / Navigate                     │
└─────────────────────────────────────────────────────────────┘
```

## 📝 Naming Conventions

### Files
- ViewControllers: `[Feature]ViewController.swift` (e.g., `LoginViewController.swift`)
- Views: `[Component]View.swift` (e.g., `CustomButtonView.swift`)
- Models: `[Entity]Model.swift` (e.g., `UserModel.swift`)
- Managers: `[Feature]Manager.swift` (e.g., `NetworkManager.swift`)
- Utilities: `[Purpose].swift` (e.g., `DesignSystem.swift`)

### Classes
- ViewControllers: `[Feature]ViewController` (e.g., `LoginViewController`)
- Views: `[Component]View` (e.g., `CustomButtonView`)
- Models: `[Entity]` (e.g., `User`, `Message`)
- Managers: `[Feature]Manager` (e.g., `NetworkManager`)

### Variables & Functions
- Variables: `camelCase` (e.g., `userName`, `isLoggedIn`)
- Functions: `camelCase` (e.g., `loginUser()`, `fetchContacts()`)
- Constants: `camelCase` (e.g., `maxRetryCount`, `defaultTimeout`)

## 🎨 Design System

All UI styling is centralized in `Utilities/DesignSystem.swift`:

```swift
// Colors
DesignSystem.Colors.primary          // #8C78F0 (Purple)
DesignSystem.Colors.background       // #141414 (Dark)
DesignSystem.Colors.label            // White

// Typography
DesignSystem.Typography.largeTitle   // 34pt, bold
DesignSystem.Typography.body         // 17pt, regular

// Spacing
DesignSystem.Spacing.sm              // 8pt
DesignSystem.Spacing.md              // 16pt
DesignSystem.Spacing.lg              // 24pt

// Corner Radius
DesignSystem.CornerRadius.medium     // 12pt
```

## 🔧 Adding New Features

### 1. Create New ViewController

```swift
// ViewControllers/MyNewViewController.swift

import UIKit
import CometChatSDK

class MyNewViewController: UIViewController {
    
    // MARK: - Properties
    
    private var data: [String] = []
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = DesignSystem.Colors.background
        // Setup code
    }
    
    // MARK: - Actions
    
    @objc private func buttonTapped() {
        // Action code
    }
}
```

### 2. Create New Model

```swift
// Models/MyModel.swift

import Foundation

struct MyModel {
    let id: String
    let name: String
    let createdAt: Date
}
```

### 3. Create New Manager

```swift
// Managers/MyManager.swift

import Foundation

class MyManager {
    
    static let shared = MyManager()
    
    private init() {}
    
    func performAction() {
        // Business logic
    }
}
```

## 📚 Dependencies

### Swift Package Manager

Dependencies are managed via SPM in Xcode:

1. **CometChatSDK** (v4.x)
   - URL: `https://github.com/cometchat/cometchat-chat-sdk-ios.git`
   - Messaging and user management

2. **CometChatCallsSDK** (v4.x)
   - URL: `https://github.com/cometchat/cometchat-calls-sdk-ios.git`
   - Audio and video calling

### Manual Frameworks

1. **CometChatPNkit.xcframework**
   - Push notifications and CallKit integration
   - Must be added manually (not available via SPM)

## 🔍 Finding Files

### By Feature

| Feature | Files |
|---------|-------|
| Login | `LoginViewController.swift`, `CredentialsViewController.swift` |
| Contacts | `ContactsViewController.swift` |
| Calls | `OutgoingCallViewController.swift`, `CallHistoryViewController.swift` |
| Push Notifications | `AppDelegate.swift` (delegates) |
| Styling | `DesignSystem.swift` |
| Configuration | `Constants.swift`, `Info.plist` |

### By Type

| Type | Location |
|------|----------|
| View Controllers | `ViewControllers/` |
| UI Components | `Views/` |
| Data Models | `Models/` |
| Business Logic | `Managers/` |
| Utilities | `Utilities/` |
| Configuration | `Configuration/` |
| Resources | `Resources/` |

---

**Last Updated:** 2026-05-11  
**Version:** 1.0.0
