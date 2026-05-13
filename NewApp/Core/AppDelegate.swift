//
//  AppDelegate.swift
//  NewApp
//
//  Created by Aditya on 29/04/26.
//

import UIKit
import CometChatSDK
import CometChatCallsSDK
import UserNotifications
import CometChatPNkit
import PushKit
import AVFoundation

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?
    
    // MARK: - Call State
    
    private var activeCallSessionId: String?
    private var activeCallView: UIView?
    private var isCallsSDKInitialized = false
    private var isCleaningUp = false
    private var pendingCallAction: (() -> Void)?
    private var pendingCallToken: String?
    private var pendingCallForSession: Call?

    // MARK: - App Lifecycle
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        configureNavigationBarAppearance()
        configureAudioSession()
        initializePushNotifications()
        requestNotificationPermissions()
        
        UNUserNotificationCenter.current().delegate = self
        CometChatPushNotifications.shared.registerForVoIPPushes()
        CometChat.calldelegate = self
        
        return true
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        checkAndStartPendingCall()
    }

    // MARK: - UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {}
    
    // MARK: - APNs
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        CometChatPushNotifications.shared.registerDeviceToken(deviceToken)
    }
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {}
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        CometChatPushNotifications.shared.handleBackgroundNotification(userInfo: userInfo)
        completionHandler(.newData)
    }
    
    // MARK: - Public Interface
    
    /// Called by SceneDelegate after CometChatCalls SDK is initialized
    func callsSDKDidInitialize() {
        isCallsSDKInitialized = true
        if let action = pendingCallAction {
            pendingCallAction = nil
            action()
        }
    }
    
    /// Checks for pending calls that need to be started
    func checkAndStartPendingCall() {
        if let action = pendingCallAction {
            pendingCallAction = nil
            action()
            return
        }
        
        if let callToken = pendingCallToken, let call = pendingCallForSession {
            pendingCallToken = nil
            pendingCallForSession = nil
            startCallSession(callToken: callToken, call: call)
            return
        }
        
        if let callView = activeCallView, callView.superview == nil, activeCallSessionId != nil {
            attachCallViewToWindow(callView)
        }
    }
    
    /// Starts an outgoing call session after the remote party accepts
    func startOutgoingCallSession(for call: Call) {
        guard let sessionId = call.sessionID else { return }
        activeCallSessionId = sessionId
        isCleaningUp = false
        
        executeWhenSDKReady { [weak self] in
            guard let self = self else { return }
            self.configureAudioSession()
            self.generateTokenAndStartCall(for: call, sessionId: sessionId)
        }
    }
}

// MARK: - Call Session Management

private extension AppDelegate {
    
    func generateTokenAndStartCall(for call: Call, sessionId: String) {
        guard let authToken = CometChat.getUserAuthToken() else {
            performUICleanup()
            return
        }
        
        CometChatCalls.generateToken(
            authToken: authToken as NSString,
            sessionID: sessionId as NSString,
            onSuccess: { [weak self] token in
                guard let self = self, let callToken = token else { return }
                DispatchQueue.main.async {
                    self.startCallSession(callToken: callToken, call: call)
                }
            },
            onError: { [weak self] _ in
                self?.performUICleanup()
            }
        )
    }
    
    func startCallSession(callToken: String, call: Call) {
        guard let window = getKeyWindow() else {
            pendingCallToken = callToken
            pendingCallForSession = call
            return
        }
        
        activeCallSessionId = call.sessionID
        configureAudioSession()
        
        let callView = UIView(frame: window.bounds)
        callView.backgroundColor = .black
        callView.tag = 9999
        callView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        activeCallView = callView
        
        let callSettings = CometChatCalls.callSettingsBuilder
            .setDefaultLayout(true)
            .setIsAudioOnly(call.callType == .audio)
            .setDefaultAudioMode("AUDIO_CALL" as NSString)
            .setEndCallButtonDisable(false)
            .setSwitchCameraButtonDisable(false)
            .setMuteAudioButtonDisable(false)
            .setPauseVideoButtonDisable(false)
            .build()
        
        CometChatCalls.startSession(
            callToken: callToken,
            callSetting: callSettings,
            view: callView,
            onSuccess: { [weak self] _ in
                DispatchQueue.main.async {
                    self?.attachCallViewToWindow(callView)
                }
            },
            onError: { [weak self] _ in
                self?.performUICleanup()
            }
        )
    }
}

// MARK: - Call Cleanup

private extension AppDelegate {
    
    /// Use when the call was rejected before WebRTC connected
    func performCallCleanup() {
        guard !isCleaningUp else { return }
        isCleaningUp = true
        CometChatPushNotifications.shared.endActiveCall()
        resetCallState()
    }
    
