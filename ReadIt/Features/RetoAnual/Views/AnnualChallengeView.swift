#if RetoAnual
import SwiftUI

struct AnnualChallengeView: View {
    @Environment(AppConfig.self) private var config
    @Environment(AnnualChallengeViewModel.self) private var challengeVM

    var body: some View {
        let vm = challengeVM
        let provider = config.storageType.makeProvider()

        CardPage("Reto anual", subtitle: "Objetivo de lectura \(vm.challenge.year)") {
            HStack(spacing: 12) {
                StatTile(
                    value: "\(vm.finishedBooksCount) / \(vm.challenge.targetBooks)",
                    label: "Libros terminados",
                    color: vm.isGoalReached ? .green : .bookAccent
                )
                StatTile(
                    value: vm.isGoalReached ? "¡Conseguido!" : "\(vm.remainingBooks)",
                    label: vm.isGoalReached ? "Reto completado" : "Libros que te faltan",
                    color: vm.isGoalReached ? .green : .orange
                )
            }

            CardSection("Progreso") {
                ProgressView(value: vm.progress)

                HStack {
                    Text("\(Int(vm.progress * 100))% completado")
                        .font(.subheadline)
                        .foregroundColor(vm.isGoalReached ? .green : .blue)
                        .bold()
                    Spacer()
                    if vm.isGoalReached {
                        Text("Reto conseguido")
                            .font(.subheadline)
                            .foregroundColor(.green)
                            .bold()
                    } else {
                        Text("Te faltan \(vm.remainingBooks) libros")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
            }

            CardSection("Configurar reto") {
                Stepper(
                    "Meta anual: \(vm.challenge.targetBooks) libros",
                    value: Binding(
                        get: { vm.challenge.targetBooks },
                        set: { vm.setTargetBooks($0) }
                    ),
                    in: 1...500
                )

                Stepper(
                    "Año del reto: \(vm.challenge.year)",
                    value: Binding(
                        get: { vm.challenge.year },
                        set: { vm.setYear($0) }
                    ),
                    in: 2020...2100
                )
            }

            Button("Actualizar progreso") {
                vm.refreshBooks(using: provider)
            }
        }
        .navigationTitle("Reto Anual")
        .onAppear {
            vm.refreshBooks(using: provider)
        }
    }
}
#endif
