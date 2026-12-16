//
//  PlanOptionView.swift
//  NGNTechTestAssignment
//
//  Created by Michael on 12/16/26.
//

import SwiftUI

struct PlanOptionView: View {
    private enum Layout {
        static let indicatorSize: CGFloat = 20
        static let borderWidth: CGFloat = 2
        static let yearlyHeight: CGFloat = 68
        static let monthlyHeight: CGFloat = 66
        static let separatorHeight: CGFloat = 15
        static let badgeTracking: CGFloat = -0.25
        static let badgeCornerRadius: CGFloat = 6
    }

    let plan: SubscriptionPlan
    let isSelected: Bool

    @ScaledMetric(relativeTo: .caption2) private var badgeSize = 10.0
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 10) {
            selectionIndicator
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    planDetails
                    Spacer(minLength: 0)
                    Text(plan.price)
                }
                VStack(alignment: .leading, spacing: 6) {
                    planDetails
                    Text(plan.price)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .font(.body.weight(.semibold))
        .foregroundStyle(Color.paywallPlanText)
        .padding(.leading, 14)
        .padding(.trailing, 12)
        .padding(.vertical, 12)
        .frame(minHeight: plan == .yearly ? Layout.yearlyHeight : Layout.monthlyHeight)
        .background(.white, in: PaywallLayout.controlShape)
        .overlay {
            if isSelected {
                PaywallLayout.controlShape.strokeBorder(Color.accentColor, lineWidth: Layout.borderWidth)
            }
        }
        .contentShape(Rectangle())
    }
}

// MARK: - Plan details

private extension PlanOptionView {
    var selectionIndicator: some View {
        Group {
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .resizable()
                    .foregroundStyle(Color.accentColor)
            } else {
                Circle().strokeBorder(Color.paywallUnselectedBorder, lineWidth: Layout.borderWidth)
            }
        }
        .frame(width: Layout.indicatorSize, height: Layout.indicatorSize)
        .accessibilityHidden(true)
    }

    var planDetails: some View {
        VStack(alignment: .leading, spacing: 4) {
            titleLayout {
                Text(plan.title)
                if plan == .yearly {
                    Text("BEST VALUE")
                        .font(.system(size: badgeSize, weight: .bold))
                        .tracking(Layout.badgeTracking)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(
                            Color.paywallBadge, in: RoundedRectangle(cornerRadius: Layout.badgeCornerRadius))
                }
            }

            Group {
                switch plan {
                case .yearly:
                    titleLayout {
                        Text("$10.83 / month")
                        if !typeSize.isAccessibilitySize {
                            Rectangle().frame(width: 1, height: Layout.separatorHeight)
                        }
                        Text("Save 30%")
                    }
                case .monthly:
                    Text("7-day free trial, then billed monthly")
                }
            }
            .font(.footnote)
            .foregroundStyle(Color.paywallSecondary)
        }
    }

    var titleLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 8))
    }
}

#Preview {
    PlanOptionView(plan: .yearly, isSelected: true)
}
