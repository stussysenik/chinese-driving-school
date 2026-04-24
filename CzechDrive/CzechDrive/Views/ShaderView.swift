import SwiftUI

// MARK: - Redwood Shader Background
struct ShaderBackground: View {
    let startDate = Date()
    
    var body: some View {
        TimelineView(.animation(minimumInterval: 0.05, paused: false)) { context in
            let elapsed = context.date.timeIntervalSince(startDate)
            Rectangle()
                .visualEffect { content, proxy in
                    content.colorEffect(
                        ShaderLibrary.waveGradient(
                            .float2(proxy.size),
                            .float(elapsed)
                        )
                    )
                }
                .ignoresSafeArea()
                .opacity(0.12)
        }
    }
}

// MARK: - Redwood Grain Background (Paper texture)
struct GrainBackground: View {
    let startDate = Date()
    
    var body: some View {
        TimelineView(.animation(minimumInterval: 0.1, paused: false)) { context in
            let elapsed = context.date.timeIntervalSince(startDate)
            Rectangle()
                .visualEffect { content, proxy in
                    content.colorEffect(
                        ShaderLibrary.grainTexture(
                            .float(elapsed * 0.1)
                        )
                    )
                }
                .ignoresSafeArea()
        }
    }
}

// MARK: - Accent Glow (Behind active cards/buttons)
struct AccentGlow: View {
    let startDate = Date()
    
    var body: some View {
        TimelineView(.animation(minimumInterval: 0.05, paused: false)) { context in
            let elapsed = context.date.timeIntervalSince(startDate)
            GeometryReader { proxy in
                let centerX = Float(proxy.size.width / 2)
                let centerY = Float(proxy.size.height / 2)
                Rectangle()
                    .visualEffect { content, _ in
                        content.colorEffect(
                            ShaderLibrary.accentGlow(
                                .float2(centerX, centerY),
                                .float(elapsed)
                            )
                        )
                    }
            }
            .ignoresSafeArea()
        }
    }
}

// MARK: - Pulse Feedback (Redwood accent)
struct PulseFeedback: ViewModifier {
    let active: Bool
    @State private var scale = 1.0
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .onChange(of: active) {
                if active {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.4)) {
                        scale = 1.05
                    }
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.4).delay(0.1)) {
                        scale = 1.0
                    }
                }
            }
    }
}

// MARK: - Correct Flash (Green + subtle accent)
struct CorrectFlash: ViewModifier {
    let trigger: Bool
    @State private var opacity = 0.0
    
    func body(content: Content) -> some View {
        content
            .overlay {
                TimelineView(.animation(minimumInterval: 0.016, paused: false)) { _ in
                    Rectangle()
                        .visualEffect { content, _ in
                            content.colorEffect(
                                ShaderLibrary.correctFlash(
                                    .float(trigger ? 1.0 : 0.0)
                                )
                            )
                        }
                        .ignoresSafeArea()
                        .opacity(opacity)
                }
            }
            .onChange(of: trigger) {
                if trigger {
                    withAnimation(.easeOut(duration: 0.15)) {
                        opacity = 1.0
                    }
                    withAnimation(.easeIn(duration: 0.3).delay(0.15)) {
                        opacity = 0
                    }
                }
            }
    }
}

// MARK: - Incorrect Flash (Redwood red)
struct IncorrectFlash: ViewModifier {
    let trigger: Bool
    @State private var opacity = 0.0
    
    func body(content: Content) -> some View {
        content
            .overlay {
                TimelineView(.animation(minimumInterval: 0.016, paused: false)) { _ in
                    Rectangle()
                        .visualEffect { content, _ in
                            content.colorEffect(
                                ShaderLibrary.incorrectShake(
                                    .float(trigger ? 1.0 : 0.0)
                                )
                            )
                        }
                        .ignoresSafeArea()
                        .opacity(opacity)
                }
            }
            .onChange(of: trigger) {
                if trigger {
                    withAnimation(.easeOut(duration: 0.1)) {
                        opacity = 1.0
                    }
                    withAnimation(.easeIn(duration: 0.2).delay(0.1)) {
                        opacity = 0
                    }
                }
            }
    }
}

// MARK: - Progress Ripple (For progress bars)
struct ProgressRippleShader: View {
    let progress: Double
    let startDate = Date()
    
    var body: some View {
        TimelineView(.animation(minimumInterval: 0.05, paused: false)) { context in
            let elapsed = context.date.timeIntervalSince(startDate)
            GeometryReader { proxy in
                let width = Float(proxy.size.width)
                let height = Float(proxy.size.height)
                Rectangle()
                    .visualEffect { content, _ in
                        content.colorEffect(
                            ShaderLibrary.progressRipple(
                                .float2(width, height),
                                .float(progress),
                                .float(elapsed)
                            )
                        )
                    }
            }
        }
    }
}

// MARK: - View Extensions
extension View {
    func pulseFeedback(active: Bool) -> some View {
        modifier(PulseFeedback(active: active))
    }
    
    func correctFlash(trigger: Bool) -> some View {
        modifier(CorrectFlash(trigger: trigger))
    }
    
    func incorrectFlash(trigger: Bool) -> some View {
        modifier(IncorrectFlash(trigger: trigger))
    }
}
