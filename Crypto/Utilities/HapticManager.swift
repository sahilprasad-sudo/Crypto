//
//  HapticManager.swift
//  Crypto
//
//  Created by Sahil Prasad on 06/11/26.
//

import UIKit

enum HapticManager {
    private static let notificationGenerator = UINotificationFeedbackGenerator()
    private static let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private static let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private static let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private static let selectionFeedback = UISelectionFeedbackGenerator()
    
    static func notification(type: UINotificationFeedbackGenerator.FeedbackType) {
        notificationGenerator.prepare()
        notificationGenerator.notificationOccurred(type)
    }
    
    static func impact(style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        switch style {
        case .light:
            lightImpact.prepare()
            lightImpact.impactOccurred()
        case .medium:
            mediumImpact.prepare()
            mediumImpact.impactOccurred()
        case .heavy:
            heavyImpact.prepare()
            heavyImpact.impactOccurred()
        default:
            mediumImpact.prepare()
            mediumImpact.impactOccurred()
        }
    }
    
    static func selection() {
        selectionFeedback.prepare()
        selectionFeedback.selectionChanged()
    }
}
