//
//  PaywallHeaderView.swift
//  NGNTechTestAssignment
//
//  Created by Michael on 12/16/26.
//

import SwiftUI

struct PaywallHeaderView: View {
    private enum Layout {
        // The illustration is cropped relative to the original design, above the title.
        static let viewport = CGSize(width: 390, height: 217)
        static let artwork = CGRect(x: -3, y: -26, width: 393, height: 295)
        static let subtitleWidth: CGFloat = 296
        static let fadeHeight: CGFloat = 40
    }

    var body: some View {
        VStack(spacing: 0) {
            artwork

            VStack(spacing: 5) {
                Text("Premium Bricks")
                    .font(.title2.bold())
                    .foregroundStyle(Color.paywallTitle)
                    .accessibilityAddTraits(.isHeader)
                Text("A curated crate of LEGO pieces, delivered to your door every month.")
                    .font(.subheadline)
                    .lineSpacing(2)
                    .foregroundStyle(Color.paywallSecondary)
                    .frame(maxWidth: Layout.subtitleWidth)
            }
            .multilineTextAlignment(.center)
            .padding(.top, 3)
            .padding(.horizontal, PaywallLayout.contentInset)
            .frame(maxWidth: .infinity)
            .background(alignment: .top) {
                LinearGradient(colors: [.white, .paywallBackground], startPoint: .top, endPoint: .bottom)
                    .frame(height: Layout.fadeHeight)
            }
        }
    }

    private var artwork: some View {
        let viewport = Layout.viewport
        let frame = Layout.artwork
        return Color.white
            .aspectRatio(viewport.width / viewport.height, contentMode: .fit)
            .overlay {
                GeometryReader { geometry in
                    let scale = geometry.size.width / viewport.width
                    Image(.bricks)
                        .resizable()
                        .frame(width: frame.width * scale, height: frame.height * scale)
                        .offset(x: frame.minX * scale, y: frame.minY * scale)
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }
}

#Preview {
    PaywallHeaderView()
}
