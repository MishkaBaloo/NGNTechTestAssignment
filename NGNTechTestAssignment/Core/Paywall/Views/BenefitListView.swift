//
//  BenefitListView.swift
//  NGNTechTestAssignment
//
//  Created by Michael on 12/16/26.
//

import SwiftUI

struct BenefitListView: View {
    private enum Layout {
        static let spacing: CGFloat = 12
        static let minimumLineHeight: CGFloat = 20
        static let iconCornerRadius: CGFloat = 8
        static let iconBackgroundOpacity = 0.1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.spacing) {
            benefit(.brick, "500+ curated pieces", "Hand-picked for each build set")
            benefit(.shipping, "Free shipping, monthly", "New crate at your door every month")
            benefit(.guide, "Exclusive build guides", "Step-by-step in the companion app")
            benefit(.check, "Cancel anytime", "No questions, no fees")
        }
        .font(.subheadline)
    }

    private func benefit(_ icon: ImageResource, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: Layout.spacing) {
            Image(icon)
                .foregroundStyle(Color.accentColor)
                .background(
                    Color.accentColor.opacity(Layout.iconBackgroundOpacity),
                    in: RoundedRectangle(cornerRadius: Layout.iconCornerRadius, style: .circular)
                )
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .fontWeight(.semibold)
                    .frame(minHeight: Layout.minimumLineHeight)
                Text(detail)
                    .foregroundStyle(Color.paywallSecondary)
                    .frame(minHeight: Layout.minimumLineHeight)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    BenefitListView()
}
