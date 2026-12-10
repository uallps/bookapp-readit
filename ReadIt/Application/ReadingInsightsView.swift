#if Estadisticas && (RetoAnual || Categorias)
import Foundation
import SwiftUI

#if Estadisticas && RetoAnual
/// Composición a nivel de aplicación que reúne Reto anual (O6) y Estadísticas (F5) en una sola pantalla.
struct ReadingInsightsView: View {
    @Environment(AppConfig.self) private var config
    @Environment(StatsViewModel.self) private var statsVM
    @Environment(AnnualChallengeViewModel.self) private var challengeVM
#if Progreso
    @Environment(ProgressViewModel.self) private var progressVM
#endif
#if Categorias
    @Environment(CategoriesViewModel.self) private var categoriesVM
#endif

    private var subtitle: String {
        let count = statsVM.books.count
        let word = count == 1 ? "libro" : "libros"
        return "Objetivo \(challengeVM.challenge.year) · \(count) \(word) en tu biblioteca"
    }

    private var statsSummary: ReadingStatisticsSummary {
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
        let provider = config.storageType.makeProvider()

        CardPage("Reto y estadísticas", subtitle: subtitle) {
            AnnualChallengeView.sections(vm: challengeVM, provider: provider) {
                statsVM.refresh(using: provider)
            }
#if Categorias
            StatsDetailSections(summary: statsSummary, showPagesProgress: showPagesProgress) {
                CategoryStatsSection.view(
                    books: statsVM.books,
                    categoriesVM: categoriesVM,
                    isEnabled: config.enableCategories
                )
            }
#else
            StatsDetailSections(summary: statsSummary, showPagesProgress: showPagesProgress)
#endif
        }
        .appNavigationTitle("Reto y estadísticas")
        .onAppear {
            challengeVM.refreshBooks(using: provider)
            statsVM.refresh(using: provider)
        }
    }
}

#Preview("Reto y estadísticas") {
    let config = AppConfig(defaults: UserDefaults(suiteName: "ReadItPreview")!)
    let statsVM = StatsViewModel(config: config)
    let challengeVM = AnnualChallengeViewModel(config: config)
#if Progreso && Categorias
    ReadingInsightsView()
        .environment(config)
        .environment(statsVM)
        .environment(challengeVM)
        .environment(ProgressViewModel(config: config))
        .environment(CategoriesViewModel(config: config))
#elseif Progreso
    ReadingInsightsView()
        .environment(config)
        .environment(statsVM)
        .environment(challengeVM)
        .environment(ProgressViewModel(config: config))
#else
    ReadingInsightsView()
        .environment(config)
        .environment(statsVM)
        .environment(challengeVM)
#endif
}
#endif

#if Estadisticas && Categorias
/// Sección de desglose por categoría inyectada desde la capa de composición sin acoplar Estadísticas con Categorías.
enum CategoryStatsSection {
    private static let palette: [Color] = [
        .readItOrange, .readingBlue, .finishedGreen, .purple, .readItTerracotta, .readItGold
    ]

    @ViewBuilder
    static func view(books: [Book], categoriesVM: CategoriesViewModel, isEnabled: Bool) -> some View {
        if isEnabled {
            let counts = categoryCounts(in: books, categoriesVM: categoriesVM)
            if !counts.isEmpty {
                let maxCat = max(1, counts.map(\.count).max() ?? 1)
                CardSection("Libros por categoría") {
                    ForEach(Array(counts.prefix(6).enumerated()), id: \.element.name) { index, item in
                        HorizontalBarRow(
                            label: item.name,
                            count: item.count,
                            maxCount: maxCat,
                            color: palette[index % palette.count]
                        )
                    }
                }
            }
        }
    }

    private static func categoryCounts(
        in books: [Book],
        categoriesVM: CategoriesViewModel
    ) -> [(name: String, count: Int)] {
        var counts: [String: Int] = [:]
        for book in books {
            for category in categoriesVM.categories(for: book.id) {
                counts[category, default: 0] += 1
            }
        }
        return counts
            .map { (name: $0.key, count: $0.value) }
            .sorted { lhs, rhs in
                if lhs.count != rhs.count { return lhs.count > rhs.count }
                return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
    }
}
#endif
#endif
