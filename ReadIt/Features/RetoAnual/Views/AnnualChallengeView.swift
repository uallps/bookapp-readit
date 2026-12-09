#if RetoAnual
import SwiftUI

struct AnnualChallengeView: View {
    @Environment(AppConfig.self) private var config
    @Environment(AnnualChallengeViewModel.self) private var challengeVM

    var body: some View {
        let vm = challengeVM
        let provider = config.storageType.makeProvider()
        let barColor: Color = vm.isGoalReached ? .finishedGreen : .readItOrange

        CardPage("Reto anual", subtitle: "Objetivo de lectura \(vm.challenge.year)") {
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
                        Text("Te faltan \(vm.remainingBooks) libros")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Text("\(Int(vm.progress * 100))% completado")
                        .font(.subheadline)
                        .foregroundColor(barColor)
                        .bold()
                }
            }
            .bookCard(accent: barColor)

            CardSection("Configurar reto") {
                HStack {
                    Text("Meta anual")
                        .font(.subheadline)
                    Spacer()
                    HStack(spacing: 12) {
                        Button {
                            vm.setTargetBooks(vm.challenge.targetBooks - 1)
                        } label: {
                            Image(systemName: "minus.circle")
                                .foregroundColor(vm.challenge.targetBooks > 1 ? .readItOrange : .secondary)
                        }
                        .buttonStyle(.plain)

                        Text("\(vm.challenge.targetBooks) libros")
                            .font(.subheadline)
                            .bold()
                            .frame(minWidth: 72)

                        Button {
                            vm.setTargetBooks(vm.challenge.targetBooks + 1)
                        } label: {
                            Image(systemName: "plus.circle")
                                .foregroundColor(vm.challenge.targetBooks < 500 ? .readItOrange : .secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }

                HStack {
                    Text("Año del reto")
                        .font(.subheadline)
                    Spacer()
                    HStack(spacing: 12) {
                        Button {
                            vm.setYear(vm.challenge.year - 1)
                        } label: {
                            Image(systemName: "minus.circle")
                                .foregroundColor(vm.challenge.year > 2020 ? .readItOrange : .secondary)
                        }
                        .buttonStyle(.plain)

                        Text("\(vm.challenge.year)")
                            .font(.subheadline)
                            .bold()
                            .frame(minWidth: 72)

                        Button {
                            vm.setYear(vm.challenge.year + 1)
                        } label: {
                            Image(systemName: "plus.circle")
                                .foregroundColor(vm.challenge.year < 2100 ? .readItOrange : .secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .appNavigationTitle("Reto Anual")
        .onAppear {
            vm.refreshBooks(using: provider)
        }
    }
}
#endif
