//
//  CallHistoryViewController.swift
//  NewApp
//
//  Shows call history
//

import UIKit
import CometChatSDK
import CometChatCallsSDK

class CallHistoryViewController: UIViewController {
    
    // MARK: - Properties
    
    var onProfileTapped: (() -> Void)?
    
    private var callLogs: [CometChatCallsSDK.CallLog] = []
    private var tableView: UITableView!
    private var callLogRequest: CometChatCallsSDK.CallLogsRequest?
    
    // Filter options
    private var currentFilter: CallFilter = .all
    
    enum CallFilter {
        case all
        case incoming
        case outgoing
        case missed
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "Call History"
        view.backgroundColor = DesignSystem.Colors.background
        
        // Add filter button
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "line.3.horizontal.decrease.circle"),
            style: .plain,
            target: self,
            action: #selector(filterTapped)
        )
        
        // Add profile button
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "person.circle"),
            style: .plain,
            target: self,
            action: #selector(profileTapped)
        )
        
        setupTableView()
        fetchCallHistory()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchCallHistory()
    }
    
    @objc private func filterTapped() {
        let alert = UIAlertController(title: "Filter Calls", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "All Calls", style: .default) { [weak self] _ in
            self?.currentFilter = .all
            self?.fetchCallHistory()
        })
        
        alert.addAction(UIAlertAction(title: "Incoming Only", style: .default) { [weak self] _ in
            self?.currentFilter = .incoming
            self?.fetchCallHistory()
        })
        
        alert.addAction(UIAlertAction(title: "Outgoing Only", style: .default) { [weak self] _ in
            self?.currentFilter = .outgoing
            self?.fetchCallHistory()
        })
        
        alert.addAction(UIAlertAction(title: "Missed Calls", style: .default) { [weak self] _ in
            self?.currentFilter = .missed
            self?.fetchCallHistory()
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        // For iPad support
        if let popoverController = alert.popoverPresentationController {
            popoverController.barButtonItem = navigationItem.leftBarButtonItem
        }
        
        present(alert, animated: true)
    }
    
    @objc private func profileTapped() {
        onProfileTapped?()
    }
    
    private func performLogout() {
        print("🔄 Logging out...")
        
        CometChat.logout(onSuccess: { [weak self] _ in
            print("✅ Logout successful")
            
            DispatchQueue.main.async {
                self?.navigateToLogin()
            }
        }, onError: { error in
            print("❌ Logout failed: \(error.errorDescription ?? "Unknown error")")
            
            // Even if logout fails, navigate to login
            DispatchQueue.main.async { [weak self] in
                self?.navigateToLogin()
            }
        })
    }
    
    private func navigateToLogin() {
        // Get the window scene
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let sceneDelegate = windowScene.delegate as? SceneDelegate else {
            print("❌ Cannot get SceneDelegate")
            return
        }
        
        // Navigate to login screen
        sceneDelegate.showLoginScreen(windowScene: windowScene)
    }
    
    // MARK: - Setup
    
    private func setupTableView() {
        tableView = UITableView(frame: view.bounds, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "CallLogCell")
        tableView.rowHeight = 70
        tableView.backgroundColor = DesignSystem.Colors.background
        tableView.separatorColor = DesignSystem.Colors.separator
        tableView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(tableView)
    }
    
    // MARK: - Data Fetching
    
    private func fetchCallHistory() {
        // Get auth token from logged in user
        guard let authToken = CometChat.getUserAuthToken() else {
            print("❌ No auth token available - user not logged in")
            return
        }
        
        print("🔄 Fetching call history with filter: \(currentFilter)")
        
        // Build call logs request according to documentation
        let callLogsBuilder = CometChatCallsSDK.CallLogsRequest.CallLogsBuilder()
            .set(authToken: authToken)
            .set(limit: 50)
            .set(callCategory: .call)  // Fetch only calls (not meetings)
        
        // Apply filters based on current selection
        switch currentFilter {
        case .all:
            // No additional filters
            break
        case .incoming:
            _ = callLogsBuilder.set(callDirection: .incoming)
        case .outgoing:
            _ = callLogsBuilder.set(callDirection: .outgoing)
        case .missed:
            _ = callLogsBuilder.set(callStatus: .unanswered)
        }
        
        callLogRequest = CometChatCallsSDK.CallLogsRequest(builder: callLogsBuilder)
        
        callLogRequest?.fetchNext(onSuccess: { [weak self] (fetchedLogs: [CometChatCallsSDK.CallLog]) in
            print("✅ Fetched \(fetchedLogs.count) call logs")
            
            DispatchQueue.main.async {
                self?.callLogs = fetchedLogs
                self?.tableView.reloadData()
                
                if fetchedLogs.isEmpty {
                    print("ℹ️ No call history found for current filter")
                }
            }
        }, onError: { error in
            print("❌ Failed to fetch call logs: \(error?.errorDescription ?? "Unknown error")")
            
            DispatchQueue.main.async { [weak self] in
                self?.showErrorAlert(message: "Failed to load call history: \(error?.errorDescription ?? "Unknown error")")
            }
        })
    }
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDelegate, UITableViewDataSource

extension CallHistoryViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return callLogs.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "CallLogCell")
        cell.backgroundColor = DesignSystem.Colors.background
        cell.contentView.backgroundColor = DesignSystem.Colors.background
        
        let callLog = callLogs[indexPath.row]
        
        // Get caller/receiver name and ID
        let initiatorName = callLog.initiator.name
        let receiverName = callLog.receiver.name
        
        var initiatorId = ""
        var receiverId = ""
        
        if let initiatorUser = callLog.initiator as? CometChatCallsSDK.CallUser {
            initiatorId = initiatorUser.uid
        } else if let initiatorGroup = callLog.initiator as? CometChatCallsSDK.CallGroup {
            initiatorId = initiatorGroup.guid
        }
        
        if let receiverUser = callLog.receiver as? CometChatCallsSDK.CallUser {
            receiverId = receiverUser.uid
        } else if let receiverGroup = callLog.receiver as? CometChatCallsSDK.CallGroup {
            receiverId = receiverGroup.guid
        }
        
        // Call type icon
        let callTypeIcon: UIImage?
        switch callLog.type {
        case .audio:
            callTypeIcon = UIImage(systemName: "phone.fill")
        case .video, .audioVideo:
            callTypeIcon = UIImage(systemName: "video.fill")
        @unknown default:
            callTypeIcon = UIImage(systemName: "phone.fill")
        }
        
        // Call status
        var statusText = ""
        var statusColor: UIColor = .gray
        
        switch callLog.status {
        case .initiated:
            statusText = "Initiated"
            statusColor = .systemBlue
        case .ongoing:
            statusText = "Ongoing"
            statusColor = .systemGreen
        case .ended:
            statusText = "Ended"
            statusColor = .gray
        case .rejected:
            statusText = "Rejected"
            statusColor = .systemRed
        case .cancelled:
            statusText = "Cancelled"
            statusColor = .systemOrange
        case .busy:
            statusText = "Busy"
            statusColor = .systemYellow
        case .unanswered:
            statusText = "Missed"
            statusColor = .systemRed
        @unknown default:
            statusText = "Unknown"
        }
        
        // Format date
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short
        dateFormatter.timeStyle = .short
        let dateString = dateFormatter.string(from: Date(timeIntervalSince1970: TimeInterval(callLog.initiatedAt)))
        
        // Determine if outgoing or incoming
        let currentUserId = CometChat.getLoggedInUser()?.uid ?? ""
        let isOutgoing = initiatorId == currentUserId
        let displayName = isOutgoing ? receiverName : initiatorName
        
        // Direction icon
        let directionIcon = isOutgoing ? UIImage(systemName: "arrow.up.right") : UIImage(systemName: "arrow.down.left")
        
        // Configure cell
        var config = cell.defaultContentConfiguration()
        config.text = displayName
        config.textProperties.color = DesignSystem.Colors.label
        config.secondaryText = "\(statusText) • \(dateString)"
        config.secondaryTextProperties.color = statusColor
        
        // Set call type icon
        config.image = callTypeIcon
        config.imageProperties.tintColor = callLog.type == .audio ? DesignSystem.Colors.success : DesignSystem.Colors.primary
        
        cell.contentConfiguration = config
        
        // Add direction indicator as accessory
        let directionImageView = UIImageView(image: directionIcon)
        directionImageView.tintColor = .secondaryLabel
        directionImageView.contentMode = .scaleAspectFit
        directionImageView.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
        cell.accessoryView = directionImageView
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let callLog = callLogs[indexPath.row]
        showCallDetails(for: callLog)
    }
    
    private func showCallDetails(for callLog: CometChatCallsSDK.CallLog) {
        // Get call details
        let initiatorName = callLog.initiator.name
        let receiverName = callLog.receiver.name
        
        // Format duration
        let duration = callLog.totalDurationInMinutes
        let durationText = duration > 0 ? "\(duration) min" : "Not connected"
        
        // Format date
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short
        let dateString = dateFormatter.string(from: Date(timeIntervalSince1970: TimeInterval(callLog.initiatedAt)))
        
        // Call type
        let callTypeText: String
        switch callLog.type {
        case .audio:
            callTypeText = "Audio Call"
        case .video, .audioVideo:
            callTypeText = "Video Call"
        @unknown default:
            callTypeText = "Call"
        }
        
        // Status
        let statusText: String
        switch callLog.status {
        case .initiated:
            statusText = "Initiated"
        case .ongoing:
            statusText = "Ongoing"
        case .ended:
            statusText = "Ended"
        case .rejected:
            statusText = "Rejected"
        case .cancelled:
            statusText = "Cancelled"
        case .busy:
            statusText = "Busy"
        case .unanswered:
            statusText = "Missed"
        @unknown default:
            statusText = "Unknown"
        }
        
        // Build message
        let message = """
        Type: \(callTypeText)
        Status: \(statusText)
        Duration: \(durationText)
        From: \(initiatorName)
        To: \(receiverName)
        Date: \(dateString)
        Session ID: \(callLog.sessionID)
        """
        
        let alert = UIAlertController(title: "Call Details", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
