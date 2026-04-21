import AudioToolbox
import SwiftUI

enum NestButtonSound {
    static func playTap() {
        AudioServicesPlaySystemSound(1104)
    }
}


struct NestPlainButtonStyle: PrimitiveButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button(role: configuration.role, action: {
            NestButtonSound.playTap()
            configuration.trigger()
        }) {
            configuration.label
        }
        .buttonStyle(NestPlainButtonPressOpacityStyle())
    }
}

private struct NestPlainButtonPressOpacityStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}
