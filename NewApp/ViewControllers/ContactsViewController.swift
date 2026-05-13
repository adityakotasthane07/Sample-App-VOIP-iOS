//
//  ContactsViewController.swift
//  NewApp
//
//  Shows users and groups with audio/video call options
//

import UIKit
import CometChatSDK
import CometChatCallsSDK

class ContactsViewController: UIViewController {
    
    // MARK: - Properties
    
    var onProfileTapped: (() -> Void)?
    
    private var users: [User] = []
    private var groups: [Group] = []
    
    private var tableView: UITableView!
    private var segmentedControl: UISegmentedControl!
    private var searchBar: UISearchBar!
    private var emptyStateLabel: UILabel!
    
    // Store the request objects to prevent them from being deallocated
    private var usersRequest: UsersRequest?
    private var groupsRequest: GroupsRequest?
    
    enum ContactType: Int {
        case users = 0
        case groups = 1
    }
    
    private var selectedType: ContactType = .users
    private var searchText: String = ""
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "Contacts"
        view.backgroundColor = DesignSystem.Colors.background
        
        // Add profile button
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "person.circle"),
            style: .plain,
            target: self,
            action: #selector(profileTapped)
        )
        
        setupSearchBar()
        setupSegmentedControl()
        setupTableView()
        setupEmptyStateLabel()
        
        // Fetch users on load
        fetchUsers()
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
    
    @objc private func refreshTapped() {
        if selectedType == .users {
            fetchUsers()
        } else {
            fetchGroups()
        }
    }
    
    // MARK: - Setup
    
    private func setupSearchBar() {
        searchBar = UISearchBar()
        searchBar.placeholder = "Search"
        searchBar.delegate = self
        searchBar.searchBarStyle = .minimal
        searchBar.barTintColor = DesignSystem.Colors.background
        searchBar.backgroundColor = DesignSystem.Colors.background
        if let textField = searchBar.value(forKey: "searchField") as? UITextField {
            textField.backgroundColor = DesignSystem.Colors.secondaryBackground
            textField.textColor = DesignSystem.Colors.label
            textField.attributedPlaceholder = NSAttributedString(
                string: "Search",
                attributes: [.foregroundColor: DesignSystem.Colors.tertiaryLabel]
            )
        }
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(searchBar)
        
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }
    
    private func setupSegmentedControl() {
        segmentedControl = UISegmentedControl(items: ["Users", "Groups"])
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.selectedSegmentTintColor = DesignSystem.Colors.primary
        segmentedControl.backgroundColor = DesignSystem.Colors.secondaryBackground
        segmentedControl.setTitleTextAttributes([.foregroundColor: DesignSystem.Colors.label], for: .normal)
        segmentedControl.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        segmentedControl.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(segmentedControl)
        
        NSLayoutConstraint.activate([
            segmentedControl.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 8),
            segmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            segmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            segmentedControl.heightAnchor.constraint(equalToConstant: 32)
        ])
    }
    
    private func setupTableView() {
        tableView = UITableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ContactCell.self, forCellReuseIdentifier: "ContactCell")
        tableView.rowHeight = 70
        tableView.backgroundColor = DesignSystem.Colors.background
        tableView.separatorColor = DesignSystem.Colors.separator
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupEmptyStateLabel() {
        emptyStateLabel = UILabel()
        emptyStateLabel.text = "No users found"
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.textColor = DesignSystem.Colors.secondaryLabel
        emptyStateLabel.font = .systemFont(ofSize: 16, weight: .medium)
        emptyStateLabel.numberOfLines = 0
        emptyStateLabel.isHidden = true
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyStateLabel)
        
        NSLayoutConstraint.activate([
            emptyStateLabel.centerXAnchor.constraint(equalTo: tableView.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: tableView.centerYAnchor, constant: -40),
            emptyStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            emptyStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
    }
    
    private func updateEmptyState() {
        let isEmpty = selectedType == .users ? users.isEmpty : groups.isEmpty
        
        if isEmpty {
            let typeName = selectedType == .users ? "users" : "groups"
            if searchText.isEmpty {
                emptyStateLabel.text = "No \(typeName) found"
            } else {
                emptyStateLabel.text = "No \(typeName) found matching \"\(searchText)\""
            }
            emptyStateLabel.isHidden = false
            tableView.isHidden = true
        } else {
            emptyStateLabel.isHidden = true
            tableView.isHidden = false
        }
    }
    
    // MARK: - Data Fetching
    
    private func fetchUsers() {
        let limit = 30
        let builder = UsersRequest.UsersRequestBuilder(limit: limit)
        
        if !searchText.isEmpty {
            _ = builder.set(searchKeyword: searchText)
        }
        
        usersRequest = builder.build()
        
        usersRequest?.fetchNext(onSuccess: { [weak self] users in
            let loggedInUID = CometChat.getLoggedInUser()?.uid ?? ""
            let filteredUsers = users.filter { $0.uid != loggedInUID }
            
            DispatchQueue.main.async {
                self?.users = filteredUsers
                self?.tableView.reloadData()
                self?.updateEmptyState()
            }
        }) { [weak self] error in
            DispatchQueue.main.async {
                self?.users = []
                self?.tableView.reloadData()
                self?.updateEmptyState()
            }
        }
    }
    
    private func fetchGroups() {
        let limit = 30
        let builder = GroupsRequest.GroupsRequestBuilder(limit: limit)
        
        if !searchText.isEmpty {
            _ = builder.set(searchKeyword: searchText)
        }
        
        groupsRequest = builder.build()
        
        groupsRequest?.fetchNext(onSuccess: { [weak self] groups in
            DispatchQueue.main.async {
                self?.groups = groups
                self?.tableView.reloadData()
                self?.updateEmptyState()
            }
        }) { [weak self] error in
            DispatchQueue.main.async {
                self?.groups = []
                self?.tableView.reloadData()
                self?.updateEmptyState()
            }
        }
    }
    
    // MARK: - Actions
    
    @objc private func segmentChanged() {
        selectedType = ContactType(rawValue: segmentedControl.selectedSegmentIndex) ?? .users
        
        // Clear search when switching tabs
        searchBar.text = ""
        searchText = ""
        
        // Update search bar placeholder
        searchBar.placeholder = selectedType == .users ? "Search users" : "Search groups"
        
        if selectedType == .groups && groups.isEmpty {
            fetchGroups()
        } else if selectedType == .users && users.isEmpty {
            fetchUsers()
        } else {
            tableView.reloadData()
        }
    }
    
    // MARK: - Call Methods
    
    private func initiateCall(to receiverId: String, receiverType: CometChat.ReceiverType, callType: CometChat.CallType) {
        let call = Call(receiverId: receiverId, callType: callType, receiverType: receiverType)
        
        CometChat.initiateCall(call: call, timeout: 45.0, onSuccess: { [weak self] initiatedCall in
            guard let initiatedCall = initiatedCall else {
                print("❌ Initiated call is nil")
                return
            }
            print("✅ Call initiated: \(initiatedCall.sessionID ?? "")")
            
            DispatchQueue.main.async {
                self?.showOutgoingCallScreen(for: initiatedCall)
            }
        }, onError: { [weak self] error in
            print("❌ Failed to initiate call: \(error?.errorDescription ?? "Unknown error")")
            DispatchQueue.main.async {
                self?.showAlert(message: "Failed to initiate call: \(error?.errorDescription ?? "Unknown error")")
            }
        })
    }
    
    private func showOutgoingCallScreen(for call: Call) {
        let outgoingCallVC = OutgoingCallViewController(call: call)
        
        outgoingCallVC.onCallAccepted = { [weak self] acceptedCall in
            print("✅ Call was accepted, starting call session")
            self?.startCallSession(for: acceptedCall)
        }
        
        outgoingCallVC.onCallCancelled = {
            print("📞 Call was cancelled")
        }
        
        present(outgoingCallVC, animated: true)
    }
    
    private func startCallSession(for call: Call) {
        guard let sessionId = call.sessionID else {
            print("❌ Session ID is nil")
            return
        }
        
        print("🔄 Starting call session for: \(sessionId)")
        
        // Delegate to AppDelegate for centralized session management
        if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
            appDelegate.startOutgoingCallSession(for: call)
        } else {
            print("❌ Could not get AppDelegate")
            showAlert(message: "Failed to start call session")
        }
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDelegate, UITableViewDataSource

extension ContactsViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return selectedType == .users ? users.count : groups.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ContactCell", for: indexPath) as! ContactCell
        
        if selectedType == .users {
            let user = users[indexPath.row]
            cell.configure(with: user)
            cell.onAudioCall = { [weak self] in
                self?.initiateCall(to: user.uid ?? "", receiverType: .user, callType: .audio)
            }
            cell.onVideoCall = { [weak self] in
                self?.initiateCall(to: user.uid ?? "", receiverType: .user, callType: .video)
            }
        } else {
            let group = groups[indexPath.row]
            cell.configure(with: group)
            cell.onAudioCall = { [weak self] in
                self?.initiateCall(to: group.guid, receiverType: .group, callType: .audio)
            }
            cell.onVideoCall = { [weak self] in
                self?.initiateCall(to: group.guid, receiverType: .group, callType: .video)
            }
        }
        
        return cell
    }
}

