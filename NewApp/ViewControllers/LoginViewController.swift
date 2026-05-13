//
//  LoginViewController.swift
//  NewApp
//
//  Beautiful login screen with sample users from CometChat API
//

import UIKit
import CometChatSDK

class LoginViewController: UIViewController {
    
    // MARK: - Properties
    var onLoginSuccess: (() -> Void)?
    
    private var sampleUsers: [(name: String, uid: String, avatar: String)] = []
    private var selectedUserIndex: Int?
    
    // MARK: - UI Components
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.delaysContentTouches = false // Immediate touch response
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
        label.text = "Sign in to CometChat"
        label.font = DesignSystem.Typography.largeTitle
        label.textColor = DesignSystem.Colors.label
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let chooseSampleUserLabel: UILabel = {
        let label = UILabel()
        label.text = "CHOOSE A SAMPLE USER"
        label.font = DesignSystem.Typography.caption1
        label.textColor = DesignSystem.Colors.secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let sampleUsersCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumInteritemSpacing = 12
        layout.minimumLineSpacing = 12
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.isUserInteractionEnabled = true
        collectionView.allowsSelection = true
        collectionView.delaysContentTouches = false // Immediate touch response
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.register(SampleUserCell.self, forCellWithReuseIdentifier: "SampleUserCell")
        return collectionView
    }()
    
    private let dividerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        
        let divider1 = UIView()
        divider1.translatesAutoresizingMaskIntoConstraints = false
        divider1.backgroundColor = DesignSystem.Colors.separator
        view.addSubview(divider1)
        
        let orLabel = UILabel()
        orLabel.translatesAutoresizingMaskIntoConstraints = false
        orLabel.text = "  OR  "
        orLabel.backgroundColor = DesignSystem.Colors.background
        orLabel.textColor = DesignSystem.Colors.tertiaryLabel
        orLabel.font = DesignSystem.Typography.caption1
        view.addSubview(orLabel)
        
        NSLayoutConstraint.activate([
            divider1.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            divider1.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            divider1.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            divider1.heightAnchor.constraint(equalToConstant: 1),
            
            orLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            orLabel.centerYAnchor.constraint(equalTo: divider1.centerYAnchor)
        ])
        
