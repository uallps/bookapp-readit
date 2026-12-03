#if Estadisticas
import SwiftUI

/// Panel resumen de métricas y estadísticas de la biblioteca (F5).
struct StatsView: View {
    @Environment(AppConfig.self) private var config
    @Environment(StatsViewModel.self) private var statsVM

#if Progreso
    @Environment(ProgressViewModel.self) private var progressVM
#endif

    private var summary: ReadingStatisticsSummary {
#if Progreso
        statsVM.buildSummary(books: statsVM.books, progresses: progressVM.progresses)
#else
        statsVM.buildSummary(books: statsVM.books)
#endif
    }

    var body: some View {
        let vm = statsVM
        let provider = config.storageType.makeProvider()

        Form {
            Section(header: Text("Resumen general")) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Total de libros en biblioteca")
                            .font(.headline)
                        Spacer()
                        Text("\(summary.totalBooks)")
                            .font(.title3)
                            .bold()
                    }

                    ProgressView(value: summary.completionPercentage)

                    HStack {
                        Text("Completados: \(Int(summary.completionPercentage * 100))%")
                            .font(.subheadline)
                            .foregroundColor(.green)
                            .bold()
                        Spacer()
                        Text("\(summary.finishedBooks) de \(summary.totalBooks) libros")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }

            Section(header: Text("Recuento por estado de lectura")) {
                stateStatRow(
                    state: .finished,
                    count: summary.finishedBooks,
                    percentage: summary.completionPercentage,
                    color: .green
                )

                stateStatRow(
                    state: .reading,
                    count: summary.readingBooks,
                    percentage: summary.readingPercentage,
                    color: .blue
                )

                stateStatRow(
                    state: .pending,
                    count: summary.pendingBooks,
                    percentage: summary.pendingPercentage,
                    color: .gray
                )
            }

#if Progreso
            if config.enableProgress {
                Section(header: Text("Progreso de páginas (F1)")) {
                    VStack(alignment: .leading, spacing: 12) {
                        ProgressView(value: summary.pagesCompletionPercentage)

                        HStack {
                            Text("\(Int(summary.pagesCompletionPercentage * 100))% leído")
                                .font(.subheadline)
                                .foregroundColor(.blue)
                                .bold()
                            Spacer()
                            Text("\(summary.totalPagesRead) de \(summary.totalPagesTracked) págs")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        Divider()
                            .padding(.vertical, 4)

                        HStack {
                            Text("Libros con progreso registrado")
                                .font(.subheadline)
                            Spacer()
                            Text("\(summary.trackedBooksCount)")
                                .font(.subheadline)
                                .bold()
                        }

                        HStack {
                            Text("Avance medio por libro")
                                .font(.subheadline)
                            Spacer()
                            Text("\(Int(summary.averageBookProgress * 100))%")
                                .font(.subheadline)
                                .bold()
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
#endif

            Section {
                Button("Actualizar estadísticas") {
                    vm.refresh(using: provider)
                }
            }
        }
#if os(macOS)
        // En Mac, el Form por defecto va en columnas y centrado; así se ve agrupado y a todo el ancho, como en iPhone y Linux.
        .formStyle(.grouped)
#endif
        .navigationTitle("Estadísticas")
        .onAppear {
            vm.refresh(using: provider)
        }
    }

    private func stateStatRow(
        state: ReadingState,
        count: Int,
        percentage: Double,
        color: Color
    ) -> some View {
        HStack(spacing: 12) {
            Text(state.rawValue)
                .font(.subheadline)
                .bold()
                .foregroundColor(color)

            Spacer()

            Text("\(count) libros")
                .font(.subheadline)
                .bold()

            Text("(\(Int(percentage * 100))%)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 2)
    }
}
#endif