    /// Use when WebRTC already ended itself
    func performUICleanup() {
        guard !isCleaningUp else { return }
        isCleaningUp = true
        CometChatPushNotifications.shared.endCallKitSession()
        resetCallState()
    }
    
    func resetCallState() {
        activeCallSessionId = nil
        pendingCallAction = nil
        pendingCallToken = nil
        pendingCallForSession = nil
        activeCallView = nil
        
        deactivateAudioSession()
        
        DispatchQueue.main.async { [weak self] in
            self?.removeCallView()
            self?.isCleaningUp = false
            self?.reinitializeCallsSDK()
        }
    }
    
    func reinitializeCallsSDK() {
        isCallsSDKInitialized = false
        
        let settings = CallAppSettingsBuilder()
            .setAppId(CometChatConstants.appID)
            .setRegion(CometChatConstants.region)
            .build()
        
        CometChatCalls.init(callsAppSettings: settings, onSuccess: { [weak self] _ in
            self?.isCallsSDKInitialized = true
            
            if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
                CometChatCalls.addCallEventListener(observerId: "AppDelegateCallListener", delegate: appDelegate)
            }
            
            if let action = self?.pendingCallAction {
                self?.pendingCallAction = nil
                action()
            }
        }, onError: { _ in })
    }
}

// MARK: - SDK Readiness

private extension AppDelegate {
    
    func executeWhenSDKReady(_ action: @escaping () -> Void) {
        if isCallsSDKInitialized && CometChat.getLoggedInUser() != nil {
            action()
        } else {
            pendingCallAction = action
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                if let pending = self?.pendingCallAction {
                    self?.pendingCallAction = nil
                    pending()
                }
            }
        }
    }
}

// MARK: - Audio Session

private extension AppDelegate {
    
    func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.allowBluetooth, .defaultToSpeaker])
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {}
    }
    
    func deactivateAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        } catch {}
    }
}

// MARK: - Window Helpers

private extension AppDelegate {
    
    func getKeyWindow() -> UIWindow? {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            return windowScene.windows.first(where: { $0.isKeyWindow }) ?? windowScene.windows.first
        }
        return window
    }
    
    func attachCallViewToWindow(_ callView: UIView) {
        guard let window = getKeyWindow() else { return }
        
        if let existing = window.viewWithTag(9999), existing !== callView {
            existing.removeFromSuperview()
        }
        
        callView.frame = window.bounds
        if callView.superview !== window {
            window.addSubview(callView)
        }
        window.bringSubviewToFront(callView)
    }
    
    func removeCallView() {
        if let callView = getKeyWindow()?.viewWithTag(9999) {
            callView.removeFromSuperview()
        }
    }
}

// MARK: - Push Notifications Setup

private extension AppDelegate {
    
    func initializePushNotifications() {
        var style = CometChatIncomingCallStyle()
        style.backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1.0)
        style.callerNameFont = .systemFont(ofSize: 32, weight: .semibold)
        style.callerNameColor = .white
        style.callTypeFont = .systemFont(ofSize: 16, weight: .medium)
        style.callTypeColor = .white.withAlphaComponent(0.7)
        style.statusFont = .systemFont(ofSize: 18, weight: .regular)
        style.statusColor = .white.withAlphaComponent(0.8)
        style.acceptButtonColor = .systemGreen
        style.acceptButtonIcon = UIImage(systemName: "phone.fill")
        style.rejectButtonColor = .systemRed
        style.rejectButtonIcon = UIImage(systemName: "phone.down.fill")
        style.avatarBorderWidth = 0
        style.avatarBorderColor = .clear
        
        let config = CometChatPushNotificationsConfig(
            providerId: CometChatConstants.pushNotificationProviderId,
            callkitIconName: "AppIcon",
            callkitRingtoneName: nil,
            enableBadgeCount: false,
            useForegroundCallUI: false,
            incomingCallStyle: style,
            notificationContentModifier: { content, info in
                let isCall = info.type == "call" || info.type == "audio" || info.type == "video"
                guard isCall else {
                    let empty = UNMutableNotificationContent()
                    empty.sound = nil
                    empty.badge = nil
                    return empty
                }
                content.title = "📞 \(info.senderName ?? "Incoming Call")"
                if let body = info.body { content.body = body }
                content.sound = .default
                return content
            }
        )
        
        CometChatPushNotifications.shared.initialize(config: config)
        CometChatPushNotifications.shared.delegate = self
    }
    
    func requestNotificationPermissions() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            if granted {
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        }
    }
}

// MARK: - Navigation Bar Appearance

private extension AppDelegate {
    
