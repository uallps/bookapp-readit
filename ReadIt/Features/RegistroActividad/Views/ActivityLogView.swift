#if RegistroActividad
import Foundation
import SwiftUI

/// Sección embebida dentro de BookDetailView para registrar y consultar la actividad de un libro (O9).
// Es una función del ViewModel y no un `struct View` aparte: en GTK, una vista con @State,
// @Environment o un ViewModel guardado va en su propio contenedor, que no se estira a todo el
// ancho y en el detalle no deja escribir en los campos. Así funciona como Valoración.
extension ActivityLogViewModel {
    @ViewBuilder
    func activityDetailSection(bookId: UUID) -> some View {
        // GTK4: capturar en variables locales antes de los Binding.
        let vm = self
        let currentBookId = bookId
        let bookEntries = vm.entries(for: currentBookId)

        DetailSection("Registro de actividad") {
            HStack(spacing: 8) {
                PlainTextField("Ej. Leídos 2 capítulos hoy", text: Binding(
                    get: { vm.detailDraft },
                    set: { vm.detailDraft = $0 }
                ))
                // Sin .disabled: el borrador no redibuja la vista; si está vacío, no hace nada.
                Button("Añadir") {
                    let note = vm.detailDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !note.isEmpty else { return }
                    vm.detailDraft = ""
                    vm.addEntry(for: currentBookId, note: note)
                }
            }

            if bookEntries.isEmpty {
                Text("Sin actividad registrada para este libro")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                ForEach(bookEntries) { entry in
                    HStack(alignment: .center, spacing: 10) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.readItOrange)
                            .frame(width: 3, height: 30)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.note)
                                .font(.subheadline)
                            Text(ActivityLogViewModel.formatDate(entry.date))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Button {
                            vm.removeEntry(id: entry.id)
                        } label: {
                            Image(systemName: "trash")
                                .foregroundColor(.red.opacity(0.8))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Eliminar entrada")
                    }
                    .padding(.vertical, 3)
                }
            }
        }
    }

    static func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

/// Vista global del historial de actividad de lectura (O9).
struct ActivityLogView: View {
    @Environment(AppConfig.self) private var config
    @Environment(ActivityLogViewModel.self) private var activityVM
    @State private var books: [Book] = []
    @State private var selectedBookId: UUID?
    @State private var newNote: String = ""
    @State private var selectedDay: Int?

