import MetatronCore
import SwiftUI

/// The same sheet policy is used by Settings and saved recipes.
struct SpreadsheetSelectionView: View {
    @Binding var selection: SpreadsheetSelection?
    var allowsDefault = false
    private var mode: Binding<String> {
        Binding(get: { selection?.mode ?? (allowsDefault ? "default" : "first-visible") }, set: { value in
            switch value {
            case "default": selection = nil
            case "active": selection = .active
            case "all": selection = .all
            case "named": selection = .named("")
            default: selection = .firstVisible
            }
        })
    }
    var body: some View {
        Picker("Hoja a exportar", selection: mode) {
            if allowsDefault { Text("Usar ajustes").tag("default") }
            Text("Primera hoja visible").tag("first-visible")
            Text("Hoja activa").tag("active")
            Text("Por nombre").tag("named")
            Text("Todas las hojas").tag("all")
        }
        if case .named(let value) = selection {
            TextField("Nombre exacto de la hoja", text: Binding(get: { value }, set: { selection = .named($0) }))
        }
        Text("La primera visible sigue el orden del libro. Todas incluye las hojas ocultas; por nombre también permite elegirlas.")
            .font(.caption).foregroundStyle(.secondary)
        Text("En procesamiento documental, elige Nativo para aplicar esta selección. Los motores externos gestionan sus propias hojas.").font(.caption).foregroundStyle(.secondary)
        Text(SpreadsheetSelection.lossWarning).font(.caption).foregroundStyle(.secondary)
    }
}
