import Foundation
import SwiftUI

/// Pantalla de carga inicial con el búho oficial de ReadIT pestañeando.
/// Pensada para completarse en ~1,9 s (y saltarse al pulsar) para no interferir con los tests ni capturas del CI.
struct SplashScreenView: View {
    enum OwlEyeState {
        case open
        case half
        case closed

        var packageResourceName: String {
            switch self {
            case .open: return "ReadItOwl"
            case .half: return "ReadItOwlHalf"
            case .closed: return "ReadItOwlClosed"
            }
        }

        var assetName: String {
            switch self {
            case .open: return "ReadItLogo"
            case .half: return "ReadItLogoHalf"
            case .closed: return "ReadItLogoClosed"
            }
        }
    }

    let onFinish: () -> Void

    @State private var eyeState: OwlEyeState = .open
    @State private var progress: Double = 0.14
    @State private var hasStarted = false
    @State private var hasFinished = false
#if os(macOS) || os(iOS)
    @State private var appeared = false
#endif

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(alignment: .center, spacing: 24) {
                owlBadge

                VStack(alignment: .center, spacing: 6) {
                    wordmark
                    Text("Tu biblioteca personal")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                VStack(alignment: .center, spacing: 8) {
                    BrandProgressBar(value: progress, color: .readItOrange, height: 7)
                        .frame(width: 260)
                    Text("Cargando tu biblioteca...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .center)

            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
#if os(macOS)
        .frame(minWidth: 820, minHeight: 560)
#endif
        .onTapGesture {
            finish()
        }
        .onAppear {
            startIfNeeded()
        }
    }

    private var owlSize: CGFloat {
#if os(iOS)
        240
#else
        300
#endif
    }

    @ViewBuilder
    private var owlBadge: some View {
        let size = owlSize
        let content = owlImage(size: size)
            .padding(14)
            .background(Color.readItOrange.opacity(0.14))
            .clipShape(RoundedRectangle(cornerRadius: size * 0.25))
#if os(macOS) || os(iOS)
        content
            .scaleEffect(appeared ? 1.0 : 0.92)
            .opacity(appeared ? 1.0 : 0.0)
#else
        content
#endif
    }

    @ViewBuilder
    private func owlImage(size: CGFloat) -> some View {
#if SWIFT_PACKAGE
        if let path = Bundle.module.path(forResource: eyeState.packageResourceName, ofType: "png") {
            Image(filePath: path)
                .resizable()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: size * 0.22))
        } else {
            ReadItOwlMark(size: size)
        }
#else
        Image(eyeState.assetName)
            .resizable()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22))
#endif
    }

    private var wordmark: some View {
        HStack(alignment: .top, spacing: 0) {
            Text("Read")
                .font(.system(size: 46, weight: .bold))
                .foregroundColor(.readItOrange)
            VStack(spacing: 2) {
                Text("IT")
                    .font(.system(size: 46, weight: .bold))
                    .foregroundColor(.readItTerracotta)
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.readItTerracotta)
                    .frame(width: 44, height: 5)
            }
        }
    }

    private func startIfNeeded() {
        guard !hasStarted else { return }
        hasStarted = true

#if os(macOS) || os(iOS)
        withAnimation(.easeOut(duration: 0.35)) {
            appeared = true
        }
#endif

        _Concurrency.Task {
            await runSplashSequence()
        }
    }

    private func runSplashSequence() async {
        guard await sleepMillis(220) else { return }
        progress = 0.32

        guard await sleepMillis(220) else { return }
        guard await blink(closeDurationMs: 140, halfDurationMs: 55) else { return }
        progress = 0.58

        guard await sleepMillis(260) else { return }
        progress = 0.76

        guard await sleepMillis(180) else { return }
        guard await blink(closeDurationMs: 130, halfDurationMs: 50) else { return }
        progress = 0.92

        guard await sleepMillis(220) else { return }
        progress = 1.0

        guard await sleepMillis(240) else { return }
        finish()
    }

    private func blink(closeDurationMs: UInt64, halfDurationMs: UInt64) async -> Bool {
        eyeState = .half
        guard await sleepMillis(halfDurationMs) else { return false }
        eyeState = .closed
        guard await sleepMillis(closeDurationMs) else { return false }
        eyeState = .half
        guard await sleepMillis(halfDurationMs) else { return false }
        eyeState = .open
        return true
    }

    private func sleepMillis(_ ms: UInt64) async -> Bool {
        try? await _Concurrency.Task.sleep(nanoseconds: ms * 1_000_000)
        return !hasFinished
    }

    private func finish() {
        guard !hasFinished else { return }
        hasFinished = true
        onFinish()
    }
}
