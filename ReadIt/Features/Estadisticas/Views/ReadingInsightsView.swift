#if Estadisticas || RetoAnual
import Foundation
import SwiftUI

/// Pantalla unificada de Reto anual (O6) y Estadísticas (F5), estilo Prototipo 2 ReadIT.
/// Funciona con cualquiera de las dos características activas o con ambas a la vez.
struct ReadingInsightsView: View {
    @Environment(AppConfig.self) private var config

#if Estadisticas
    @Environment(StatsViewModel.self) private var statsVM
#endif
#if RetoAnual
    @Environment(AnnualChallengeViewModel.self) private var challengeVM
#endif
#if Progreso
    @Environment(ProgressViewModel.self) private var progressVM
#endif
#if Categorias
    @Environment(CategoriesViewModel.self) private var categoriesVM
#endif

    private var showStats: Bool {
#if Estadisticas
        config.enableStats
#else
        false
#endif
    }

    private var showChallenge: Bool {
#if RetoAnual
        config.enableAnnualChallenge
#else
        false
#endif
    }

    private var pageTitle: String {
        if showStats && showChallenge { return "Reto y estadísticas" }
        if showStats { return "Estadísticas" }
        return "Reto anual"
    }

    private var totalBooksCount: Int {
#if Estadisticas
        if showStats { return statsVM.books.count }
#endif
#if RetoAnual
        if showChallenge { return challengeVM.books.count }
#endif
        return 0
    }

    private var pageSubtitle: String {
#if RetoAnual
        if showChallenge {
            let word = totalBooksCount == 1 ? "libro" : "libros"
            return "Objetivo \(challengeVM.challenge.year) · \(totalBooksCount) \(word) en tu biblioteca"
        }
#endif
        let word = totalBooksCount == 1 ? "libro" : "libros"
        return "\(totalBooksCount) \(word) en tu biblioteca"
    }

#if Estadisticas
    private var summary: ReadingStatisticsSummary {
#if Progreso
        statsVM.buildSummary(books: statsVM.books, progresses: progressVM.progresses)
#else
        statsVM.buildSummary(books: statsVM.books)
#endif
    }
#endif

    var body: some View {
        let provider = config.storageType.makeProvider()

        CardPage(pageTitle, subtitle: pageSubtitle) {
            heroSection(provider: provider)

#if Estadisticas
            if showStats {
                statsDetailSections
            }
#endif

#if RetoAnual
            if showChallenge {
                challengeConfigSection
            }
#endif
        }
        .appNavigationTitle(pageTitle)
        .onAppear {
            refreshAll(using: provider)
        }
    }

    // MARK: - Tarjeta Hero

