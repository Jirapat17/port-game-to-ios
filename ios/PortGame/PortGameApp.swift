import SwiftUI

@main
struct PortGameApp: App {
    var body: some Scene {
        WindowGroup {
            GameHostView()
                .preferredColorScheme(.dark)
        }
    }
}

struct GameHostView: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            MetalGameView()
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 8) {
                Text("PORT GAME TO iOS")
                    .font(.headline.weight(.bold))
                Text("Native Metal host • Offline-first")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Label("Network not required by host", systemImage: "wifi.slash")
                    .font(.caption2)
                    .foregroundStyle(.green)
            }
            .padding(16)
            .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 12))
            .padding()
        }
    }
}
