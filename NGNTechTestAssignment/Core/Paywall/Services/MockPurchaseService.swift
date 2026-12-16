@MainActor
final class MockPurchaseService: PurchaseServicing {
    private let latency: Duration
    private var purchasedPlan: SubscriptionPlan?

    init(latency: Duration = .seconds(1)) {
        self.latency = latency
    }

    func purchase(_ plan: SubscriptionPlan) async throws {
        try await Task.sleep(for: latency)
        purchasedPlan = plan
    }

    func restore() async throws -> SubscriptionPlan {
        try await Task.sleep(for: latency)
        guard let purchasedPlan else { throw PurchaseError.noPurchases }
        return purchasedPlan
    }
}
