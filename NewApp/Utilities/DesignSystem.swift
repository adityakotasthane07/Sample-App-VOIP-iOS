//
//  DesignSystem.swift
//  NewApp
//
//  Centralized design system for consistent UI
//

import UIKit

struct DesignSystem {
    
    // MARK: - Colors (CometChat Connect Dark Theme)
    
    struct Colors {
        // Primary colors
        static let primary = UIColor(hex: "#8C78F0") // accentPurple
        static let secondary = UIColor.systemGray
        static let success = UIColor.systemGreen
        static let danger = UIColor(hex: "#C73C3E") // statusError
        static let warning = UIColor.systemOrange
        
        // Background colors
        static let background = UIColor(hex: "#141414") // appBackground
        static let secondaryBackground = UIColor(hex: "#1A1A1A") // cardBackground
        static let tertiaryBackground = UIColor(hex: "#1A1A1A") // cardBackground
        
        // Text colors
        static let label = UIColor.white // textPrimary
        static let secondaryLabel = UIColor(hex: "#989898") // textSecondary
        static let tertiaryLabel = UIColor(hex: "#858585") // textTertiary
        
        // Border colors
        static let separator = UIColor(hex: "#383838") // borderPrimary
        static let borderLight = UIColor(hex: "#272727")
        
        // Call specific colors
        static let audioCall = UIColor.systemGreen
        static let videoCall = UIColor.systemBlue
        static let incomingCall = UIColor.systemTeal
        static let outgoingCall = UIColor.systemIndigo
        static let missedCall = UIColor.systemRed
    }
    
    // MARK: - Typography
    
    struct Typography {
        static let largeTitle = UIFont.systemFont(ofSize: 34, weight: .bold)
        static let title1 = UIFont.systemFont(ofSize: 28, weight: .bold)
        static let title2 = UIFont.systemFont(ofSize: 22, weight: .bold)
        static let title3 = UIFont.systemFont(ofSize: 20, weight: .semibold)
        static let headline = UIFont.systemFont(ofSize: 17, weight: .semibold)
        static let body = UIFont.systemFont(ofSize: 17, weight: .regular)
        static let callout = UIFont.systemFont(ofSize: 16, weight: .regular)
        static let subheadline = UIFont.systemFont(ofSize: 15, weight: .regular)
        static let footnote = UIFont.systemFont(ofSize: 13, weight: .regular)
        static let caption1 = UIFont.systemFont(ofSize: 12, weight: .regular)
        static let caption2 = UIFont.systemFont(ofSize: 11, weight: .regular)
    }
    
    // MARK: - Spacing
    
    struct Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }
    
    // MARK: - Corner Radius
    
    struct CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let extraLarge: CGFloat = 24
    }
    
    // MARK: - Shadows
    
    struct Shadow {
        static func apply(to view: UIView, style: ShadowStyle = .medium) {
            view.layer.shadowColor = UIColor.black.cgColor
            view.layer.shadowOpacity = style.opacity
            view.layer.shadowOffset = style.offset
            view.layer.shadowRadius = style.radius
        }
        
        enum ShadowStyle {
            case small
            case medium
            case large
            
            var opacity: Float {
                switch self {
                case .small: return 0.1
                case .medium: return 0.15
                case .large: return 0.2
                }
            }
            
            var offset: CGSize {
                switch self {
                case .small: return CGSize(width: 0, height: 2)
                case .medium: return CGSize(width: 0, height: 4)
                case .large: return CGSize(width: 0, height: 8)
                }
            }
            
            var radius: CGFloat {
                switch self {
                case .small: return 4
                case .medium: return 8
                case .large: return 16
                }
            }
        }
    }
    
    // MARK: - Icons
    
    struct Icons {
        // Navigation
        static let back = UIImage(systemName: "chevron.left")
        static let close = UIImage(systemName: "xmark")
        static let menu = UIImage(systemName: "line.3.horizontal")
        static let filter = UIImage(systemName: "line.3.horizontal.decrease.circle")
        static let search = UIImage(systemName: "magnifyingglass")
        static let settings = UIImage(systemName: "gearshape")
        static let profile = UIImage(systemName: "person.circle")
        
        // Calls
        static let audioCall = UIImage(systemName: "phone.fill")
        static let videoCall = UIImage(systemName: "video.fill")
        static let endCall = UIImage(systemName: "phone.down.fill")
        static let callIncoming = UIImage(systemName: "arrow.down.left")
        static let callOutgoing = UIImage(systemName: "arrow.up.right")
        static let callMissed = UIImage(systemName: "phone.down.fill")
        
        // Contacts
        static let person = UIImage(systemName: "person.fill")
        static let group = UIImage(systemName: "person.2.fill")
        static let contacts = UIImage(systemName: "person.2")
        
        // Status
        static let success = UIImage(systemName: "checkmark.circle.fill")
        static let error = UIImage(systemName: "exclamationmark.circle.fill")
        static let warning = UIImage(systemName: "exclamationmark.triangle.fill")
        static let info = UIImage(systemName: "info.circle.fill")
    }
}

