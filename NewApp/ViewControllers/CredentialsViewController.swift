//
//  CredentialsViewController.swift
//  NewApp
//
//  Beautiful credentials configuration screen with region chips
//

import UIKit
import CometChatSDK

class CredentialsViewController: UIViewController {
    
    // MARK: - Properties
    var onCredentialsSaved: (() -> Void)?
    private var selectedRegionIndex: Int = 2 // Default to IN
    
    // MARK: - UI Components
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        return scrollView
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let logoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "cometchat-logo") // Use your logo if available
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "App Credentials"
        label.font = DesignSystem.Typography.largeTitle
        label.textColor = DesignSystem.Colors.label
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = DesignSystem.Colors.secondaryBackground
        view.addCornerRadius(DesignSystem.CornerRadius.large)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // Region
    private let regionLabel: UILabel = {
        let label = UILabel()
        label.text = "REGION"
        label.font = DesignSystem.Typography.caption1
        label.textColor = DesignSystem.Colors.secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let regionStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    private lazy var usButton = createRegionButton(title: "🇺🇸 US", tag: 0)
    private lazy var euButton = createRegionButton(title: "🇪🇺 EU", tag: 1)
    private lazy var inButton = createRegionButton(title: "🇮🇳 IN", tag: 2)
    
    // App ID
    private let appIdLabel: UILabel = {
        let label = UILabel()
        label.text = "APP ID"
        label.font = DesignSystem.Typography.caption1
        label.textColor = DesignSystem.Colors.secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let appIdTextField: UITextField = {
        let textField = UITextField.styledTextField(placeholder: "Enter App ID")
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.returnKeyType = .next
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    // Auth Key
    private let authKeyLabel: UILabel = {
        let label = UILabel()
        label.text = "AUTH KEY"
        label.font = DesignSystem.Typography.caption1
        label.textColor = DesignSystem.Colors.secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let authKeyTextField: UITextField = {
        let textField = UITextField.styledTextField(placeholder: "Enter Auth Key")
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.returnKeyType = .done
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let continueButton: UIButton = {
        let button = UIButton.primaryButton(title: "Continue")
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupActions()
        loadCurrentCredentials()
        setupKeyboardHandling()
        
        title = "Settings"
        navigationItem.largeTitleDisplayMode = .never
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = DesignSystem.Colors.background
        
        // Add subviews
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(logoImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(cardView)
        
        cardView.addSubview(regionLabel)
        cardView.addSubview(regionStackView)
        regionStackView.addArrangedSubview(usButton)
        regionStackView.addArrangedSubview(euButton)
        regionStackView.addArrangedSubview(inButton)
        
        cardView.addSubview(appIdLabel)
        cardView.addSubview(appIdTextField)
        cardView.addSubview(authKeyLabel)
        cardView.addSubview(authKeyTextField)
        cardView.addSubview(continueButton)
        cardView.addSubview(activityIndicator)
        
        // Layout
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // ContentView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Logo
            logoImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 40),
            logoImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            logoImageView.heightAnchor.constraint(equalToConstant: 40),
            
            // Title
            titleLabel.topAnchor.constraint(equalTo: logoImageView.bottomAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            // Card
            cardView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 32),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40),
            
            // Region Label
            regionLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 24),
            regionLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            
            // Region Stack
            regionStackView.topAnchor.constraint(equalTo: regionLabel.bottomAnchor, constant: 12),
            regionStackView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            regionStackView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            regionStackView.heightAnchor.constraint(equalToConstant: 44),
            
            // App ID Label
            appIdLabel.topAnchor.constraint(equalTo: regionStackView.bottomAnchor, constant: 20),
            appIdLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            
            // App ID TextField
            appIdTextField.topAnchor.constraint(equalTo: appIdLabel.bottomAnchor, constant: 12),
            appIdTextField.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            appIdTextField.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            
            // Auth Key Label
            authKeyLabel.topAnchor.constraint(equalTo: appIdTextField.bottomAnchor, constant: 20),
            authKeyLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            
            // Auth Key TextField
            authKeyTextField.topAnchor.constraint(equalTo: authKeyLabel.bottomAnchor, constant: 12),
            authKeyTextField.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            authKeyTextField.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            
            // Continue Button
            continueButton.topAnchor.constraint(equalTo: authKeyTextField.bottomAnchor, constant: 24),
            continueButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            continueButton.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            continueButton.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -24),
            
            // Activity Indicator
            activityIndicator.centerXAnchor.constraint(equalTo: continueButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: continueButton.centerYAnchor)
        ])
        
        // Set initial selection
        updateRegionButtons()
    }
    
    private func createRegionButton(title: String, tag: Int) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = DesignSystem.Typography.body
        button.tag = tag
        button.layer.cornerRadius = 12
        button.layer.borderWidth = 1
        button.addTarget(self, action: #selector(regionButtonTapped(_:)), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }
    
    private func updateRegionButtons() {
        let buttons = [usButton, euButton, inButton]
        
        for (index, button) in buttons.enumerated() {
            let isSelected = index == selectedRegionIndex
            
            if isSelected {
                button.backgroundColor = DesignSystem.Colors.primary.withAlphaComponent(0.15)
                button.layer.borderColor = DesignSystem.Colors.primary.cgColor
                button.setTitleColor(DesignSystem.Colors.primary, for: .normal)
            } else {
                button.backgroundColor = .clear
                button.layer.borderColor = DesignSystem.Colors.separator.cgColor
                button.setTitleColor(DesignSystem.Colors.label, for: .normal)
            }
        }
    }
    
    private func setupActions() {
        continueButton.addTarget(self, action: #selector(continueButtonTapped), for: .touchUpInside)
        appIdTextField.delegate = self
        authKeyTextField.delegate = self
    }
    
    private func setupKeyboardHandling() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tapGesture)
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    private func loadCurrentCredentials() {
        appIdTextField.text = CometChatConstants.appID
        authKeyTextField.text = CometChatConstants.authKey
        
        let region = CometChatConstants.region.lowercased()
        switch region {
        case "us":
            selectedRegionIndex = 0
        case "eu":
            selectedRegionIndex = 1
        case "in":
            selectedRegionIndex = 2
        default:
            selectedRegionIndex = 2
        }
        
        updateRegionButtons()
    }
    
    // MARK: - Actions
    
    @objc private func regionButtonTapped(_ sender: UIButton) {
        selectedRegionIndex = sender.tag
        updateRegionButtons()
    }
    
    @objc private func continueButtonTapped() {
        guard let appId = appIdTextField.text?.trimmingCharacters(in: .whitespaces), !appId.isEmpty else {
            showError(message: "Please enter App ID")
            return
        }
        
        guard let authKey = authKeyTextField.text?.trimmingCharacters(in: .whitespaces), !authKey.isEmpty else {
            showError(message: "Please enter Auth Key")
            return
        }
        
        let regions = ["us", "eu", "in"]
        let region = regions[selectedRegionIndex]
        
        saveCredentials(appId: appId, authKey: authKey, region: region)
    }
    
    private func saveCredentials(appId: String, authKey: String, region: String) {
        view.endEditing(true)
        
        continueButton.setTitle("", for: .normal)
        continueButton.isEnabled = false
        activityIndicator.startAnimating()
        
        // Save to UserDefaults
        UserDefaults.standard.set(appId, forKey: "CometChatAppID")
        UserDefaults.standard.set(authKey, forKey: "CometChatAuthKey")
        UserDefaults.standard.set(region, forKey: "CometChatRegion")
        UserDefaults.standard.synchronize()
        
        print("✅ Credentials saved: appId=\(appId), region=\(region)")
        
        // Logout current user if logged in
        CometChat.logout(onSuccess: { [weak self] _ in
            print("✅ Logged out successfully")
            self?.reinitializeApp()
        }, onError: { [weak self] error in
            print("⚠️ Logout error (continuing anyway): \(error.errorDescription ?? "")")
            self?.reinitializeApp()
        })
    }
    
    private func reinitializeApp() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.activityIndicator.stopAnimating()
            self?.continueButton.setTitle("Continue", for: .normal)
            self?.continueButton.isEnabled = true
            
            // Show success message
            let alert = UIAlertController(
                title: "Success",
                message: "Credentials saved successfully. Please restart the app.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
                self?.onCredentialsSaved?()
            })
            self?.present(alert, animated: true)
        }
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func keyboardWillShow(notification: NSNotification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        
        let contentInsets = UIEdgeInsets(top: 0, left: 0, bottom: keyboardFrame.height, right: 0)
        scrollView.contentInset = contentInsets
        scrollView.scrollIndicatorInsets = contentInsets
    }
    
    @objc private func keyboardWillHide(notification: NSNotification) {
        scrollView.contentInset = .zero
        scrollView.scrollIndicatorInsets = .zero
    }
    
    private func showError(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITextFieldDelegate

extension CredentialsViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == appIdTextField {
            authKeyTextField.becomeFirstResponder()
        } else if textField == authKeyTextField {
            textField.resignFirstResponder()
            continueButtonTapped()
        }
        return true
    }
}