    var body: some View {
        let vm = activityVM
        let provider = config.storageType.makeProvider()
        let allEntries = vm.allEntries()
        let now = Date()
        let activeMonthDays = vm.activeDaysInMonth(for: now)
        let weeks = vm.monthWeeks(for: now)
        let todayDay = vm.dayNumber(for: now)
        let activeDay = selectedDay ?? todayDay
        let dayEntries = vm.entries(onDay: activeDay, in: now)

        CardPage("Actividad", subtitle: "Lo que vas leyendo cada día") {
            HStack(spacing: 12) {
                StatTile(
                    value: "\(vm.currentStreakDays)",
                    label: vm.currentStreakDays == 1 ? "Día de racha" : "Días de racha",
                    color: .readItOrange
                )
                StatTile(value: "\(vm.activeDaysCount)", label: "Días con actividad", color: .finishedGreen)
                StatTile(value: "\(allEntries.count)", label: "Entradas registradas", color: .readingBlue)
            }

            CardSection("Calendario · \(vm.monthTitle(for: now))") {
#if os(iOS)
                VStack(alignment: .leading, spacing: 14) {
                    calendarGridColumn(
                        weeks: weeks,
                        activeMonthDays: activeMonthDays,
                        todayDay: todayDay,
                        activeDay: activeDay
                    )
                    selectedDayPanel(
                        day: activeDay,
                        todayDay: todayDay,
                        monthName: vm.monthName(for: now),
                        entries: dayEntries
                    )
                }
#else
                HStack(alignment: .top, spacing: 24) {
                    calendarGridColumn(
                        weeks: weeks,
                        activeMonthDays: activeMonthDays,
                        todayDay: todayDay,
                        activeDay: activeDay
                    )
                    selectedDayPanel(
                        day: activeDay,
                        todayDay: todayDay,
                        monthName: vm.monthName(for: now),
                        entries: dayEntries
                    )
                }
#endif
            }

            CardSection("Registrar nueva actividad") {
                if books.isEmpty {
                    Text("Añade al menos un libro en la biblioteca para registrar actividad.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    Picker("Libro", selection: $selectedBookId) {
                        ForEach(books) { book in
                            Text(book.title.isEmpty ? "Sin título" : book.title)
                                .tag(UUID?.some(book.id))
                        }
                    }

                    TextField("¿Qué has leído hoy?", text: $newNote)

                    Button("Guardar entrada") {
                        guard let bookId = selectedBookId ?? books.first?.id else { return }
                        let noteToSave = newNote
                        vm.addEntry(for: bookId, note: noteToSave)
                        newNote = ""
                    }
                    .disabled(newNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }

            CardSection("Historial reciente") {
                if allEntries.isEmpty {
                    Text("Todavía no hay entradas de actividad.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(allEntries) { entry in
                        HStack(alignment: .center, spacing: 10) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.readItOrange)
                                .frame(width: 3, height: 44)

                            VStack(alignment: .leading, spacing: 3) {
                                Text(bookTitle(for: entry.bookId))
                                    .font(.headline)
                                Text(entry.note)
                                    .font(.subheadline)
                                Text(ActivityLogViewModel.formatDate(entry.date))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Button {
                                vm.removeEntry(id: entry.id)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundColor(.red.opacity(0.8))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Eliminar entrada")
                        }
                        .padding(.vertical, 3)
                    }
                }
            }
        }
        .appNavigationTitle("Actividad")
        .onAppear {
            loadBooks(using: provider)
        }
    }

    @ViewBuilder
    private func calendarGridColumn(
        weeks: [ActivityCalendarWeek],
        activeMonthDays: Set<Int>,
        todayDay: Int,
        activeDay: Int
    ) -> some View {
        let weekdays = ["L", "M", "X", "J", "V", "S", "D"]
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ForEach(weekdays, id: \.self) { label in
                    Text(label)
                        .font(.caption2)
                        .bold()
                        .foregroundColor(.secondary)
                        .frame(width: 34)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                ForEach(weeks) { week in
                    HStack(spacing: 8) {
                        ForEach(0..<7, id: \.self) { col in
                            if let day = week.days[col] {
                                calendarDayCell(
                                    day: day,
                                    isActive: activeMonthDays.contains(day),
                                    isToday: day == todayDay,
                                    isSelected: activeDay == day
                                )
                            } else {
                                Text("")
                                    .frame(width: 34, height: 30)
                            }
                        }
                    }
                }
            }

            HStack(spacing: 12) {
                HStack(spacing: 5) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.readItOrange)
                        .frame(width: 10, height: 10)
                    Text("Lectura")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                HStack(spacing: 5) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.readItOrange.opacity(0.22))
                        .frame(width: 10, height: 10)
                    Text("Hoy")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Text("\(activeMonthDays.count) \(activeMonthDays.count == 1 ? "día" : "días")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(width: 286, alignment: .leading)
    }

    @ViewBuilder
    private func selectedDayPanel(
        day: Int,
        todayDay: Int,
        monthName: String,
        entries: [ActivityEntry]
    ) -> some View {
        let title = day == todayDay ? "Hoy · \(day) de \(monthName)" : "\(day) de \(monthName)"
        let badgeText = entries.isEmpty
            ? "Sin registros"
            : (entries.count == 1 ? "1 entrada" : "\(entries.count) entradas")

        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(.headline)
                Spacer()
                Text(badgeText)
                    .bookChip(entries.isEmpty ? .gray : .readItOrange)
            }

            if entries.isEmpty {
                Text("No registraste actividad este día.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                if day == todayDay {
                    Text("Registra una lectura abajo para sumar a tu racha.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            } else {
                ForEach(entries) { entry in
                    HStack(alignment: .center, spacing: 10) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.readItOrange)
                            .frame(width: 3, height: 36)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(bookTitle(for: entry.bookId))
                                .font(.subheadline)
                                .bold()
                            Text(entry.note)
                                .font(.subheadline)
                            Text(ActivityLogViewModel.formatDate(entry.date))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(Color.secondary.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    @ViewBuilder
    private func calendarDayCell(day: Int, isActive: Bool, isToday: Bool, isSelected: Bool) -> some View {
        let cell = Text("\(day)")
            .font(.caption)
            .bold()
            .optionalForegroundColor(isActive ? .white : (isToday ? .readItOrange : nil))
            .frame(width: 34, height: 30)
            .background(isActive ? Color.readItOrange : (isToday ? Color.readItOrange.opacity(0.18) : Color.secondary.opacity(0.10)))
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(isSelected ? (isActive ? Color.white : Color.readItOrange) : Color.clear, lineWidth: 2)
            )
#if os(Linux)
        cell.onTapGesture {
            selectedDay = day
        }
#else
        Button {
            selectedDay = day
        } label: {
            cell
        }
        .buttonStyle(.plain)
#endif
    }

    private func bookTitle(for bookId: UUID) -> String {
        if let book = books.first(where: { $0.id == bookId }) {
            return book.title.isEmpty ? "Libro sin título" : book.title
        }
        return "Libro (\(bookId.uuidString.prefix(8)))"
    }

    private func loadBooks(using provider: StorageProvider) {
        _Concurrency.Task {
            do {
                let loaded = try await provider.loadBooks()
                books = loaded
                if selectedBookId == nil || !loaded.contains(where: { $0.id == selectedBookId }) {
                    selectedBookId = loaded.first?.id
                }
            } catch {
                print("Registro de actividad: no se pudieron cargar los libros: \(error)")
            }
        }
    }
}

#Preview("Actividad") {
    let config = AppConfig(defaults: UserDefaults(suiteName: "ReadItPreview")!)
    ActivityLogView()
        .environment(config)
        .environment(ActivityLogViewModel(config: config))
}
#endif