        return view
    }()
    
    private let enterUidLabel: UILabel = {
        let label = UILabel()
        label.text = "ENTER YOUR UID"
        label.font = DesignSystem.Typography.caption1
        label.textColor = DesignSystem.Colors.secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let userTextField: UITextField = {
        let textField = UITextField.styledTextField(placeholder: "Enter UID")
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
    
    private let changeCredentialsButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        
        let fullText = "Change App Credentials"
        let attributedText = NSMutableAttributedString(string: fullText)
        
        // "Change" in secondary color
        let changeRange = (fullText as NSString).range(of: "Change")
        attributedText.addAttribute(.foregroundColor, value: DesignSystem.Colors.secondaryLabel, range: changeRange)
        
        // "App Credentials" in primary color
        let credentialsRange = (fullText as NSString).range(of: "App Credentials")
        attributedText.addAttribute(.foregroundColor, value: DesignSystem.Colors.primary, range: credentialsRange)
        
        button.setAttributedTitle(attributedText, for: .normal)
        button.titleLabel?.font = DesignSystem.Typography.body
        
        return button
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupActions()
        setupKeyboardHandling()
        
        // Set up collection view delegate and data source
        sampleUsersCollectionView.delegate = self
        sampleUsersCollectionView.dataSource = self
        
        // Ensure scroll view doesn't delay touches on subviews
        scrollView.canCancelContentTouches = false
        
        fetchSampleUsers()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = DesignSystem.Colors.background
        
        // Add subviews
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(logoImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(chooseSampleUserLabel)
        contentView.addSubview(sampleUsersCollectionView)
        contentView.addSubview(dividerView)
        contentView.addSubview(enterUidLabel)
        contentView.addSubview(userTextField)
        contentView.addSubview(continueButton)
        contentView.addSubview(activityIndicator)
        contentView.addSubview(changeCredentialsButton)
        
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
            
            // Choose Sample User Label
            chooseSampleUserLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 32),
            chooseSampleUserLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            
            // Sample Users Collection View
            sampleUsersCollectionView.topAnchor.constraint(equalTo: chooseSampleUserLabel.bottomAnchor, constant: 12),
            sampleUsersCollectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            sampleUsersCollectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            sampleUsersCollectionView.heightAnchor.constraint(equalToConstant: 270),
            
            // Divider
            dividerView.topAnchor.constraint(equalTo: sampleUsersCollectionView.bottomAnchor, constant: 24),
            dividerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            dividerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            dividerView.heightAnchor.constraint(equalToConstant: 20),
            
            // Enter UID Label
            enterUidLabel.topAnchor.constraint(equalTo: dividerView.bottomAnchor, constant: 24),
            enterUidLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            
            // User TextField
            userTextField.topAnchor.constraint(equalTo: enterUidLabel.bottomAnchor, constant: 12),
            userTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            userTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            // Continue Button
            continueButton.topAnchor.constraint(equalTo: userTextField.bottomAnchor, constant: 20),
            continueButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            continueButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            // Activity Indicator
            activityIndicator.centerXAnchor.constraint(equalTo: continueButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: continueButton.centerYAnchor),
            
            // Change Credentials Button
            changeCredentialsButton.topAnchor.constraint(equalTo: continueButton.bottomAnchor, constant: 16),
            changeCredentialsButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            changeCredentialsButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40)
        ])
    }
    
    private func setupActions() {
        continueButton.addTarget(self, action: #selector(continueButtonTapped), for: .touchUpInside)
        changeCredentialsButton.addTarget(self, action: #selector(changeCredentialsTapped), for: .touchUpInside)
        userTextField.delegate = self
        userTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
    }
    
    private func setupKeyboardHandling() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false // Don't block collection view touches
        tapGesture.delegate = self
        view.addGestureRecognizer(tapGesture)
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    // MARK: - Actions
    
    @objc private func continueButtonTapped() {
        let uid: String
        
        if let selectedIndex = selectedUserIndex {
            uid = sampleUsers[selectedIndex].uid
        } else if let text = userTextField.text?.trimmingCharacters(in: .whitespaces), !text.isEmpty {
            uid = text
        } else {
            showError(message: "Please select a user or enter a UID")
            return
        }
        
        performLogin(uid: uid)
    }
    
    @objc private func changeCredentialsTapped() {
        let credentialsVC = CredentialsViewController()
        credentialsVC.onCredentialsSaved = { [weak self] in
            self?.navigationController?.popViewController(animated: true)
        }
        navigationController?.pushViewController(credentialsVC, animated: true)
    }
    
    @objc private func textFieldDidChange() {
        // Deselect sample user when typing in manual UID field
        if let text = userTextField.text, !text.isEmpty {
            if let selectedIndex = selectedUserIndex {
                selectedUserIndex = nil
                sampleUsersCollectionView.reloadItems(at: [IndexPath(row: selectedIndex, section: 0)])
            }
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
    
    // MARK: - Fetch Sample Users
    
    private func fetchSampleUsers() {
        guard let url = URL(string: "https://assets.cometchat.io/sampleapp/sampledata.json") else {
            print("❌ Invalid URL")
            return
        }
        
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            if let error = error {
                print("❌ Error fetching data: \(error.localizedDescription)")
                return
            }
            
            guard let data = data else {
                print("❌ No data received")
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let users = json["users"] as? [[String: Any]] {
                    
                    let userTuples: [(name: String, uid: String, avatar: String)] = users.compactMap { user in
                        if let name = user["name"] as? String,
                           let uid = user["uid"] as? String,
                           let avatar = user["avatar"] as? String {
                            return (name: name, uid: uid, avatar: avatar)
                        }
                        return nil
                    }
                    
                    DispatchQueue.main.async {
                        self?.sampleUsers = userTuples
                        self?.sampleUsersCollectionView.reloadData()
                    }
                }
            } catch {
                print("❌ Error parsing JSON: \(error.localizedDescription)")
            }
        }
        
        task.resume()
    }
    
    // MARK: - Login
    
    private func performLogin(uid: String) {
        view.endEditing(true)
        
        continueButton.setTitle("", for: .normal)
        continueButton.isEnabled = false
        activityIndicator.startAnimating()
        
        CometChat.login(UID: uid, authKey: CometChatConstants.authKey, onSuccess: { [weak self] user in
            DispatchQueue.main.async {
                self?.activityIndicator.stopAnimating()
                self?.continueButton.setTitle("Continue", for: .normal)
                self?.continueButton.isEnabled = true
                self?.onLoginSuccess?()
            }
        }, onError: { [weak self] error in
            DispatchQueue.main.async {
                self?.activityIndicator.stopAnimating()
                self?.continueButton.setTitle("Continue", for: .normal)
                self?.continueButton.isEnabled = true
                self?.showError(message: error.errorDescription ?? "Login failed. Please try again.")
            }
        })
    }
    
    private func showError(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UICollectionViewDelegate & DataSource

extension LoginViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return sampleUsers.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SampleUserCell", for: indexPath) as! SampleUserCell
        
        let user = sampleUsers[indexPath.row]
        let isSelected = selectedUserIndex == indexPath.row
        
        cell.configure(name: user.name, uid: user.uid, avatarURL: user.avatar, isSelected: isSelected)
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.bounds.width - 24) / 3 // 3 columns with 12pt spacing
        return CGSize(width: width, height: 115)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // Deselect the cell immediately (we handle selection manually)
        collectionView.deselectItem(at: indexPath, animated: false)
        
        let previousIndex = selectedUserIndex
        
        // Always select the tapped cell (no toggle - radio button behavior)
        selectedUserIndex = indexPath.row
        userTextField.text = "" // Clear manual input
        
        // Reload affected cells
        var indexPathsToReload = [indexPath]
        if let previous = previousIndex, previous != indexPath.row {
            indexPathsToReload.append(IndexPath(row: previous, section: 0))
        }
        
        collectionView.reloadItems(at: indexPathsToReload)
    }
    
    func collectionView(_ collectionView: UICollectionView, shouldSelectItemAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    func collectionView(_ collectionView: UICollectionView, shouldHighlightItemAt indexPath: IndexPath) -> Bool {
        return true
    }
}

// MARK: - UITextFieldDelegate

extension LoginViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        continueButtonTapped()
        return true
    }
}

