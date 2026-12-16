//
//  PaywallViewModel.swift
//  NGNTechTestAssignment
//
//  Created by Michael on 12/16/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class PaywallViewModel {
    enum Operation {
        case purchase
        case restore
    }

    struct Notice: Identifiable {
        enum Kind {
            case information
            case success
            case warning
        }

        let id = UUID()
        let kind: Kind
        let title: String
        let message: String
    }

    private(set) var selectedPlan: SubscriptionPlan = .yearly
    private(set) var operation: Operation?
    var notice: Notice?

    private let purchaseService: any PurchaseServicing

    init(purchaseService: any PurchaseServicing = MockPurchaseService()) {
        self.purchaseService = purchaseService
    }

    func select(_ plan: SubscriptionPlan) {
        guard operation == nil else { return }
        selectedPlan = plan
    }

    func perform(_ action: Operation) async {
        guard operation == nil else { return }
        operation = action
        defer { operation = nil }

        do {
            switch action {
            case .purchase:
                try await purchaseService.purchase(selectedPlan)
                notice = Notice(
                    kind: .success,
                    title: selectedPlan == .yearly ? "Subscription activated" : "Free trial started",
                    message: "Your \(selectedPlan.title) plan is active in this demo. You won't be charged."
                )
            case .restore:
                selectedPlan = try await purchaseService.restore()
                notice = Notice(
                    kind: .success,
                    title: "Purchases restored",
                    message: "Your \(selectedPlan.title) plan has been restored."
                )
            }
        } catch is CancellationError {
            return
        } catch PurchaseError.noPurchases {
            notice = Notice(
                kind: .warning,
                title: "No purchases found",
                message: "Choose a plan and complete a simulated purchase before restoring."
            )
        } catch {
            notice = Notice(
                kind: .warning,
                title: action == .purchase ? "Purchase failed" : "Restore failed",
                message: "Please try again."
            )
        }
    }

    func close() {
        notice = Notice(
            kind: .information,
            title: "Close paywall",
            message: "This would return you to the app. The demo keeps the offer open."
        )
    }

    func showTerms() {
        notice = Notice(
            kind: .information,
            title: "Terms of Use",
            message: "Subscriptions renew automatically until canceled. This demo processes no payments."
        )
    }

    func showPrivacyPolicy() {
        notice = Notice(
            kind: .information,
            title: "Privacy Policy",
            message: "Your simulated purchase stays in memory and is cleared when you quit the app."
        )
    }
}