    @ViewBuilder
    private func heroSection(provider: StorageProvider) -> some View {
        let progressValue = heroProgressValue
        let accentColor = heroAccentColor
        let barColor = heroBarColor

        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                HStack(spacing: 28) {
                    heroPrimaryMetric
                    heroSecondaryMetric
                }

                Spacer()

                Button {
                    refreshAll(using: provider)
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Actualizar datos")
            }

            BrandProgressBar(value: progressValue, color: barColor, height: 10)

            HStack {
                heroFooterText
                Spacer()
                Text("\(Int(progressValue * 100))%")
                    .font(.subheadline)
                    .bold()
                    .foregroundColor(barColor)
            }
        }
        .bookCard(accent: accentColor)
    }

    private var heroProgressValue: Double {
#if RetoAnual
        if showChallenge {
            return challengeVM.progress
        }
#endif
#if Estadisticas
        if showStats {
            return summary.completionPercentage
        }
#endif
        return 0
    }

    private var heroAccentColor: Color {
#if RetoAnual
        if showChallenge {
            return challengeVM.isGoalReached ? .finishedGreen : .readItOrange
        }
#endif
#if Estadisticas
        if showStats && summary.totalBooks > 0 && summary.finishedBooks == summary.totalBooks {
            return .finishedGreen
        }
#endif
        return .readItOrange
    }

    private var heroBarColor: Color {
#if RetoAnual
        if showChallenge {
            return challengeVM.isGoalReached ? .finishedGreen : .readItOrange
        }
#endif
        return .finishedGreen
    }

    @ViewBuilder
    private var heroPrimaryMetric: some View {
#if RetoAnual
        if showChallenge {
            HeroMetric(
                value: "\(challengeVM.finishedBooksCount) / \(challengeVM.challenge.targetBooks)",
                label: "reto anual \(challengeVM.challenge.year)",
                color: challengeVM.isGoalReached ? .finishedGreen : .readItOrange
            )
        } else {
            statsOnlyPrimaryMetric
        }
#else
        statsOnlyPrimaryMetric
#endif
    }

    @ViewBuilder
    private var statsOnlyPrimaryMetric: some View {
#if Estadisticas
        if showStats {
            HeroMetric(
                value: "\(summary.finishedBooks) / \(summary.totalBooks)",
                label: "libros leídos",
                color: .finishedGreen
            )
        }
#endif
    }

    @ViewBuilder
    private var heroSecondaryMetric: some View {
#if Estadisticas && RetoAnual
        if showStats && showChallenge {
            HeroMetric(
                value: "\(Int(summary.completionPercentage * 100))%",
                label: "completados",
                color: .finishedGreen
            )
        } else if showChallenge {
            HeroMetric(
                value: "\(Int(challengeVM.progress * 100))%",
                label: challengeVM.isGoalReached ? "objetivo cumplido" : "progreso del reto",
                color: challengeVM.isGoalReached ? .finishedGreen : .readingBlue
            )
        } else if showStats {
            HeroMetric(
                value: "\(Int(summary.completionPercentage * 100))%",
                label: "completados",
                color: .readItOrange
            )
        }
#elseif RetoAnual
        if showChallenge {
            HeroMetric(
                value: "\(Int(challengeVM.progress * 100))%",
                label: challengeVM.isGoalReached ? "objetivo cumplido" : "progreso del reto",
                color: challengeVM.isGoalReached ? .finishedGreen : .readingBlue
            )
        }
#elseif Estadisticas
        if showStats {
            HeroMetric(
                value: "\(Int(summary.completionPercentage * 100))%",
                label: "completados",
                color: .readItOrange
            )
        }
#endif
    }

    @ViewBuilder
    private var heroFooterText: some View {
#if RetoAnual
        if showChallenge {
            if challengeVM.isGoalReached {
                Text("¡Reto anual conseguido!")
                    .font(.subheadline)
                    .foregroundColor(.finishedGreen)
                    .bold()
            } else {
                let word = challengeVM.remainingBooks == 1 ? "libro" : "libros"
                Text("Te faltan \(challengeVM.remainingBooks) \(word) para tu meta")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        } else {
            statsOnlyFooterText
        }
#else
        statsOnlyFooterText
#endif
    }

    @ViewBuilder
    private var statsOnlyFooterText: some View {
#if Estadisticas
        if showStats {
            let word = summary.totalBooks == 1 ? "libro" : "libros"
            Text("Completados: \(summary.finishedBooks) de \(summary.totalBooks) \(word)")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
#endif
    }

    // MARK: - Secciones de Estadísticas

#if Estadisticas
    @ViewBuilder
    private var statsDetailSections: some View {
        let current = summary

        HStack(spacing: 12) {
            StatTile(
                value: "\(current.finishedBooks)",
                label: "Leídos · \(Int(current.completionPercentage * 100))%",
                color: ReadingState.finished.color
            )
            StatTile(
                value: "\(current.readingBooks)",
                label: "Leyendo · \(Int(current.readingPercentage * 100))%",
                color: ReadingState.reading.color
            )
            StatTile(
                value: "\(current.pendingBooks)",
                label: "Pendientes · \(Int(current.pendingPercentage * 100))%",
                color: ReadingState.pending.color
            )
        }

        let maxStateCount = max(1, current.totalBooks)
        CardSection("Libros por estado") {
            HorizontalBarRow(label: "Leídos", count: current.finishedBooks, maxCount: maxStateCount, color: .finishedGreen)
            HorizontalBarRow(label: "Leyendo", count: current.readingBooks, maxCount: maxStateCount, color: .readingBlue)
            HorizontalBarRow(label: "Pendientes", count: current.pendingBooks, maxCount: maxStateCount, color: .gray)
        }

#if Categorias
        if config.enableCategories {
            let counts = categoryCounts(in: statsVM.books)
            if !counts.isEmpty {
                let maxCat = max(1, counts.map(\.count).max() ?? 1)
                let palette: [Color] = [.readItOrange, .readingBlue, .finishedGreen, .purple, .readItTerracotta, .readItGold]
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
#endif

#if Progreso
        if config.enableProgress {
            CardSection("Progreso de páginas") {
                BrandProgressBar(value: current.pagesCompletionPercentage, color: .readingBlue, height: 8)

                HStack {
                    Text("\(Int(current.pagesCompletionPercentage * 100))% leído")
                        .font(.subheadline)
                        .foregroundColor(.readingBlue)
                        .bold()
                    Spacer()
                    Text("\(current.totalPagesRead) de \(current.totalPagesTracked) págs")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                HStack(spacing: 12) {
                    StatTile(
                        value: "\(current.trackedBooksCount)",
                        label: "Libros con progreso",
                        color: .readItOrange
                    )
                    StatTile(
                        value: "\(Int(current.averageBookProgress * 100))%",
                        label: "Avance medio por libro",
                        color: .readingBlue
                    )
                }
            }
        }
#endif
    }

#if Categorias
    private func categoryCounts(in books: [Book]) -> [(name: String, count: Int)] {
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
#endif
#endif

    // MARK: - Configuración del Reto

#if RetoAnual
    @ViewBuilder
    private var challengeConfigSection: some View {
        let vm = challengeVM

        CardSection("Configurar reto") {
            challengeStepperRow(
                title: "Meta anual",
                valueText: "\(vm.challenge.targetBooks) libros",
                canDecrease: vm.challenge.targetBooks > 1,
                canIncrease: vm.challenge.targetBooks < 500,
                decreaseLabel: "Reducir meta anual",
                increaseLabel: "Aumentar meta anual",
                onDecrease: { vm.setTargetBooks(vm.challenge.targetBooks - 1) },
                onIncrease: { vm.setTargetBooks(vm.challenge.targetBooks + 1) }
            )

            challengeStepperRow(
                title: "Año del reto",
                valueText: "\(vm.challenge.year)",
                canDecrease: vm.challenge.year > 2020,
                canIncrease: vm.challenge.year < 2100,
                decreaseLabel: "Reducir año del reto",
                increaseLabel: "Aumentar año del reto",
                onDecrease: { vm.setYear(vm.challenge.year - 1) },
                onIncrease: { vm.setYear(vm.challenge.year + 1) }
            )
        }
    }

    private func challengeStepperRow(
        title: String,
        valueText: String,
        canDecrease: Bool,
        canIncrease: Bool,
        decreaseLabel: String,
        increaseLabel: String,
        onDecrease: @escaping () -> Void,
        onIncrease: @escaping () -> Void
    ) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
            Spacer()
            HStack(spacing: 12) {
                Button(action: onDecrease) {
                    Image(systemName: "minus.circle")
                        .foregroundColor(canDecrease ? .readItOrange : .secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(decreaseLabel)

                Text(valueText)
                    .font(.subheadline)
                    .bold()
                    .frame(minWidth: 72)

                Button(action: onIncrease) {
                    Image(systemName: "plus.circle")
                        .foregroundColor(canIncrease ? .readItOrange : .secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(increaseLabel)
            }
        }
    }
#endif

    private func refreshAll(using provider: StorageProvider) {
#if Estadisticas
        statsVM.refresh(using: provider)
#endif
#if RetoAnual
        challengeVM.refreshBooks(using: provider)
#endif
    }
}
#endif
