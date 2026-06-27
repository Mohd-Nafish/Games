import SwiftUI

struct GameQuitToolbarModifier: ViewModifier {
    let isVisible: Bool
    let requiresConfirmation: Bool
    @Binding var showQuitAlert: Bool
    let onQuit: () -> Void

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden(true)
            .toolbar {
                if isVisible {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            if requiresConfirmation {
                                showQuitAlert = true
                            } else {
                                onQuit()
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                Text("Arcade")
                            }
                        }
                        .foregroundStyle(.white.opacity(0.8))
                    }
                }
            }
            .alert("Leave Game?", isPresented: $showQuitAlert) {
                Button("Keep Playing", role: .cancel) {}
                Button("Quit to Arcade", role: .destructive, action: onQuit)
            } message: {
                Text("Your current progress will be lost.")
            }
    }
}

extension View {
    func gameQuitToolbar(
        isVisible: Bool,
        requiresConfirmation: Bool,
        showQuitAlert: Binding<Bool>,
        onQuit: @escaping () -> Void
    ) -> some View {
        modifier(
            GameQuitToolbarModifier(
                isVisible: isVisible,
                requiresConfirmation: requiresConfirmation,
                showQuitAlert: showQuitAlert,
                onQuit: onQuit
            )
        )
    }
}