    func configureNavigationBarAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = DesignSystem.Colors.background
        appearance.titleTextAttributes = [
            .foregroundColor: DesignSystem.Colors.label,
            .font: DesignSystem.Typography.headline
        ]
        appearance.largeTitleTextAttributes = [
            .foregroundColor: DesignSystem.Colors.label
        ]
        appearance.shadowColor = .clear
        appearance.shadowImage = UIImage()
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        UINavigationBar.appearance().tintColor = DesignSystem.Colors.primary
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension AppDelegate: UNUserNotificationCenterDelegate {
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let userInfo = notification.request.content.userInfo
        let isCall = (userInfo["type"] as? String).map { $0 == "call" || $0 == "audio" || $0 == "video" } ?? false
        
        guard isCall else {
            completionHandler([])
            return
        }
        
        if #available(iOS 14.0, *) {
            completionHandler([.banner, .sound, .badge])
        } else {
            completionHandler([.alert, .sound, .badge])
        }
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        completionHandler()
    }
}

// MARK: - CallsEventsDelegate

extension AppDelegate: CallsEventsDelegate {
    
    func onCallEnded() {
        guard !isCleaningUp else { return }
        
        if let sessionId = activeCallSessionId {
            CometChat.endCall(sessionID: sessionId, onSuccess: { [weak self] _ in
                self?.performUICleanup()
            }, onError: { [weak self] _ in
                self?.performUICleanup()
            })
        } else {
            performUICleanup()
        }
    }
    
    func onCallEndButtonPressed() {
        if let sessionId = activeCallSessionId {
            CometChat.endCall(sessionID: sessionId, onSuccess: { [weak self] _ in
                self?.performUICleanup()
            }, onError: { [weak self] _ in
                self?.performUICleanup()
            })
        } else {
            performUICleanup()
        }
    }
    
    func onUserJoined(user: [String: Any]?) {}
    func onUserLeft(user: [String: Any]?) {}
    func onUserListChanged(users: [[String: Any]]?) {}
    func onAudioModeChanged(devices: [[String: Any]]?) {}
    func onCallSwitchedToVideo(info: [String: Any]?) {}
    func onRecordingToggled(info: [String: Any]?) {}
    
    func onError(error: CometChatCallException?) {
        performUICleanup()
    }
}

// MARK: - CometChatCallDelegate

extension AppDelegate: CometChatCallDelegate {
    
    func onIncomingCallReceived(incomingCall: Call?, error: CometChatException?) {}
    
    func onOutgoingCallAccepted(acceptedCall: Call?, error: CometChatException?) {
        guard let call = acceptedCall else { return }
        NotificationCenter.default.post(
            name: NSNotification.Name("OutgoingCallAccepted"),
            object: nil,
            userInfo: ["sessionId": call.sessionID ?? ""]
        )
    }
    
    func onOutgoingCallRejected(rejectedCall: Call?, error: CometChatException?) {
        guard let call = rejectedCall else { return }
        
        let isOurCall = (call.callInitiator as? User)?.uid == CometChat.getLoggedInUser()?.uid
        if isOurCall {
            performCallCleanup()
        }
        
        NotificationCenter.default.post(
            name: NSNotification.Name("OutgoingCallRejected"),
            object: nil,
            userInfo: ["sessionId": call.sessionID ?? ""]
        )
    }
    
    func onIncomingCallCanceled(canceledCall: Call?, error: CometChatException?) {
        guard let call = canceledCall else { return }
        
        pendingCallAction = nil
        CometChatPushNotifications.shared.endCallKitSession()
        
        let callerName = (call.callInitiator as? User)?.name ?? "Unknown"
        
        DispatchQueue.main.async {
            guard let window = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first?.windows.first(where: { $0.isKeyWindow }),
                  let rootVC = window.rootViewController else { return }
            
            
            var topVC = rootVC
            while let presented = topVC.presentedViewController { topVC = presented }
            
            let alert = UIAlertController(title: "Call Ended", message: "\(callerName) canceled the call", preferredStyle: .alert)
            topVC.present(alert, animated: true)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { alert.dismiss(animated: true) }
        }
    }
}

// MARK: - CometChatPushNotificationsDelegate

extension AppDelegate: CometChatPushNotificationsDelegate {
    
    func navigateToChat(for user: User) {}
    func navigateToChat(for group: Group) {}
    func navigateToDefaultScreen() {}
    
    /// Called when the user picks up a call. Call is already accepted — go straight to token generation.
    func presentCallScreen(for call: Call, sessionId: String) {
        activeCallSessionId = sessionId
        isCleaningUp = false
        
        executeWhenSDKReady { [weak self] in
            guard let self = self else { return }
            self.configureAudioSession()
            self.generateTokenAndStartCall(for: call, sessionId: sessionId)
        }
    }
}
