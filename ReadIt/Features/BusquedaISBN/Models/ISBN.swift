#if BusquedaISBN
import Foundation

/// Utilidades de normalización y validación de códigos ISBN-10 e ISBN-13.
enum ISBN {
    /// Limpia guiones y espacios, pasa la `x` final a mayúsculas y devuelve el ISBN
    /// si cumple el formato y el dígito de control de ISBN-10 o ISBN-13. En caso contrario, `nil`.
    static func normalize(_ text: String) -> String? {
        let cleaned = text
            .filter { $0 != "-" && !$0.isWhitespace }
            .uppercased()

        let characters = Array(cleaned)

        switch characters.count {
        case 10:
            return isValidISBN10(characters) ? cleaned : nil
        case 13:
            return isValidISBN13(characters) ? cleaned : nil
        default:
            return nil
        }
    }

    private static func isValidISBN10(_ characters: [Character]) -> Bool {
        var sum = 0

        for (index, character) in characters.enumerated() {
            let value: Int
            if character == "X" && index == 9 {
                value = 10
            } else if character.isASCII, let digit = character.wholeNumberValue {
                value = digit
            } else {
                return false
            }

            sum += value * (10 - index)
        }

        return sum % 11 == 0
    }

    private static func isValidISBN13(_ characters: [Character]) -> Bool {
        var sum = 0

        for (index, character) in characters.enumerated() {
            guard character.isASCII, let digit = character.wholeNumberValue else {
                return false
            }

            sum += digit * (index.isMultiple(of: 2) ? 1 : 3)
        }

        return sum % 10 == 0
    }
}
#endif