// MARK: - UIGestureRecognizerDelegate

extension LoginViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        // Don't handle tap if it's on the collection view
        if touch.view?.isDescendant(of: sampleUsersCollectionView) == true {
            return false
        }
        return true
    }
}

// MARK: - Sample User Cell

class SampleUserCell: UICollectionViewCell {
    
    private let avatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 25
        imageView.backgroundColor = DesignSystem.Colors.tertiaryBackground
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let checkmarkImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "checkmark.circle.fill")
        imageView.tintColor = .systemGreen
        imageView.isHidden = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = DesignSystem.Typography.caption1
        label.textColor = DesignSystem.Colors.label
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let uidLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 10)
        label.textColor = DesignSystem.Colors.tertiaryLabel
        label.textAlignment = .center
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        // Enable user interaction
        contentView.isUserInteractionEnabled = true
        isUserInteractionEnabled = true
        
        contentView.backgroundColor = DesignSystem.Colors.secondaryBackground
        contentView.layer.cornerRadius = 12
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = DesignSystem.Colors.separator.cgColor
        
        contentView.addSubview(avatarImageView)
        contentView.addSubview(checkmarkImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(uidLabel)
        
        NSLayoutConstraint.activate([
            avatarImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            avatarImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            avatarImageView.widthAnchor.constraint(equalToConstant: 50),
            avatarImageView.heightAnchor.constraint(equalToConstant: 50),
            
            checkmarkImageView.trailingAnchor.constraint(equalTo: avatarImageView.trailingAnchor, constant: 2),
            checkmarkImageView.bottomAnchor.constraint(equalTo: avatarImageView.bottomAnchor, constant: 2),
            checkmarkImageView.widthAnchor.constraint(equalToConstant: 18),
            checkmarkImageView.heightAnchor.constraint(equalToConstant: 18),
            
            nameLabel.topAnchor.constraint(equalTo: avatarImageView.bottomAnchor, constant: 8),
            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            
            uidLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 2),
            uidLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            uidLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4)
        ])
    }
    
    func configure(name: String, uid: String, avatarURL: String, isSelected: Bool) {
        nameLabel.text = name
        uidLabel.text = uid
        
        // Update selection state
        checkmarkImageView.isHidden = !isSelected
        
        // Update border - ensure it's visible when selected
        if isSelected {
            contentView.layer.borderWidth = 2
            contentView.layer.borderColor = DesignSystem.Colors.primary.cgColor
            contentView.backgroundColor = DesignSystem.Colors.primary.withAlphaComponent(0.15)
        } else {
            contentView.layer.borderWidth = 1
            contentView.layer.borderColor = DesignSystem.Colors.separator.cgColor
            contentView.backgroundColor = DesignSystem.Colors.secondaryBackground
        }
        
        // Load avatar
        if let url = URL(string: avatarURL) {
            URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
                if let data = data, let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        self?.avatarImageView.image = image
                    }
                } else {
                    // Fallback to placeholder if image fails to load
                    DispatchQueue.main.async {
                        self?.avatarImageView.image = nil
                        self?.avatarImageView.backgroundColor = DesignSystem.Colors.tertiaryBackground
                    }
                }
            }.resume()
        }
    }
}
