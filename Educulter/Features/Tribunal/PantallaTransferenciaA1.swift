import SwiftUI

/// La misma entrada editorial se reutiliza en el resumen y en el Tribunal.
struct EntradaTransferenciaA1: View {
    var reto: RetoTransferenciaA1? = nil
    let abrir: () -> Void

    private var detalle: String {
        if let reto { return "\(reto.tema) · 1 pregunta sin pistas" }
        return "Preguntas cortas de Lengua y Matemáticas, sin opciones."
    }

    var body: some View {
        Button(action: abrir) {
            HStack(spacing: Espacio.m) {
                Image(systemName: "pencil.line")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Paleta.primario)
                    .frame(width: 38, height: 38)
                    .background(Paleta.fondo, in: RoundedRectangle(cornerRadius: Radio.celda))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Espacio.xs) {
                    Text("Del juego al papel")
                        .font(.exhibicion(.title3))
                        .foregroundStyle(Paleta.textoPrincipal)
                    Text(detalle)
                        .font(.subheadline)
                        .foregroundStyle(Paleta.textoSecundario)
                }
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)
                Spacer(minLength: 0)
                Image(systemName: "arrow.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Paleta.textoSecundario)
                    .accessibilityHidden(true)
            }
            .padding(Espacio.l)
            .frame(maxWidth: .infinity, minHeight: Medidas.tactilMinimo, alignment: .leading)
            .superficiePulsable(Paleta.superficie, radio: Radio.tarjeta, borde: Paleta.borde)
            .contentShape(RoundedRectangle(cornerRadius: Radio.tarjeta))
        }
        .buttonStyle(.pulsable)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Abre la práctica de respuesta escrita")
    }
}

/// Si se llega desde una ronda se abre la pregunta relacionada, sin elegir tema otra vez.
/// El Tribunal usa el mismo contenido y la misma pantalla de reto.
struct PantallaTransferenciaA1: View {
    var reto: RetoTransferenciaA1? = nil
    @Environment(\.dismiss) private var cerrar

    var body: some View {
        NavigationStack {
            Group {
                if let reto {
                    DetalleTransferenciaA1(reto: reto, alTerminar: { cerrar() })
                } else {
                    lista
                }
            }
            .navigationTitle("Del juego al papel")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Cerrar") { cerrar() }
                        .frame(minHeight: Medidas.tactilMinimo)
                }
            }
        }
        .tint(Paleta.primario)
    }

    private var lista: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Espacio.xl) {
                VStack(alignment: .leading, spacing: Espacio.s) {
                    Text("Sin opciones. Como en la prueba.")
                        .font(.exhibicion(.title2))
                        .accessibilityAddTraits(.isHeader)
                    Text("Responde en tu cuaderno o aquí. Después compara tu respuesta con un modelo. Son ejercicios originales de práctica, sin nota oficial.")
                        .font(.subheadline)
                        .foregroundStyle(Paleta.textoSecundario)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach([RetoTransferenciaA1.Area.matematicas, .lengua], id: \.self) { area in
                    VStack(alignment: .leading, spacing: Espacio.s) {
                        Text(area.nombre).font(.headline).accessibilityAddTraits(.isHeader)
                        ForEach(RetoTransferenciaA1.catalogo.filter { $0.area == area }) { reto in
                            NavigationLink {
                                DetalleTransferenciaA1(reto: reto, alTerminar: nil)
                                    .navigationTitle("Reto escrito")
                                    .navigationBarTitleDisplayMode(.inline)
                            } label: {
                                Label(reto.tema, systemImage: area == .matematicas ? "function" : "textformat")
                            }
                            .buttonStyle(EstiloBotonSecundario())
                            .accessibilityIdentifier("transferencia_\(reto.id)")
                        }
                    }
                }
            }
            .padding(Espacio.l)
            .frame(maxWidth: 620)
            .frame(maxWidth: .infinity)
        }
        .foregroundStyle(Paleta.textoPrincipal)
        .background(Paleta.fondo.ignoresSafeArea())
        .accessibilityIdentifier("listaTransferencia")
    }
}

private struct DetalleTransferenciaA1: View {
    let reto: RetoTransferenciaA1
    let alTerminar: (() -> Void)?
    @Environment(\.dismiss) private var volver
    @Environment(\.accessibilityReduceMotion) private var reducir
    @Environment(\.dynamicTypeSize) private var escala
    @AccessibilityFocusState private var enfocarSolucion: Bool
    @FocusState private var editandoRespuesta: Bool
    @State private var practica = PracticaTransferenciaA1()
    @ScaledMetric(relativeTo: .body) private var altoEditor: CGFloat = 120

    var body: some View {
        ScrollViewReader { lector in
            ScrollView {
                VStack(alignment: .leading, spacing: Espacio.l) {
                    pregunta
                    if practica.revelada {
                        correccion
                    } else {
                        respuesta
                    }
                }
                .padding(Espacio.l)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: practica.revelada) { _, revelada in
                guard revelada else { return }
                if reducir {
                    lector.scrollTo("transferenciaSolucion", anchor: .top)
                } else {
                    withAnimation(.easeInOut(duration: 0.25)) { lector.scrollTo("transferenciaSolucion", anchor: .top) }
                }
                enfocarSolucion = true
            }
        }
        .foregroundStyle(Paleta.textoPrincipal)
        .background(Paleta.fondo.ignoresSafeArea())
        .accessibilityIdentifier("detalleTransferencia")
    }

