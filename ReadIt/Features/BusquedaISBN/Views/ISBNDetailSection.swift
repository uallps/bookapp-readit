#if BusquedaISBN
import Foundation
import SwiftUI

/// Sección «Datos por ISBN» del detalle del libro (O11).
// Función del ViewModel y no un `struct View` con `@State`: en SwiftOpenUI (Linux/Windows)
// mantiene el ancho completo de la tarjeta y evita reiniciar el scroll o perder el foco al escribir.
extension ISBNLookupViewModel {
    @ViewBuilder
    func isbnDetailSection(for book: Book) -> some View {
        // Capturas locales antes de los Binding para evitar ciclos y compatibilidad con GTK4.
        let vm = self
        let bookId = book.id
        let lookupState = vm.state(for: bookId)
        let saved = vm.savedInfo(for: bookId)

        DetailSection("Datos por ISBN") {
            HStack(spacing: 8) {
                PlainTextField("ISBN (ej. 9780140328721)", text: Binding(
                    get: { vm.isbnDrafts[bookId] ?? saved?.isbn ?? "" },
                    set: { vm.isbnDrafts[bookId] = $0 }
                ))

                // Sin .disabled según el borrador: `isbnDrafts` es @ObservationIgnored para no
                // redibujar el detalle con cada letra en GTK4.
                Button("Buscar") {
                    guard vm.state(for: bookId) != .loading else { return }
                    let query = vm.isbnDrafts[bookId] ?? vm.savedInfo(for: bookId)?.isbn ?? ""
                    _Concurrency.Task {
                        await vm.lookUp(isbn: query, for: bookId)
                    }
                }
            }

            switch lookupState {
            case .idle:
                if let saved {
                    isbnInfoCard(
                        info: saved,
                        bookId: bookId,
                        caption: "Datos guardados · ISBN \(saved.isbn)",
                        isSaved: true
                    )
                } else {
                    Text("Introduce un ISBN de 10 o 13 dígitos para buscar en Open Library.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

            case .loading:
                Text("Buscando…")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

            case .failed(let message):
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.red)

                if let saved {
                    isbnInfoCard(
                        info: saved,
                        bookId: bookId,
                        caption: "Últimos datos guardados · ISBN \(saved.isbn)",
                        isSaved: true
                    )
                }

            case .found(let info):
                isbnInfoCard(
                    info: info,
                    bookId: bookId,
                    caption: "Resultado de Open Library · ISBN \(info.isbn)",
                    isSaved: saved == info
                )
            }
        }
    }

    @ViewBuilder
    private func isbnInfoCard(
        info: ISBNBookInfo,
        bookId: UUID,
        caption: String,
        isSaved: Bool
    ) -> some View {
        let vm = self

        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 8) {
                Text(caption)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                if isSaved {
                    Text("Guardado")
                        .bookChip(.finishedGreen)
                }
            }

            HStack(alignment: .top, spacing: 12) {
#if os(macOS) || os(iOS)
                if let coverURL = info.coverURL {
                    AsyncImage(url: coverURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 64, height: 96)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        case .empty:
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.secondary.opacity(0.12))
                                .frame(width: 64, height: 96)
                        case .failure:
                            EmptyView()
                        @unknown default:
                            EmptyView()
                        }
                    }
                }
#endif

                VStack(alignment: .leading, spacing: 4) {
                    isbnMetadataRow("Título", value: info.title)

                    if !info.authors.isEmpty {
                        isbnMetadataRow("Autor", value: info.authors.joined(separator: ", "))
                    }

                    if let pages = info.pages {
                        isbnMetadataRow("Páginas", value: "\(pages)")
                    }

                    if let publishDate = info.publishDate, !publishDate.isEmpty {
                        isbnMetadataRow("Publicado", value: publishDate)
                    }

                    if !info.publishers.isEmpty {
                        isbnMetadataRow("Editorial", value: info.publishers.joined(separator: ", "))
                    }
                }
            }

            Button("Usar estos datos") {
                vm.apply(info, to: bookId)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.secondary.opacity(0.08))
        )
    }

    @ViewBuilder
    private func isbnMetadataRow(_ label: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Text("\(label):")
                .font(.caption)
                .bold()
                .foregroundColor(.secondary)
            Text(value)
                .font(.subheadline)
        }
    }
}
#endif
