@MainActor
protocol PurchaseServicing {
    func purchase(_ plan: SubscriptionPlan) async throws
    func restore() async throws -> SubscriptionPlan
}

enum PurchaseError: Error {
    case noPurchases
}
