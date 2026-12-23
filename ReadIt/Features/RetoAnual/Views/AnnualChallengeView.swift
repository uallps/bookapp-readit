#if RetoAnual
import Foundation
import SwiftUI

/// Pantalla y secciones reutilizables del reto anual de lectura (O6).
struct AnnualChallengeView: View {
    @Environment(AppConfig.self) private var config
    @Environment(AnnualChallengeViewModel.self) private var challengeVM

    var body: some View {
        let vm = challengeVM
        let provider = config.storageType.makeProvider()

        CardPage("Reto anual", subtitle: "Objetivo de lectura \(vm.challenge.year)") {
            Self.sections(vm: vm, provider: provider)
        }
        .appNavigationTitle("Reto Anual")
        .onAppear {
            vm.refreshBooks(using: provider)
        }
    }

    @ViewBuilder
    static func sections(
        vm: AnnualChallengeViewModel,
        provider: StorageProvider,
        onRefresh: (() -> Void)? = nil
    ) -> some View {
        let barColor: Color = vm.isGoalReached ? .finishedGreen : .readItOrange

        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    HStack(spacing: 28) {
                        HeroMetric(
                            value: "\(vm.finishedBooksCount) / \(vm.challenge.targetBooks)",
                            label: "reto anual \(vm.challenge.year)",
                            color: barColor
                        )
                        HeroMetric(
                            value: "\(Int(vm.progress * 100))%",
                            label: vm.isGoalReached ? "objetivo cumplido" : "progreso del reto",
                            color: vm.isGoalReached ? .finishedGreen : .readingBlue
                        )
                    }
                    Spacer()
                    Button {
                        vm.refreshBooks(using: provider)
                        onRefresh?()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Actualizar progreso")
                }

                BrandProgressBar(value: vm.progress, color: barColor, height: 10)

                HStack {
                    if vm.isGoalReached {
                        Text("¡Reto anual conseguido!")
                            .font(.subheadline)
                            .foregroundColor(.finishedGreen)
                            .bold()
                    } else {
                        let word = vm.remainingBooks == 1 ? "libro" : "libros"
                        Text("Te faltan \(vm.remainingBooks) \(word) para tu meta")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Text("\(Int(vm.progress * 100))%")
                        .font(.subheadline)
                        .foregroundColor(barColor)
                        .bold()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .bookCard(accent: barColor)

            CardSection("Configurar reto") {
                stepperRow(
                    title: "Meta anual",
                    valueText: "\(vm.challenge.targetBooks) libros",
                    canDecrease: vm.challenge.targetBooks > 1,
                    canIncrease: vm.challenge.targetBooks < 500,
                    decreaseLabel: "Reducir meta anual",
                    increaseLabel: "Aumentar meta anual",
                    onDecrease: { vm.setTargetBooks(vm.challenge.targetBooks - 1) },
                    onIncrease: { vm.setTargetBooks(vm.challenge.targetBooks + 1) }
                )

                stepperRow(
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
    }

    private static func stepperRow(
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
}

#Preview("Reto anual") {
    let config = AppConfig(defaults: UserDefaults(suiteName: "ReadItPreview")!)
    AnnualChallengeView()
        .environment(config)
        .environment(AnnualChallengeViewModel(config: config))
}
#endif
