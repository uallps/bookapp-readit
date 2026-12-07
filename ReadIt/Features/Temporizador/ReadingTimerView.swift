#if Temporizador
import SwiftUI

struct ReadingTimerView: View {
    @Environment(ReadingTimerViewModel.self) private var timerVM

    var body: some View {
        CardPage("Temporizador", subtitle: "Mide cuánto tiempo lees") {
            CardSection("Sesión de lectura") {
                VStack(spacing: 16) {
                    Text(timerVM.formattedElapsed)
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(timerVM.isRunning ? .bookAccent : .primary)

                    HStack(spacing: 16) {
                        Button(timerVM.isRunning ? "Pausar" : "Iniciar") {
                            timerVM.toggle()
                        }
                        .buttonStyle(.borderedProminent)

                        Button("Reiniciar") {
                            timerVM.reset()
                        }
                        .buttonStyle(.bordered)
                        .disabled(timerVM.elapsedSeconds == 0 && !timerVM.isRunning)

                        Button("Guardar sesión") {
                            timerVM.saveSession()
                        }
                        .buttonStyle(.bordered)
                        .disabled(timerVM.elapsedSeconds == 0)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }

            StatTile(value: timerVM.formattedTotal, label: "Tiempo total registrado", color: .green)
        }
        .navigationTitle("Temporizador")
    }
}
#endif