//
//  SceneDelegate.swift
//  NewApp
//
//  Created by Aditya on 29/04/26.
//

import UIKit
import CometChatSDK
import CometChatCallsSDK
import CometChatPNkit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        // Check if app credentials are present (either hardcoded or from UserDefaults)
        let appId = CometChatConstants.appID.isEmpty ? 
            (UserDefaults.standard.string(forKey: "CometChatAppID") ?? "") : 
            CometChatConstants.appID
        
        let authKey = CometChatConstants.authKey.isEmpty ? 
            (UserDefaults.standard.string(forKey: "CometChatAuthKey") ?? "") : 
            CometChatConstants.authKey
        
        if appId.isEmpty || authKey.isEmpty {
            // Show credentials entry screen
            print("⚠️ No credentials found - showing credentials entry screen")
            showCredentialsScreen(windowScene: windowScene)
            return
        }
        
        print("✅ Credentials found - initializing CometChat")
        // Initialize CometChat
        initializeCometChat(windowScene: windowScene)
    }
    
    // MARK: - Credentials Screen
    
    func showCredentialsScreen(windowScene: UIWindowScene) {
        let credentialsVC = CredentialsViewController()
        credentialsVC.onCredentialsSaved = { [weak self] in
            // Credentials saved, now initialize CometChat with new credentials
            print("✅ Credentials updated, reinitializing CometChat...")
            self?.initializeCometChat(windowScene: windowScene)
        }
        
        let navController = UINavigationController(rootViewController: credentialsVC)
        
        window = UIWindow(windowScene: windowScene)
        window?.rootViewController = navController
        window?.makeKeyAndVisible()
    }
    
    // MARK: - CometChat Initialization
    
    private func initializeCometChat(windowScene: UIWindowScene) {
        // Initialize CometChat SDK
        let appSettings = AppSettings.AppSettingsBuilder()
            .subscribePresenceForAllUsers()
            .setRegion(region: CometChatConstants.region)
            .autoEstablishSocketConnection(true)
            .build()
        
        print("🔄 Initializing CometChat SDK...")
        
        CometChat.init(appId: CometChatConstants.appID, appSettings: appSettings, onSuccess: { [weak self] result in
            print("✅ CometChat SDK initialized successfully")
            
            // Initialize CometChatCalls SDK (v4 API)
            print("🔄 Initializing CometChatCalls SDK...")
            let callAppSettings = CallAppSettingsBuilder()
                .setAppId(CometChatConstants.appID)
                .setRegion(CometChatConstants.region)
                .build()
            
            CometChatCalls.init(callsAppSettings: callAppSettings, onSuccess: { message in
                print("✅ CometChatCalls SDK initialized successfully: \(message ?? "")")
                
                // Set calls event delegate (AppDelegate conforms to CallsEventsDelegate)
                if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                    CometChatCalls.addCallEventListener(observerId: "AppDelegateCallListener", delegate: appDelegate)
                    print("✅ CallsEventsDelegate set")
                    
                    // Notify AppDelegate that Calls SDK is ready (critical for killed state)
                    appDelegate.callsSDKDidInitialize()
                }
                
            }, onError: { error in
                print("❌ CometChatCalls initialization failed: \(error?.errorDescription ?? "Unknown error")")
            })
            
            // Check if user is already logged in
            if let loggedInUser = CometChat.getLoggedInUser() {
                print("✅ User already logged in: \(loggedInUser.name ?? loggedInUser.uid ?? "Unknown")")
                print("➡️ Navigating to main screen (tabs)")
                DispatchQueue.main.async {
                    self?.showMainScreen(windowScene: windowScene)
                }
            } else {
                print("⚠️ No user logged in")
                print("➡️ Navigating to login screen")
                // Show login screen
                DispatchQueue.main.async {
                    self?.showLoginScreen(windowScene: windowScene)
                }
            }
            
        }, onError: { error in
            print("❌ CometChat initialization failed: \(error.errorDescription)")
            DispatchQueue.main.async { [weak self] in
                self?.showErrorScreen(windowScene: windowScene, error: error)
            }
        })
    }
    
    // MARK: - Login Screen
    
    func showLoginScreen(windowScene: UIWindowScene) {
        let loginVC = LoginViewController()
        loginVC.onLoginSuccess = { [weak self] in
            self?.showMainScreen(windowScene: windowScene)
        }
        
        let navController = UINavigationController(rootViewController: loginVC)
        navController.navigationBar.prefersLargeTitles = false
        
        window = UIWindow(windowScene: windowScene)
        window?.rootViewController = navController
        window?.makeKeyAndVisible()
    }
    
    // MARK: - Main Screen (Tabs)
    
    func showMainScreen(windowScene: UIWindowScene) {
        let tabBarController = UITabBarController()
        
        // Apply dark theme to tab bar
        tabBarController.tabBar.backgroundColor = DesignSystem.Colors.background
        tabBarController.tabBar.barTintColor = DesignSystem.Colors.background
        tabBarController.tabBar.tintColor = DesignSystem.Colors.primary
        tabBarController.tabBar.unselectedItemTintColor = DesignSystem.Colors.secondaryLabel
        tabBarController.tabBar.isTranslucent = false
        
        // Add subtle top border
        tabBarController.tabBar.layer.borderWidth = 0.5
        tabBarController.tabBar.layer.borderColor = DesignSystem.Colors.separator.cgColor
        
        // MARK: - Contacts Tab (Users & Groups with Call Options)
        let contactsVC = ContactsViewController()
        contactsVC.onProfileTapped = { [weak self] in
            self?.showProfileDropdown(from: contactsVC, windowScene: windowScene)
        }
        let contactsNav = UINavigationController(rootViewController: contactsVC)
        contactsNav.view.backgroundColor = DesignSystem.Colors.background
        contactsVC.tabBarItem = UITabBarItem(
            title: "Contacts",
            image: UIImage(systemName: "person.2"),
            selectedImage: UIImage(systemName: "person.2.fill")
        )
        
        // MARK: - Call History Tab
        let callHistoryVC = CallHistoryViewController()
        callHistoryVC.onProfileTapped = { [weak self] in
            self?.showProfileDropdown(from: callHistoryVC, windowScene: windowScene)
        }
        let callHistoryNav = UINavigationController(rootViewController: callHistoryVC)
        callHistoryNav.view.backgroundColor = DesignSystem.Colors.background
        callHistoryVC.tabBarItem = UITabBarItem(
            title: "Calls",
            image: UIImage(systemName: "phone"),
            selectedImage: UIImage(systemName: "phone.fill")
        )
        
        // Set view controllers
        tabBarController.viewControllers = [
            contactsNav,
            callHistoryNav
        ]
        
        window = UIWindow(windowScene: windowScene)
        window?.rootViewController = tabBarController
        window?.makeKeyAndVisible()
    }
    
    // MARK: - Profile Dropdown
    
    private func showProfileDropdown(from viewController: UIViewController, windowScene: UIWindowScene) {
        let profileVC = ProfileViewController()
        profileVC.modalPresentationStyle = .overFullScreen
        profileVC.modalTransitionStyle = .crossDissolve
        
        profileVC.onLogout = { [weak self] in
            self?.showLoginScreen(windowScene: windowScene)
        }
        
        viewController.present(profileVC, animated: true)
    }
    
    // MARK: - Error Screen
    
    private func showErrorScreen(windowScene: UIWindowScene, error: CometChatException) {
        let errorVC = UIViewController()
        errorVC.view.backgroundColor = .systemBackground
        
        let label = UILabel()
        label.text = "Failed to initialize CometChat\n\(error.errorDescription)"
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        
        errorVC.view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: errorVC.view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: errorVC.view.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: errorVC.view.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: errorVC.view.trailingAnchor, constant: -20)
        ])
        
        window = UIWindow(windowScene: windowScene)
        window?.rootViewController = errorVC
        window?.makeKeyAndVisible()
    }

    // MARK: - Scene Lifecycle

    func sceneDidDisconnect(_ scene: UIScene) {
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        print("📱 Scene became active")
        
        // Clear badge count when app becomes active
        CometChatPushNotifications.shared.clearBadgeCount()
        
        // Check if there's a pending call from lock screen
        if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
            appDelegate.checkAndStartPendingCall()
        }
    }

    func sceneWillResignActive(_ scene: UIScene) {
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        print("📱 Scene will enter foreground")
        
        // Ensure active call view is visible when user opens the app
        if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
            appDelegate.checkAndStartPendingCall()
        }
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
    }
}