// MARK: - ContactCell

class ContactCell: UITableViewCell {
    
    var onAudioCall: (() -> Void)?
    var onVideoCall: (() -> Void)?
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.textColor = DesignSystem.Colors.label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let audioButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "phone.fill"), for: .normal)
        button.tintColor = DesignSystem.Colors.success
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let videoButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "video.fill"), for: .normal)
        button.tintColor = DesignSystem.Colors.primary
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = DesignSystem.Colors.background
        contentView.backgroundColor = DesignSystem.Colors.background
        
        contentView.addSubview(nameLabel)
        contentView.addSubview(audioButton)
        contentView.addSubview(videoButton)
        
        audioButton.addTarget(self, action: #selector(audioButtonTapped), for: .touchUpInside)
        videoButton.addTarget(self, action: #selector(videoButtonTapped), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            nameLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            nameLabel.trailingAnchor.constraint(equalTo: videoButton.leadingAnchor, constant: -16),
            
            videoButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            videoButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            videoButton.widthAnchor.constraint(equalToConstant: 44),
            videoButton.heightAnchor.constraint(equalToConstant: 44),
            
            audioButton.trailingAnchor.constraint(equalTo: videoButton.leadingAnchor, constant: -8),
            audioButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            audioButton.widthAnchor.constraint(equalToConstant: 44),
            audioButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    func configure(with user: User) {
        nameLabel.text = user.name ?? user.uid ?? "Unknown"
    }
    
    func configure(with group: Group) {
        nameLabel.text = group.name ?? group.guid
    }
    
    @objc private func audioButtonTapped() {
        onAudioCall?()
    }
    
    @objc private func videoButtonTapped() {
        onVideoCall?()
    }
}

// MARK: - UISearchBarDelegate

extension ContactsViewController: UISearchBarDelegate {
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        self.searchText = searchText
        
        // Perform search based on selected tab
        if selectedType == .users {
            fetchUsers()
        } else {
            fetchGroups()
        }
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        searchText = ""
        searchBar.resignFirstResponder()
        
        // Refresh data
        if selectedType == .users {
            fetchUsers()
        } else {
            fetchGroups()
        }
    }
}
