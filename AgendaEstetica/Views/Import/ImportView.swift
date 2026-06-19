import SwiftUI

struct ImportView: View {
    @State private var rawText = ""
    @State private var delimiter = ";"
    @State private var dateFormat = "dd/MM/yyyy HH:mm"
    @State private var showPreview = false
    @State private var parsedRows: [ParsedRow] = []
    @State private var showConfigHelp = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Cole abaixo os agendamentos exportados do app Notas ou de qualquer texto simples.")
                            .font(.caption).foregroundColor(.secondary)

                        TextEditor(text: $rawText)
                            .font(.system(.caption, design: .monospaced))
                            .frame(minHeight: 200)
                            .overlay(
                                Group {
                                    if rawText.isEmpty {
                                        Text("Ex:\n19/06/2026 09:00;Maria Silva;Design de Sobrancelha;80\n19/06/2026 10:30;João Santos;Depilação com Cera;60")
                                            .font(.system(.caption, design: .monospaced))
                                            .foregroundColor(.secondary)
                                            .padding(8)
                                            .allowsHitTesting(false)
                                    }
                                }, alignment: .topLeading
                            )
                    }
                } header: {
                    Text("Texto para importar")
                }

                Section {
                    HStack {
                        Text("Separador de campos")
                        Spacer()
                        TextField(";", text: $delimiter)
                            .frame(width: 40)
                            .multilineTextAlignment(.center)
                            .textFieldStyle(.roundedBorder)
                    }

                    HStack {
                        Text("Formato de data")
                        Spacer()
                        TextField("dd/MM/yyyy HH:mm", text: $dateFormat)
                            .frame(width: 140)
                            .multilineTextAlignment(.trailing)
                            .font(.system(.caption, design: .monospaced))
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Ordem dos campos (separados por '\(delimiter)')")
                            .font(.caption2).foregroundColor(.secondary)
                        Text("Data/Hora → Cliente → Serviço → Valor → Observações")
                            .font(.caption2).foregroundColor(Color(hex: "#C27BA0"))
                    }
                } header: {
                    Text("Configuração do formato")
                }

                Section {
                    Button {
                        parse()
                        showPreview = true
                    } label: {
                        Label("Analisar e pré-visualizar", systemImage: "doc.text.magnifyingglass")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(hex: "#C27BA0"))
                    .disabled(rawText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                              || delimiter.isEmpty)
                }
            }
            .navigationTitle("Importar Dados")
            .sheet(isPresented: $showPreview) {
                ImportPreviewView(rows: parsedRows, delimiter: delimiter, dateFormat: dateFormat)
            }
        }
    }

    private func parse() {
        var config = ParserConfig()
        config.delimiter  = delimiter
        config.dateFormat = dateFormat
        let parser = AppointmentParser(config: config)
        parsedRows = parser.parse(text: rawText)
    }
}
