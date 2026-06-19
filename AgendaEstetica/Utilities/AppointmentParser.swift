import Foundation

struct ParsedRow: Identifiable {
    var id = UUID()
    var rawLine: String
    var lineNumber: Int
    var date: Date?
    var clientName: String = ""
    var serviceName: String = ""
    var price: Double?
    var notes: String = ""
    var parseError: String?

    var isValid: Bool {
        date != nil && !clientName.isEmpty && !serviceName.isEmpty
    }
}

struct ParserConfig {
    var delimiter: String = ";"
    var dateFormat: String = "dd/MM/yyyy HH:mm"
    // Order of fields in each line
    var fieldOrder: [Field] = [.date, .client, .service, .price, .notes]

    enum Field: String, CaseIterable, Identifiable {
        case date    = "Data/Hora"
        case client  = "Cliente"
        case service = "Serviço"
        case price   = "Valor"
        case notes   = "Observações"
        var id: String { rawValue }
    }
}

final class AppointmentParser {
    var config: ParserConfig

    init(config: ParserConfig = ParserConfig()) {
        self.config = config
    }

    func parse(text: String) -> [ParsedRow] {
        let lines = text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        return lines.enumerated().map { index, line in
            parseLine(line, number: index + 1)
        }
    }

    private func parseLine(_ line: String, number: Int) -> ParsedRow {
        var row = ParsedRow(rawLine: line, lineNumber: number)
        let parts = line.components(separatedBy: config.delimiter)
            .map { $0.trimmingCharacters(in: .whitespaces) }

        guard parts.count >= 3 else {
            row.parseError = "Poucos campos (mín. 3, encontrado \(parts.count))"
            return row
        }

        let fmt = DateFormatter()
        fmt.dateFormat = config.dateFormat
        fmt.locale = Locale(identifier: "pt_BR")

        for (i, field) in config.fieldOrder.enumerated() {
            guard i < parts.count else { break }
            let val = parts[i]
            switch field {
            case .date:
                row.date = fmt.date(from: val)
                if row.date == nil {
                    row.parseError = "Data inválida: '\(val)' (esperado: \(config.dateFormat))"
                }
            case .client:  row.clientName  = val
            case .service: row.serviceName = val
            case .price:
                let clean = val
                    .replacingOccurrences(of: "R$", with: "")
                    .replacingOccurrences(of: " ", with: "")
                    .replacingOccurrences(of: ".", with: "")
                    .replacingOccurrences(of: ",", with: ".")
                row.price = Double(clean)
            case .notes: row.notes = val
            }
        }

        // Extra fields become notes
        if parts.count > config.fieldOrder.count {
            let extra = parts[config.fieldOrder.count...].joined(separator: " | ")
            row.notes = row.notes.isEmpty ? extra : "\(row.notes) | \(extra)"
        }

        return row
    }
}
