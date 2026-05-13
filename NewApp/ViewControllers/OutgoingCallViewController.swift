//
//  OutgoingCallViewController.swift
//  NewApp
//
//  Outgoing call screen (ringing state)
//

import UIKit
import CometChatSDK
import CometChatCallsSDK

class OutgoingCallViewController: UIViewController {
    
    // MARK: - Properties
    
    private let call: Call
    private var timer: Timer?
    private var elapsedTime: Int = 0
    
    var onCallAccepted: ((Call) -> Void)?
    var onCallCancelled: (() -> Void)?
    
    // MARK: - UI Components
    
    private let avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 80
        imageView.backgroundColor = .systemGray4
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 28, weight: .semibold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.text = "Calling..."
        label.font = .systemFont(ofSize: 18, weight: .regular)
        label.textColor = .white.withAlphaComponent(0.8)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let timerLabel: UILabel = {
        let label = UILabel()
        label.text = "00:00"
        label.font = .monospacedDigitSystemFont(ofSize: 16, weight: .regular)
        label.textColor = .white.withAlphaComponent(0.6)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .systemRed
        button.layer.cornerRadius = 35
        button.translatesAutoresizingMaskIntoConstraints = false
        
        let iconView = UIImageView(image: UIImage(systemName: "phone.down.fill"))
        iconView.tintColor = .white
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        button.addSubview(iconView)
        
        NSLayoutConstraint.activate([
            iconView.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 32),
            iconView.heightAnchor.constraint(equalToConstant: 32)
        ])
        
        return button
    }()
    
    // MARK: - Init
    
    init(call: Call) {
        self.call = call
        super.init(nibName: nil, bundle: nil)
        self.modalPresentationStyle = .fullScreen
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupCallInfo()
        startTimer()
        observeCallEvents()
    }
    
    deinit {
        timer?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 1.0)
        
        view.addSubview(avatarImageView)
        view.addSubview(nameLabel)
        view.addSubview(statusLabel)
        view.addSubview(timerLabel)
        view.addSubview(cancelButton)
        
        cancelButton.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            avatarImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            avatarImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 100),
            avatarImageView.widthAnchor.constraint(equalToConstant: 160),
            avatarImageView.heightAnchor.constraint(equalToConstant: 160),
            
            nameLabel.topAnchor.constraint(equalTo: avatarImageView.bottomAnchor, constant: 24),
            nameLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            nameLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            statusLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 8),
            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            timerLabel.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 4),
            timerLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            cancelButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            cancelButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -60),
            cancelButton.widthAnchor.constraint(equalToConstant: 70),
            cancelButton.heightAnchor.constraint(equalToConstant: 70)
        ])
    }
    
    private func setupCallInfo() {
        // Get receiver info
        if let user = call.callReceiver as? User {
            nameLabel.text = user.name ?? user.uid ?? "Unknown"
            
            // Load avatar
            if let avatarURL = user.avatar, let url = URL(string: avatarURL) {
                loadAvatar(from: url)
            } else {
                avatarImageView.image = createPlaceholderAvatar(name: user.name ?? "?")
            }
        } else if let group = call.callReceiver as? Group {
            nameLabel.text = group.name ?? "Group"
            avatarImageView.image = createPlaceholderAvatar(name: group.name ?? "G")
        } else {
            nameLabel.text = "Unknown"
            avatarImageView.image = createPlaceholderAvatar(name: "?")
        }
        
        // Set call type
        let callType = call.callType == .audio ? "Audio Call" : "Video Call"
        statusLabel.text = "Calling... (\(callType))"
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.elapsedTime += 1
            let minutes = self.elapsedTime / 60
            let seconds = self.elapsedTime % 60
            self.timerLabel.text = String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    private func observeCallEvents() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleCallAccepted(_:)),
            name: NSNotification.Name("OutgoingCallAccepted"),
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleCallRejected(_:)),
            name: NSNotification.Name("OutgoingCallRejected"),
            object: nil
        )
    }
    
    // MARK: - Actions
    
    @objc private func cancelButtonTapped() {
        print("📞 Cancel button tapped")
        
        guard let sessionId = call.sessionID else {
            dismiss(animated: true)
            return
        }
        
        // Reject the call (this cancels it from the caller's side)
        CometChat.rejectCall(sessionID: sessionId, status: .cancelled, onSuccess: { (call: Call?) in
            print("✅ Call cancelled successfully")
            
            DispatchQueue.main.async { [weak self] in
                self?.onCallCancelled?()
                self?.dismiss(animated: true)
            }
        }, onError: { (error: CometChatException?) in
            print("❌ Failed to cancel call: \(error?.errorDescription ?? "Unknown error")")
            
            // Dismiss anyway
            DispatchQueue.main.async { [weak self] in
                self?.onCallCancelled?()
                self?.dismiss(animated: true)
            }
        })
    }
    
    @objc private func handleCallAccepted(_ notification: Notification) {
        guard let sessionId = notification.userInfo?["sessionId"] as? String,
              sessionId == call.sessionID else {
            return
        }
        
        print("✅ Call accepted notification received")
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.onCallAccepted?(self.call)
            self.dismiss(animated: true)
        }
    }
    
    @objc private func handleCallRejected(_ notification: Notification) {
        guard let sessionId = notification.userInfo?["sessionId"] as? String,
              sessionId == call.sessionID else {
            return
        }
        
        print("❌ Call rejected notification received")
        
        DispatchQueue.main.async { [weak self] in
            self?.dismiss(animated: true)
        }
    }
    
    // MARK: - Helper Methods
    
    private func loadAvatar(from url: URL) {
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            guard let data = data, error == nil, let image = UIImage(data: data) else {
                return
            }
            DispatchQueue.main.async {
                self?.avatarImageView.image = image
            }
        }.resume()
    }
    
    private func createPlaceholderAvatar(name: String) -> UIImage {
        let size = CGSize(width: 160, height: 160)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            // Background
            UIColor.systemGray4.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            
            // Initial
            let initial = String(name.prefix(1)).uppercased()
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 64, weight: .semibold),
                .foregroundColor: UIColor.white
            ]
            let textSize = initial.size(withAttributes: attributes)
            let textRect = CGRect(
                x: (size.width - textSize.width) / 2,
                y: (size.height - textSize.height) / 2,
                width: textSize.width,
                height: textSize.height
            )
            initial.draw(in: textRect, withAttributes: attributes)
        }
    }
}
