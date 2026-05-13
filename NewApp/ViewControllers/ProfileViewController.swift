//
//  ProfileViewController.swift
//  NewApp
//
//  User profile view with logout functionality
//

import UIKit
import CometChatSDK

class ProfileViewController: UIViewController {
    
    // MARK: - Properties
    
    var onLogout: (() -> Void)?
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = DesignSystem.Colors.secondaryBackground
        view.layer.cornerRadius = DesignSystem.CornerRadius.large
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let profileImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.backgroundColor = DesignSystem.Colors.primary
        imageView.layer.cornerRadius = 50
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = DesignSystem.Typography.title2
        label.textColor = DesignSystem.Colors.label
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let uidLabel: UILabel = {
        let label = UILabel()
        label.font = DesignSystem.Typography.subheadline
        label.textColor = DesignSystem.Colors.secondaryLabel
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let logoutButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Logout", for: .normal)
        button.titleLabel?.font = DesignSystem.Typography.headline
        button.backgroundColor = DesignSystem.Colors.danger
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = DesignSystem.CornerRadius.medium
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "xmark"), for: .normal)
        button.tintColor = DesignSystem.Colors.label
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadUserData()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = DesignSystem.Colors.background.withAlphaComponent(0.95)
        
        view.addSubview(containerView)
        containerView.addSubview(closeButton)
        containerView.addSubview(profileImageView)
        containerView.addSubview(nameLabel)
        containerView.addSubview(uidLabel)
        containerView.addSubview(logoutButton)
        
        NSLayoutConstraint.activate([
            // Container view
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            // Close button
            closeButton.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            closeButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            closeButton.widthAnchor.constraint(equalToConstant: 30),
            closeButton.heightAnchor.constraint(equalToConstant: 30),
            
            // Profile image
            profileImageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 60),
            profileImageView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            profileImageView.widthAnchor.constraint(equalToConstant: 100),
            profileImageView.heightAnchor.constraint(equalToConstant: 100),
            
            // Name label
            nameLabel.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: 20),
            nameLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            nameLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            // UID label
            uidLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 8),
            uidLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            uidLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            // Logout button
            logoutButton.topAnchor.constraint(equalTo: uidLabel.bottomAnchor, constant: 40),
            logoutButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            logoutButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            logoutButton.heightAnchor.constraint(equalToConstant: 50),
            logoutButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -30)
        ])
        
        // Add actions
        closeButton.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
        logoutButton.addTarget(self, action: #selector(logoutButtonTapped), for: .touchUpInside)
        
        // Add tap gesture to dismiss
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        view.addGestureRecognizer(tapGesture)
    }
    
    private func loadUserData() {
        guard let user = CometChat.getLoggedInUser() else {
            nameLabel.text = "Unknown User"
            uidLabel.text = ""
            return
        }
        
        nameLabel.text = user.name ?? "Unknown"
        uidLabel.text = user.uid ?? ""
        
        // Load avatar if available
        if let avatarURL = user.avatar, let url = URL(string: avatarURL) {
            loadImage(from: url)
        } else {
            // Show initials
            let initials = getInitials(from: user.name ?? "U")
            profileImageView.image = createInitialsImage(initials: initials)
        }
    }
    
    private func loadImage(from url: URL) {
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let data = data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                self?.profileImageView.image = image
            }
        }.resume()
    }
    
    private func getInitials(from name: String) -> String {
        let components = name.components(separatedBy: " ")
        let initials = components.compactMap { $0.first }.prefix(2)
        return String(initials).uppercased()
    }
    
    private func createInitialsImage(initials: String) -> UIImage? {
        let size = CGSize(width: 100, height: 100)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        defer { UIGraphicsEndImageContext() }
        
        let context = UIGraphicsGetCurrentContext()
        context?.setFillColor(DesignSystem.Colors.primary.cgColor)
        context?.fill(CGRect(origin: .zero, size: size))
        
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 40, weight: .semibold),
            .foregroundColor: UIColor.white
        ]
        
        let textSize = initials.size(withAttributes: attributes)
        let textRect = CGRect(
            x: (size.width - textSize.width) / 2,
            y: (size.height - textSize.height) / 2,
            width: textSize.width,
            height: textSize.height
        )
        
        initials.draw(in: textRect, withAttributes: attributes)
        
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    // MARK: - Actions
    
    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc private func backgroundTapped(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: view)
        if !containerView.frame.contains(location) {
            dismiss(animated: true)
        }
    }
    
    @objc private func logoutButtonTapped() {
        let alert = UIAlertController(
            title: "Logout",
            message: "Are you sure you want to logout?",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Logout", style: .destructive) { [weak self] _ in
            self?.performLogout()
        })
        
        present(alert, animated: true)
    }
    
    private func performLogout() {
        CometChat.logout(onSuccess: { [weak self] _ in
            print("✅ User logged out successfully")
            DispatchQueue.main.async {
                self?.dismiss(animated: true) {
                    self?.onLogout?()
                }
            }
        }, onError: { error in
            print("❌ Logout failed: \(error.errorDescription)")
            // Still dismiss and navigate to login even if logout fails
            DispatchQueue.main.async { [weak self] in
                self?.dismiss(animated: true) {
                    self?.onLogout?()
                }
            }
        })
    }
}
