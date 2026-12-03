#if RetoAnual
import SwiftUI

struct AnnualChallengeView: View {
    @Environment(AppConfig.self) private var config
    @Environment(AnnualChallengeViewModel.self) private var challengeVM

    var body: some View {
        let vm = challengeVM
        let provider = config.storageType.makeProvider()

        Form {
            Section(header: Text("Objetivo de lectura \(vm.challenge.year)")) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Libros terminados")
                            .font(.headline)
                        Spacer()
                        Text("\(vm.finishedBooksCount) / \(vm.challenge.targetBooks)")
                            .font(.title3)
                            .bold()
                    }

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
                .padding(.vertical, 4)
            }

            Section(header: Text("Configurar reto")) {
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

            Section {
                Button("Actualizar progreso") {
                    vm.refreshBooks(using: provider)
                }
            }
        }
#if os(macOS)
        // En Mac, el Form por defecto va en columnas y centrado; así se ve agrupado y a todo el ancho, como en iPhone y Linux.
        .formStyle(.grouped)
#endif
        .navigationTitle("Reto Anual")
        .onAppear {
            vm.refreshBooks(using: provider)
        }
    }
}
#endif
