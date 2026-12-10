#if Estadisticas
import Foundation
import SwiftUI

/// Panel resumen de métricas y estadísticas de la biblioteca (F5).
struct StatsView<ExtraContent: View>: View {
    @ViewBuilder let extraContent: () -> ExtraContent

    @Environment(AppConfig.self) private var config
    @Environment(StatsViewModel.self) private var statsVM

#if Progreso
    @Environment(ProgressViewModel.self) private var progressVM
#endif

    init(@ViewBuilder extraContent: @escaping () -> ExtraContent) {
        self.extraContent = extraContent
    }

    private var summary: ReadingStatisticsSummary {
#if Progreso
        statsVM.buildSummary(books: statsVM.books, progresses: progressVM.progresses)
#else
        statsVM.buildSummary(books: statsVM.books)
#endif
    }

    private var showPagesProgress: Bool {
#if Progreso
        config.enableProgress
#else
        false
#endif
    }

    var body: some View {
        let vm = statsVM
        let provider = config.storageType.makeProvider()
        let current = summary
        let subtitle = current.totalBooks == 1
            ? "1 libro en tu biblioteca"
            : "\(current.totalBooks) libros en tu biblioteca"

        CardPage("Estadísticas", subtitle: subtitle) {
            heroSection(current: current) {
                vm.refresh(using: provider)
            }
            StatsDetailSections(summary: current, showPagesProgress: showPagesProgress) {
                extraContent()
            }
        }
        .appNavigationTitle("Estadísticas")
        .onAppear {
            vm.refresh(using: provider)
        }
    }

    @ViewBuilder
    private func heroSection(
        current: ReadingStatisticsSummary,
        onRefresh: @escaping () -> Void
    ) -> some View {
        let allFinished = current.totalBooks > 0 && current.finishedBooks == current.totalBooks
        let accentColor: Color = allFinished ? .finishedGreen : .readItOrange
        let word = current.totalBooks == 1 ? "libro" : "libros"

        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                HStack(spacing: 28) {
                    HeroMetric(
                        value: "\(current.finishedBooks) / \(current.totalBooks)",
                        label: "libros leídos",
                        color: .finishedGreen
                    )
                    HeroMetric(
                        value: "\(Int(current.completionPercentage * 100))%",
                        label: "completados",
                        color: .readItOrange
                    )
                }
                Spacer()
                Button(action: onRefresh) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Actualizar estadísticas")
            }

            BrandProgressBar(value: current.completionPercentage, color: .finishedGreen, height: 10)

            HStack {
                Text("Completados: \(current.finishedBooks) de \(current.totalBooks) \(word)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(Int(current.completionPercentage * 100))%")
                    .font(.subheadline)
                    .foregroundColor(.finishedGreen)
                    .bold()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .bookCard(accent: accentColor)
    }
}

extension StatsView where ExtraContent == EmptyView {
    init() {
        self.extraContent = { EmptyView() }
    }
}

/// Secciones de desglose de estadísticas sin estado reactivo para reutilizarlas en cualquier página.
struct StatsDetailSections<ExtraContent: View>: View {
    let summary: ReadingStatisticsSummary
    let showPagesProgress: Bool
    let extraContent: ExtraContent

    init(
        summary: ReadingStatisticsSummary,
        showPagesProgress: Bool = false,
        @ViewBuilder extraContent: () -> ExtraContent
    ) {
        self.summary = summary
        self.showPagesProgress = showPagesProgress
        self.extraContent = extraContent()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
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

            extraContent

#if Progreso
            if showPagesProgress {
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
                        StatTile(
                            value: "\(summary.trackedBooksCount)",
                            label: "Libros con progreso",
                            color: .readItOrange
                        )
                        StatTile(
                            value: "\(Int(summary.averageBookProgress * 100))%",
                            label: "Avance medio por libro",
                            color: .readingBlue
                        )
                    }
                }
            }
#endif
        }
    }
}

extension StatsDetailSections where ExtraContent == EmptyView {
    init(summary: ReadingStatisticsSummary, showPagesProgress: Bool = false) {
        self.summary = summary
        self.showPagesProgress = showPagesProgress
        self.extraContent = EmptyView()
    }
}

#Preview("Estadísticas") {
    let config = AppConfig(defaults: UserDefaults(suiteName: "ReadItPreview")!)
    let statsVM = StatsViewModel(config: config)
#if Progreso
    StatsView()
        .environment(config)
        .environment(statsVM)
        .environment(ProgressViewModel(config: config))
#else
    StatsView()
        .environment(config)
        .environment(statsVM)
#endif
}
#endif
