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

        CardPage("Estadísticas", subtitle: summary.totalBooks == 1 ? "1 libro en tu biblioteca" : "\(summary.totalBooks) libros en tu biblioteca") {
            // Recuento por estado de lectura: una cifra grande por estado, con su color.
            HStack(spacing: 12) {
                StatTile(
                    value: "\(summary.finishedBooks)",
                    label: "Leídos · \(Int(summary.completionPercentage * 100))%",
                    color: ReadingState.finished.color
                )
                StatTile(
                    value: "\(summary.readingBooks)",
                    label: "Leyendo · \(Int(summary.readingPercentage * 100))%",
                    color: ReadingState.reading.color
                )
                StatTile(
                    value: "\(summary.pendingBooks)",
                    label: "Pendientes · \(Int(summary.pendingPercentage * 100))%",
                    color: ReadingState.pending.color
                )
            }

            CardSection("Libros completados") {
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

#if Progreso
            if config.enableProgress {
                CardSection("Progreso de páginas") {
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

                    HStack(spacing: 12) {
                        StatTile(value: "\(summary.trackedBooksCount)", label: "Libros con progreso registrado")
                        StatTile(value: "\(Int(summary.averageBookProgress * 100))%", label: "Avance medio por libro")
                    }
                }
            }
#endif

            Button("Actualizar estadísticas") {
                vm.refresh(using: provider)
            }
        }
        .navigationTitle("Estadísticas")
        .onAppear {
            vm.refresh(using: provider)
        }
    }
}
#endif