    private var pregunta: some View {
        VStack(alignment: .leading, spacing: Espacio.m) {
            Text("Práctica original · \(reto.area.nombre)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Paleta.tinta(area: reto.area.rawValue))
            Text(reto.tema)
                .font(.exhibicion(.largeTitle))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            TarjetaSuperficie {
                Text(reto.enunciado)
                    .font(.system(.title3, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("transferenciaEnunciado")
            }
        }
    }

    private var respuesta: some View {
        VStack(alignment: .leading, spacing: Espacio.m) {
            Text("Responde primero en tu cuaderno. Si prefieres, escribe aquí.")
                .font(.subheadline)
                .foregroundStyle(Paleta.textoSecundario)
                .fixedSize(horizontal: false, vertical: true)
            if practica.escribirEnApp {
                Text("Tu borrador").font(.headline)
                TextEditor(text: $practica.borrador)
                    .font(.body)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: min(altoEditor, 320))
                    .padding(Espacio.s)
                    .background(Paleta.superficie, in: RoundedRectangle(cornerRadius: Radio.ficha))
                    .contornoTinta(radio: Radio.ficha)
                    .focused($editandoRespuesta)
                    .accessibilityLabel("Tu borrador")
                    .accessibilityIdentifier("transferenciaBorrador")
                Text("No se guarda al salir.")
                    .font(.caption)
                    .foregroundStyle(Paleta.textoSecundario)
            } else {
                Button("Escribir aquí") { practica.escribirEnApp = true }
                    .buttonStyle(EstiloBotonSecundario())
                    .accessibilityIdentifier("transferenciaEscribir")
            }
            BotonPrincipal(titulo: "Ya respondí · Ver solución", icono: "checkmark") {
                editandoRespuesta = false
                practica.revelar()
            }
            .accessibilityIdentifier("transferenciaRevelar")
            .accessibilityHint("Muestra una respuesta modelo y sus criterios")
        }
    }

    private var correccion: some View {
        VStack(alignment: .leading, spacing: Espacio.l) {
            TarjetaSuperficie {
                VStack(alignment: .leading, spacing: Espacio.s) {
                    Text("Respuesta modelo")
                        .font(.exhibicion(.title2))
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("transferenciaSolucion")
                        .accessibilityFocused($enfocarSolucion)
                    Text(reto.solucion)
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .id("transferenciaSolucion")

            if !practica.borrador.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                TarjetaSuperficie {
                    VStack(alignment: .leading, spacing: Espacio.s) {
                        Text("Tu borrador").font(.headline).accessibilityAddTraits(.isHeader)
                        Text(verbatim: practica.borrador)
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }

            VStack(alignment: .leading, spacing: Espacio.s) {
                Text("Comprueba tu respuesta")
                    .font(.exhibicion(.title2))
                    .accessibilityAddTraits(.isHeader)
                Text("Marca los criterios que cumples. Es una autoevaluación, no una nota.")
                    .font(.subheadline)
                    .foregroundStyle(Paleta.textoSecundario)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(reto.criterios.indices, id: \.self) { indice in
                    criterio(indice)
                }
                Text("\(practica.criteriosMarcados.count) de \(reto.criterios.count) criterios marcados")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Paleta.textoSecundario)
                    .accessibilityIdentifier("transferenciaProgreso")
            }

            BotonPrincipal(titulo: alTerminar == nil ? "Volver a los retos" : "Volver a la ronda", icono: "arrow.left") {
                if let alTerminar { alTerminar() } else { volver() }
            }
            .accessibilityIdentifier("transferenciaTerminar")
        }
    }

    private func criterio(_ indice: Int) -> some View {
        let marcado = practica.criteriosMarcados.contains(indice)
        return Button {
            practica.alternarCriterio(indice, en: reto)
        } label: {
            HStack(alignment: .top, spacing: Espacio.s) {
                Image(systemName: marcado ? "checkmark.square.fill" : "square")
                    .foregroundStyle(marcado ? Paleta.exito : Paleta.textoSecundario)
                    .accessibilityHidden(true)
                Text(reto.criterios[indice])
                    .font(.subheadline)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Espacio.m)
            .frame(maxWidth: .infinity, minHeight: Medidas.tactilMinimo, alignment: .leading)
            .superficiePulsable(Paleta.superficie, radio: Radio.ficha, borde: marcado ? Paleta.exito : Paleta.borde)
            .contentShape(RoundedRectangle(cornerRadius: Radio.ficha))
        }
        .buttonStyle(.pulsable)
        .accessibilityValue(marcado ? "Marcado" : "Sin marcar")
        .accessibilityIdentifier("transferenciaCriterio_\(indice)")
    }
}
