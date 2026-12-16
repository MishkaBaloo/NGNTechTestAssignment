//
//  PaywallView.swift
//  NGNTechTestAssignment
//
//  Created by Michael on 12/16/26.
//

import SwiftUI

struct PaywallView: View {
    private enum Layout {
        static let closeDiameter: CGFloat = 32
        static let closeSymbolSize: CGFloat = 14
        static let closeTopInset: CGFloat = 54
        static let closeHitPadding = (PaywallLayout.minimumTapSize - closeDiameter) / 2
        static let purchaseButtonHeight: CGFloat = 54
        static let headerGap: CGFloat = 20
        static let plansGap: CGFloat = 24
        static let renewalTextInset: CGFloat = 7
        static let linkSpacing: CGFloat = 24
    }

    @State private var model = PaywallViewModel()
    @State private var isScrolled = false

    var body: some View {
        GeometryReader { geometry in
            let insets = geometry.safeAreaInsets
            let height = geometry.size.height + insets.top + insets.bottom

            ScrollView {
                VStack(spacing: 0) {
                    PaywallHeaderView()
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: Layout.headerGap)
                    BenefitListView()
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, PaywallLayout.contentInset)
                    Spacer(minLength: Layout.plansGap)
                    VStack(spacing: 0) {
                        plans
                        purchaseButton
                            .padding(.top, 12)
                        footer
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, PaywallLayout.contentInset)
                }
                .overlay(alignment: .topTrailing) {
                    closeButton
                        .padding(.top, max(Layout.closeTopInset, insets.top) - Layout.closeHitPadding)
                        .padding(.trailing, PaywallLayout.contentInset - Layout.closeHitPadding)
                }
                .padding(.bottom, PaywallLayout.contentInset)
                .frame(maxWidth: PaywallLayout.maximumWidth, minHeight: height)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y > 0
            } action: { _, scrolled in
                isScrolled = scrolled
            }
            .scrollEdgeEffectHidden(!isScrolled, for: .top)
            .ignoresSafeArea()
        }
        .background(Color.paywallBackground.ignoresSafeArea())
        .buttonStyle(.plain)
        .disabled(model.operation != nil)
        .sensoryFeedback(.selection, trigger: model.selectedPlan) { _, _ in
            // Restoring a different plan already produces success feedback.
            model.notice == nil
        }
        .sensoryFeedback(.impact(weight: .light), trigger: model.operation) { _, operation in
            operation != nil
        }
        .sensoryFeedback(trigger: model.notice?.kind) { _, kind in
            switch kind {
            case .success: .success
            case .warning: .warning
            case .information, nil: nil
            }
        }
        .alert(item: $model.notice) { notice in
            Alert(title: Text(notice.title), message: Text(notice.message))
        }
    }
}

// MARK: - Controls

private extension PaywallView {
    var closeButton: some View {
        Button(action: model.close) {
            Image(systemName: "xmark")
                .font(.system(size: Layout.closeSymbolSize, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: Layout.closeDiameter, height: Layout.closeDiameter)
                .background(Color.paywallCloseBackground, in: Circle())
                .padding(Layout.closeHitPadding)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Close")
    }

    var plans: some View {
        VStack(spacing: 8) {
            ForEach(SubscriptionPlan.allCases, id: \.self) { plan in
                Button {
                    model.select(plan)
                } label: {
                    PlanOptionView(plan: plan, isSelected: plan == model.selectedPlan)
                }
                .accessibilityAddTraits(plan == model.selectedPlan ? .isSelected : [])
                .accessibilityIdentifier("plan.\(plan.title)")
            }
        }
    }

    var purchaseButton: some View {
        Button {
            Task { await model.perform(.purchase) }
        } label: {
            operationLabel(model.selectedPlan.buttonTitle, for: .purchase)
                .font(.body.weight(.semibold))
                .foregroundStyle(.white)
                .tint(.white)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, minHeight: Layout.purchaseButtonHeight)
                .background(Color.accentColor, in: PaywallLayout.controlShape)
        }
    }

    var footer: some View {
        VStack(spacing: 0) {
            Text(
                "Auto-renews at the price above until canceled in Settings\nCancel at least 24h before renewal."
            )
            .font(.caption)
            .lineSpacing(2)
            .foregroundStyle(Color.paywallSecondary)
            .multilineTextAlignment(.center)
            .padding(.vertical, Layout.renewalTextInset)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: Layout.linkSpacing) { links }
                VStack(spacing: 0) { links }
            }
            .font(.footnote)
            .foregroundStyle(Color.accentColor)
        }
    }

    @ViewBuilder
    var links: some View {
        Button {
            Task { await model.perform(.restore) }
        } label: {
            operationLabel("Restore Purchases", for: .restore)
                .controlSize(.small)
                .frame(minHeight: PaywallLayout.minimumTapSize)
                .contentShape(Rectangle())
        }
        Button(action: model.showTerms) {
            Text("Terms of Use")
                .frame(minHeight: PaywallLayout.minimumTapSize)
                .contentShape(Rectangle())
        }
        Button(action: model.showPrivacyPolicy) {
            Text("Privacy Policy")
                .frame(minHeight: PaywallLayout.minimumTapSize)
                .contentShape(Rectangle())
        }
    }

    func operationLabel(_ title: String, for operation: PaywallViewModel.Operation) -> some View {
        let isLoading = model.operation == operation
        return Text(title)
            .opacity(isLoading ? 0 : 1)
            .overlay {
                if isLoading {
                    ProgressView().accessibilityLabel("Processing")
                }
            }
    }
}

#Preview {
    PaywallView()
}
