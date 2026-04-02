import SwiftUI

@main
struct HomeHubApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
        }
    }
}

// MARK: - Root View (replaces App.tsx MainApp)

struct RootView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        ZStack {
            if let user = appState.currentUser {
                MainTabView(user: user)
                    .transition(.opacity)
            } else {
                LoginView()
                    .transition(.opacity)
            }

            // Global toast overlay
            if let message = appState.toastMessage {
                VStack {
                    ToastBanner(message: message)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    Spacer()
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: appState.toastMessage)
                .zIndex(100)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: appState.currentUser?.id)
    }
}

// MARK: - Main Tab View (replaces BottomNav + tab routing)

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    let user: User
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                HomeView()
                    .tag(0)
                TasksView()
                    .tag(1)
                LeaderboardView()
                    .tag(2)
                ProfileView()
                    .tag(3)
            }
            .tabViewStyle(.automatic)

            // Custom bottom bar
            CustomTabBar(selectedTab: $selectedTab, role: user.role)
        }
        .sheet(isPresented: $appState.isAddingTask) {
            AddTaskView()
                .environmentObject(appState)
        }
    }
}

// MARK: - Custom Tab Bar

struct CustomTabBar: View {
    @Binding var selectedTab: Int
    let role: Role
    @EnvironmentObject var appState: AppState

    private let tabs: [(icon: String, selectedIcon: String, label: String)] = [
        ("house",           "house.fill",              "Home"),
        ("checklist",       "checklist",               "Tasks"),
        ("trophy",          "trophy.fill",             "Board"),
        ("person",          "person.fill",             "Profile"),
    ]

    var body: some View {
        ZStack {
            // Tab bar background
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.08), radius: 12, y: -4)
                .frame(height: 72)

            HStack {
                ForEach(0..<tabs.count, id: \.self) { index in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = index
                        }
                    } label: {
                        VStack(spacing: 4) {
                            ZStack {
                                if selectedTab == index {
                                    Capsule()
                                        .fill(Color.indigo.opacity(0.15))
                                        .frame(width: 48, height: 28)
                                        .matchedGeometryEffect(id: "tabIndicator", in: tabNamespace)
                                }
                                Image(systemName: selectedTab == index ? tabs[index].selectedIcon : tabs[index].icon)
                                    .font(.system(size: 18, weight: selectedTab == index ? .bold : .regular))
                                    .foregroundStyle(selectedTab == index ? .indigo : .secondary)
                            }
                            Text(tabs[index].label)
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(selectedTab == index ? .primary : .secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8)

            // FAB for parents
            if role == .parent {
                VStack {
                    Button {
                        appState.isAddingTask = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 52, height: 52)
                            .background(
                                Circle()
                                    .fill(.primary)
                                    .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                            )
                    }
                    .offset(y: -28)
                    Spacer()
                }
            }
        }
        .frame(height: 72)
    }

    @Namespace private var tabNamespace
}

// MARK: - Toast Banner

struct ToastBanner: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(.ultraThinMaterial)
                    .shadow(color: .black.opacity(0.1), radius: 8, y: 4)
            )
            .padding(.top, 8)
    }
}
