#if Temporizador
import SwiftUI

struct ReadingTimerView: View {
    @Environment(ReadingTimerViewModel.self) private var timerVM

    var body: some View {
        let canReset = timerVM.elapsedSeconds > 0 || timerVM.isRunning
        let canSave = timerVM.elapsedSeconds > 0

        CardPage("Temporizador", subtitle: "Mide cuánto tiempo lees") {
            CardSection("Sesión de lectura") {
                VStack(spacing: 16) {
                    Text(timerVM.formattedElapsed)
                        .font(.largeTitle)
                        .bold()

                    HStack(spacing: 12) {
                        Button {
                            timerVM.toggle()
                        } label: {
                            timerButtonLabel(
                                timerVM.isRunning ? "Pausar" : "Iniciar",
                                background: timerVM.isRunning ? .readingBlue : .bookAccent,
                                foreground: .white
                            )
                        }
                        .buttonStyle(.plain)

                        Button {
                            guard canReset else { return }
                            timerVM.reset()
                        } label: {
                            timerButtonLabel(
                                "Reiniciar",
                                background: Color.secondary.opacity(canReset ? 0.22 : 0.10),
                                foreground: canReset ? nil : .secondary
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(!canReset)

                        Button {
                            guard canSave else { return }
                            timerVM.saveSession()
                        } label: {
                            timerButtonLabel(
                                "Guardar sesión",
                                background: Color.secondary.opacity(canSave ? 0.22 : 0.10),
                                foreground: canSave ? nil : .secondary
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(!canSave)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }

            StatTile(value: timerVM.formattedTotal, label: "Tiempo total registrado", color: .finishedGreen)
        }
        .appNavigationTitle("Temporizador")
    }

    private func timerButtonLabel(_ title: String, background: Color, foreground: Color?) -> some View {
        Text(title)
            .bold()
            .optionalForegroundColor(foreground)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
#endif