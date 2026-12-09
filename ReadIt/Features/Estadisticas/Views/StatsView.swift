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
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    HStack(spacing: 28) {
                        HeroMetric(
                            value: "\(summary.finishedBooks) / \(summary.totalBooks)",
                            label: "libros leídos",
                            color: .finishedGreen
                        )
                        HeroMetric(
                            value: "\(Int(summary.completionPercentage * 100))%",
                            label: "completados",
                            color: .readItOrange
                        )
                    }
                    Spacer()
                    Button {
                        vm.refresh(using: provider)
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Actualizar estadísticas")
                }

                BrandProgressBar(value: summary.completionPercentage, color: .finishedGreen, height: 10)

                HStack {
                    Text("Completados: \(summary.finishedBooks) de \(summary.totalBooks) libros")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(Int(summary.completionPercentage * 100))%")
                        .font(.subheadline)
                        .foregroundColor(.finishedGreen)
                        .bold()
                }
            }
            .bookCard(accent: .readItOrange)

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

            let maxStateCount = max(1, summary.totalBooks)
            CardSection("Libros por estado") {
                HorizontalBarRow(label: "Leídos", count: summary.finishedBooks, maxCount: maxStateCount, color: .finishedGreen)
                HorizontalBarRow(label: "Leyendo", count: summary.readingBooks, maxCount: maxStateCount, color: .readingBlue)
                HorizontalBarRow(label: "Pendientes", count: summary.pendingBooks, maxCount: maxStateCount, color: .gray)
            }

#if Progreso
            if config.enableProgress {
                CardSection("Progreso de páginas") {
                    BrandProgressBar(value: summary.pagesCompletionPercentage, color: .readingBlue, height: 8)

                    HStack {
                        Text("\(Int(summary.pagesCompletionPercentage * 100))% leído")
                            .font(.subheadline)
                            .foregroundColor(.readingBlue)
                            .bold()
                        Spacer()
                        Text("\(summary.totalPagesRead) de \(summary.totalPagesTracked) págs")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    HStack(spacing: 12) {
                        StatTile(value: "\(summary.trackedBooksCount)", label: "Libros con progreso", color: .readItOrange)
                        StatTile(value: "\(Int(summary.averageBookProgress * 100))%", label: "Avance medio por libro", color: .readingBlue)
                    }
                }
            }
#endif
        }
        .appNavigationTitle("Estadísticas")
        .onAppear {
            vm.refresh(using: provider)
        }
    }
}
#endif
