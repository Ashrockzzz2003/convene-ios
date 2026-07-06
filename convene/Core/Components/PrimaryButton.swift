//
//  PrimaryButton.swift
//  convene
//
//  The app's main filled call-to-action button: optional icon, a subtle gloss,
//  a colored glow, a press animation, and a built-in loading state.
//

import SwiftUI

struct PrimaryButton: View {
    enum IconEdge {
        case leading
        case trailing
    }

    let title: String
    var systemImage: String? = nil
    var iconEdge: IconEdge = .leading
    var isLoading: Bool = false
    var isEnabled: Bool = true
    let action: () -> Void

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Theme.Radius.pill, style: .continuous)
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                label
                    .opacity(isLoading ? 0 : 1)

                if isLoading {
                    ProgressView()
                        .tint(Color.conveneOnAccent)
                }
            }
            .font(.body.weight(.medium))
            .foregroundStyle(Color.conveneOnAccent)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.controlHeight)
            .background { background }
            .clipShape(shape)
            .shadow(
                color: Theme.Shadow.buttonColor.opacity(isEnabled ? 1 : 0),
                radius: Theme.Shadow.buttonRadius,
                x: 0,
                y: Theme.Shadow.buttonY
            )
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(!isEnabled || isLoading)
        .animation(.easeInOut(duration: 0.18), value: isEnabled)
        .animation(.easeInOut(duration: 0.18), value: isLoading)
    }

    @ViewBuilder private var label: some View {
        HStack(spacing: Theme.Spacing.sm) {
            if let systemImage, iconEdge == .leading {
                Image(systemName: systemImage)
            }
            Text(title)
            if let systemImage, iconEdge == .trailing {
                Image(systemName: systemImage)
            }
        }
    }

    @ViewBuilder private var background: some View {
        shape.fill(Color.conveneAccent.opacity(isEnabled ? 1 : 0.45))
    }
}

/// Gives buttons a tactile press: a slight scale-down and dim.
struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

#Preview {
    VStack(spacing: 16) {
        PrimaryButton(title: "Sign In", systemImage: "arrow.right", iconEdge: .trailing) {}
        PrimaryButton(title: "Send Reset Link", systemImage: "paperplane.fill") {}
        PrimaryButton(title: "Sign In", systemImage: "arrow.right", isEnabled: false) {}
        PrimaryButton(title: "Sign In", isLoading: true) {}
    }
    .padding()
}
