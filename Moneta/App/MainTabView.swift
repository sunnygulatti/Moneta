import SwiftUI

/// Top-level tab destinations in Moneta.
enum AppTab: Hashable {
    case dashboard
    case transactions
    case budgets
    case analytics
    case settings
}

/// Root TabView coordinating navigation and transient feedback banners.
struct MainTabView: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedTab: AppTab = .dashboard

    var body: some View {
        ZStack(alignment: .top) {
            TabView(selection: $selectedTab) {
                DashboardView(selectedTab: $selectedTab)
                    .tabItem {
                        Label("Dashboard", systemImage: "square.grid.2x2.fill")
                    }
                    .tag(AppTab.dashboard)

                TransactionsView()
                    .tabItem {
                        Label("Transactions", systemImage: "arrow.left.arrow.right")
                    }
                    .tag(AppTab.transactions)

                BudgetsView()
                    .tabItem {
                        Label("Budgets", systemImage: "chart.bar.fill")
                    }
                    .tag(AppTab.budgets)

                AnalyticsView()
                    .tabItem {
                        Label("Analytics", systemImage: "chart.pie.fill")
                    }
                    .tag(AppTab.analytics)

                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "gearshape.fill")
                    }
                    .tag(AppTab.settings)
            }
            .tint(MonetaTheme.Colors.accent)

            if let banner = store.bannerMessage {
                ToastBannerView(message: banner) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        store.dismissBanner()
                    }
                }
                .padding(.top, 8)
                .transition(.move(edge: .top).combined(with: .opacity))
                .task(id: banner.id) {
                    try? await Task.sleep(nanoseconds: 2_600_000_000)
                    withAnimation(.easeInOut(duration: 0.2)) {
                        store.dismissBanner()
                    }
                }
            }
        }
        .animation(.spring(response: 0.32, dampingFraction: 0.85), value: store.bannerMessage)
    }
}