// MARK: - UIView Extensions

extension UIView {
    func addCornerRadius(_ radius: CGFloat = DesignSystem.CornerRadius.medium) {
        layer.cornerRadius = radius
        layer.masksToBounds = true
    }
    
    func addBorder(color: UIColor = DesignSystem.Colors.separator, width: CGFloat = 1) {
        layer.borderColor = color.cgColor
        layer.borderWidth = width
    }
    
    func addShadow(style: DesignSystem.Shadow.ShadowStyle = .medium) {
        DesignSystem.Shadow.apply(to: self, style: style)
    }
}

// MARK: - UIButton Extensions

extension UIButton {
    static func primaryButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = DesignSystem.Typography.headline
        button.backgroundColor = DesignSystem.Colors.primary
        button.setTitleColor(.white, for: .normal)
        button.addCornerRadius(DesignSystem.CornerRadius.medium)
        button.heightAnchor.constraint(equalToConstant: 50).isActive = true
        return button
    }
    
    static func secondaryButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = DesignSystem.Typography.headline
        button.backgroundColor = DesignSystem.Colors.secondaryBackground
        button.setTitleColor(DesignSystem.Colors.primary, for: .normal)
        button.addCornerRadius(DesignSystem.CornerRadius.medium)
        button.heightAnchor.constraint(equalToConstant: 50).isActive = true
        return button
    }
    
    static func iconButton(icon: UIImage?, tintColor: UIColor = DesignSystem.Colors.primary) -> UIButton {
        let button = UIButton(type: .system)
        button.setImage(icon, for: .normal)
        button.tintColor = tintColor
        button.backgroundColor = DesignSystem.Colors.secondaryBackground
        button.addCornerRadius(25)
        button.widthAnchor.constraint(equalToConstant: 50).isActive = true
        button.heightAnchor.constraint(equalToConstant: 50).isActive = true
        return button
    }
}

// MARK: - UITextField Extensions

extension UITextField {
    static func styledTextField(placeholder: String) -> UITextField {
        let textField = UITextField()
        textField.placeholder = placeholder
        textField.font = DesignSystem.Typography.body
        textField.borderStyle = .none
        textField.backgroundColor = DesignSystem.Colors.tertiaryBackground
        textField.layer.cornerRadius = DesignSystem.CornerRadius.medium
        textField.layer.borderWidth = 1
        textField.layer.borderColor = DesignSystem.Colors.separator.cgColor
        textField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        
        // Text color
        textField.textColor = DesignSystem.Colors.label
        
        // Placeholder color
        textField.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: DesignSystem.Colors.tertiaryLabel]
        )
        
        // Add padding
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 50))
        textField.leftView = paddingView
        textField.leftViewMode = .always
        textField.rightView = paddingView
        textField.rightViewMode = .always
        
        return textField
    }
}

// MARK: - UIColor Hex Extension

extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b, a: UInt64
        switch hex.count {
        case 6:
            (r, g, b, a) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF, 255)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b, a) = (0, 0, 0, 255)
        }
        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }
}
