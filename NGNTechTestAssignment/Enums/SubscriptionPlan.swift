//
//  SubscriptionPlan.swift
//  NGNTechTestAssignment
//
//  Created by Michael on 12/16/26.
//

enum SubscriptionPlan: CaseIterable {
    case yearly
    case monthly

    var title: String {
        switch self {
        case .yearly: "Yearly"
        case .monthly: "Monthly"
        }
    }

    var price: String {
        switch self {
        case .yearly: "$129.99"
        case .monthly: "$14.99"
        }
    }

    var buttonTitle: String {
        switch self {
        case .yearly: "Continue"
        case .monthly: "Start Free Trial"
        }
    }
}
