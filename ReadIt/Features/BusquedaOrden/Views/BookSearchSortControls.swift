#if BusquedaOrden
import SwiftUI

struct BookSearchSortControls: View {
    @Bindable var viewModel: BookSearchSortViewModel

    var body: some View {
#if os(Linux)
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                TextField("Buscar por título o autor", text: $viewModel.searchText)
                    .frame(maxWidth: .infinity)
                Button {
                    viewModel.isSortMenuOpen.toggle()
                } label: {
                    Text("\(viewModel.sortOrder.title) \(viewModel.isSortMenuOpen ? "▴" : "▾")")
                        .font(.subheadline)
                        .lineLimit(1)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.secondary.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
            }

            if viewModel.isSortMenuOpen {
                HStack(spacing: 8) {
                    ForEach(BookSortOrder.allCases) { order in
                        let isSelected = viewModel.sortOrder == order
                        Button {
                            viewModel.sortOrder = order
                            viewModel.isSortMenuOpen = false
                        } label: {
                            Text(order.title)
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(isSelected ? Color.bookAccent : Color.secondary.opacity(0.15))
                                .optionalForegroundColor(isSelected ? .white : nil)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
#else
        HStack(spacing: 8) {
            TextField("Buscar por título o autor", text: $viewModel.searchText)
            Picker("", selection: $viewModel.sortOrder) {
                ForEach(BookSortOrder.allCases) { order in
                    Text(order.title).tag(order)
                }
            }
            .labelsHidden()
        }
#endif
    }
}
#endif
