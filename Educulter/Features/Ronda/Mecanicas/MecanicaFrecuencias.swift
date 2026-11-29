import Charts
import SwiftUI

// MARK: - «Datos vivos» (patrón modelo con gráfico, 05L §2)

/// Frecuencias con gráfico. En los peldaños 1–2, los datos son fichas: se toca una ficha y después
/// su categoría, y cada una suma una marca al recuento. Las casillas de la tabla se rellenan con el
/// teclado propio; la barra de cada categoría sube cuando su frecuencia absoluta es correcta. En la
/// lectura y en los sectores, el gráfico se ve entero y hay una pregunta final.
struct MecanicaFrecuencias: View {
    let p: Payload.Frecuencias
    let ctx: ContextoMecanica
    @Binding var respuesta: Respuesta?
    /// Casilla que escribe el teclado (id de una casilla o «pregunta»).
    @State private var campo = ""
    /// Ficha elegida para llevarla a su categoría.
    @State private var fichaElegida: String?
    /// Ancho mínimo de una ficha: crece con el tamaño del texto.
    @ScaledMetric(relativeTo: .caption) private var anchoFicha: CGFloat = 76
    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento
    @Environment(\.dynamicTypeSize) private var tamano

    typealias F = Payload.Frecuencias

    private var r: Respuesta.RespuestaFrecuencias {
        if case .frecuencias(let r) = respuesta { return r }
        return Respuesta.RespuestaFrecuencias()
    }

    private func actualizar(_ cambio: (inout Respuesta.RespuestaFrecuencias) -> Void) {
        var nuevo = r
        cambio(&nuevo)
        respuesta = .frecuencias(nuevo)
    }

    /// Tras comprobar (o en el reintento), las casillas equivocadas se marcan.
    private var marcarFallos: Bool { ctx.corregido || !ctx.marcasReintento.isEmpty }
    private var errores: [String] { ctx.resultado?.errores ?? ctx.marcasReintento }

    static let colores: [Color] = [Paleta.matematicas, Paleta.recompensa, Paleta.lenguaTinta, Paleta.recompensaTexto, Paleta.matematicasTinta]
    /// Colores de los símbolos (fichas, cajas y leyenda): las variantes oscuras, con contraste sobre el
    /// fondo. El símbolo de cada categoría es distinto, así que el color solo refuerza.
    static let coloresSimbolo: [Color] = [Paleta.matematicasTinta, Paleta.recompensaTexto, Paleta.lenguaTinta, Paleta.textoPrincipal, Paleta.textoSecundario]
    private func colorSimbolo(_ id: String) -> Color {
        let i = p.categorias.firstIndex { $0.id == id } ?? 0
        return Self.coloresSimbolo[i % Self.coloresSimbolo.count]
    }
    private func color(_ id: String) -> Color {
        let i = p.categorias.firstIndex { $0.id == id } ?? 0
        return Self.colores[i % Self.colores.count]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Espacio.l) {
            Text(p.titulo).font(.headline).foregroundStyle(Paleta.textoPrincipal).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !p.fichas.isEmpty { recuento }
            if let g = p.grafico { grafico(g) }
            if !p.columnas.isEmpty { tabla }
            if let q = p.pregunta { preguntaFinal(q) }
            if !campo.isEmpty { TecladoNumerico(texto: textoCampo, acento: ctx.acento, maximo: 10) }
        }
        .onAppear {
            if campo.isEmpty { campo = p.celdasPorRellenar.first?.id ?? (p.pregunta == nil ? "" : F.idPregunta) }
        }
    }

    // MARK: Recuento con fichas

    private var recuento: some View {
        let sueltas = p.fichas.filter { r.asignaciones[$0.id] == nil }
        return VStack(alignment: .leading, spacing: Espacio.s) {
            Text("1. Toca una ficha y después su categoría").font(.subheadline.weight(.semibold)).foregroundStyle(Paleta.textoPrincipal)
                .fixedSize(horizontal: false, vertical: true)
            if sueltas.isEmpty {
                Label("Todas las fichas están contadas", systemImage: "checkmark.circle").font(.footnote).foregroundStyle(Paleta.textoSecundario)
            }
            // En flujo (no `LazyVGrid`, que no reajusta el texto al cambiar su tamaño).
            DisposicionFlujo(espacioH: Espacio.s, espacioV: Espacio.s) {
                ForEach(sueltas) { f in ficha(f) }
            }
            // Con los tamaños de accesibilidad, una caja por fila (en fila, el nombre no cabe).
            let disposicion = tamano.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: Espacio.s)) : AnyLayout(HStackLayout(spacing: Espacio.s))
            disposicion {
                ForEach(p.categorias) { c in caja(c) }
            }
        }
    }

    private func categoria(_ id: String) -> F.Categoria? { p.categorias.first { $0.id == id } }

    private func ficha(_ f: F.Ficha) -> some View {
        let c = categoria(f.categoria)
        let elegida = fichaElegida == f.id
        return Button { fichaElegida = elegida ? nil : f.id } label: {
            VStack(spacing: 2) {
                Image(systemName: c?.simbolo ?? "circle").font(.title3).foregroundStyle(colorSimbolo(f.categoria)).accessibilityHidden(true)
                Text(c?.nombre ?? "").font(.caption).foregroundStyle(Paleta.textoPrincipal).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, Espacio.xs)
            .padding(.horizontal, Espacio.s)
            .frame(minWidth: min(anchoFicha, 300), minHeight: Medidas.fichaMinima)
            .superficiePulsable(Paleta.superficie, radio: Radio.celda, borde: elegida ? Paleta.matematicas : Paleta.borde,
                                grosor: elegida ? Trazo.estado : Trazo.fino)
        }
        .buttonStyle(.pulsable)
        .accessibilityLabel("Ficha: \(c?.nombre ?? "")")
        .accessibilityHint("Tócala y después toca su categoría")
        .accessibilityAddTraits(elegida ? .isSelected : [])
        .accessibilityIdentifier("ficha_\(f.id)")
    }

    /// Marcas de recuento agrupadas de cinco en cinco.
    static func marcas(_ n: Int) -> String {
        guard n > 0 else { return "—" }
        return String(repeating: "|||||  ", count: n / 5) + String(repeating: "|", count: n % 5)
    }

    private func caja(_ c: F.Categoria) -> some View {
        let contadas = p.fichas.filter { r.asignaciones[$0.id] == c.id }
        return Button {
            if let f = fichaElegida {
                actualizar { $0.asignaciones[f] = c.id }
                fichaElegida = nil
            } else if let ultima = contadas.last {
                // Sin ficha elegida, toca la categoría para devolver su última ficha.
                actualizar { $0.asignaciones[ultima.id] = nil }
            }
        } label: {
            VStack(spacing: Espacio.xs) {
                Image(systemName: c.simbolo).font(.title3).foregroundStyle(colorSimbolo(c.id)).accessibilityHidden(true)
                Text(c.nombre).font(.caption.weight(.semibold)).foregroundStyle(Paleta.textoPrincipal).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Text(Self.marcas(contadas.count)).font(.system(.footnote, design: .monospaced)).foregroundStyle(Paleta.textoPrincipal)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            .padding(Espacio.s)
            .frame(maxWidth: .infinity, minHeight: 92)
            .superficiePulsable(Paleta.fondo, radio: Radio.ficha, borde: fichaElegida == nil ? Paleta.borde : Paleta.matematicas)
        }
        .buttonStyle(.pulsable)
        .accessibilityLabel("\(c.nombre): \(contadas.count == 1 ? "1 marca" : "\(contadas.count) marcas")")
        .accessibilityHint(fichaElegida == nil ? "Devuelve la última ficha contada" : "Cuenta aquí la ficha elegida")
        .accessibilityIdentifier("caja_\(c.id)")
    }

    // MARK: Gráfico

    /// Texto del gráfico para VoiceOver: los datos que se ven, sin las respuestas.
    private var descripcionGrafico: String {
        if p.graficoCompleto { return p.descripcion }
        let partes = p.categorias.map { c in "\(c.nombre): \(p.absolutaVisible(c.id, r).map(String.init) ?? "sin completar")" }
        return "Gráfico de \(p.grafico == .sectores ? "sectores" : "barras"). " + partes.joined(separator: "; ") + "."
    }

    /// Leyenda propia (la de Swift Charts no crece con el tamaño del texto): color, símbolo y nombre.
    private var leyenda: some View {
        DisposicionFlujo(espacioH: Espacio.m, espacioV: Espacio.xs) {
            ForEach(p.categorias) { c in
                HStack(spacing: Espacio.xs) {
                    RoundedRectangle(cornerRadius: 3).fill(color(c.id)).frame(width: 12, height: 12)
                    Image(systemName: c.simbolo).font(.caption).foregroundStyle(colorSimbolo(c.id))
                    Text(c.nombre).font(.caption).foregroundStyle(Paleta.textoPrincipal).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    @ViewBuilder
    private func grafico(_ g: F.Grafico) -> some View {
        let maximo = max(p.categorias.map(\.absoluta).max() ?? 1, 1)
        VStack(alignment: .leading, spacing: Espacio.s) {
            switch g {
            case .barras:
                Chart(p.categorias) { c in
                    let v = p.absolutaVisible(c.id, r) ?? 0
                    BarMark(x: .value("Categoría", c.nombre), y: .value("Frecuencia", v))
                        .foregroundStyle(color(c.id))
                        .annotation(position: .top, spacing: 2) {
                            // El símbolo de la categoría sobre su barra (también vacía): las etiquetas del
                            // eje de Swift Charts se recortaban y no crecen con el tamaño del texto.
                            VStack(spacing: 1) {
                                if v > 0 { Text("\(v)").font(.caption.weight(.semibold)).foregroundStyle(Paleta.textoPrincipal) }
                                Image(systemName: c.simbolo).font(.caption).foregroundStyle(colorSimbolo(c.id))
                            }
                        }
                }
                .chartYScale(domain: 0...(Double(maximo) * 1.3))
                .chartXAxis(.hidden)
                .chartYAxis(p.graficoCompleto ? .visible : .hidden)
                .frame(height: 180)
                // VoiceOver lee el grupo entero (la tabla de datos); las marcas sueltas de Swift Charts sobran.
                .accessibilityHidden(true)
            case .sectores:
                Chart(p.categorias) { c in
                    let v = p.absolutaVisible(c.id, r) ?? 0
                    SectorMark(angle: .value("Frecuencia", v), angularInset: 1.5)
                        .foregroundStyle(by: .value("Categoría", c.nombre))
                        .annotation(position: .overlay) {
                            if p.rotularAngulos, v > 0 {
                                Text("\(360 * c.absoluta / max(p.total, 1))°").font(.caption.weight(.bold)).foregroundStyle(Paleta.textoSobreAcento)
                            }
                        }
                }
                .chartForegroundStyleScale(domain: p.categorias.map(\.nombre), range: p.categorias.map { color($0.id) })
                .chartLegend(.hidden)
                .frame(height: 200)
                // VoiceOver lee el grupo entero (la tabla de datos); las marcas sueltas de Swift Charts sobran.
                .accessibilityHidden(true)
            }
            leyenda
        }
        .animation(reducirMovimiento ? nil : .spring(duration: 0.5), value: p.categorias.map { p.absolutaVisible($0.id, r) ?? 0 })
        .padding(Espacio.m)
        .background(Paleta.superficie, in: RoundedRectangle(cornerRadius: Radio.ficha, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(descripcionGrafico)
        .accessibilityIdentifier("graficoFrecuencias")
    }

    // MARK: Tabla

    private var tabla: some View {
        Grid(alignment: .leading, horizontalSpacing: Espacio.s, verticalSpacing: Espacio.xs) {
            GridRow {
                Text(p.fichas.isEmpty ? "" : "Categoría").font(.caption.weight(.semibold))
                ForEach(p.columnas) { col in
                    // «Frec. absoluta»: «Frecuencia» no cabe en una columna estrecha con el texto grande.
                    Text(col.titulo.replacingOccurrences(of: "Frecuencia ", with: "Frec. ")).font(.caption.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityLabel(col.titulo)
                }
            }
            .foregroundStyle(Paleta.textoSecundario)
            ForEach(p.categorias) { c in
                GridRow {
                    Text(c.nombre).font(.subheadline).foregroundStyle(Paleta.textoPrincipal).fixedSize(horizontal: false, vertical: true)
                    ForEach(p.columnas) { col in casilla(p.celda(c.id, col.id), fila: c.nombre, columna: col.titulo) }
                }
            }
            if p.celdas.contains(where: { $0.categoria == nil }) {
                GridRow {
                    Text("Total").font(.subheadline.weight(.semibold)).foregroundStyle(Paleta.textoPrincipal)
                    ForEach(p.columnas) { col in casilla(p.celda(nil, col.id), fila: "Total", columna: col.titulo) }
                }
            }
        }
        .padding(Espacio.m)
        .background(Paleta.superficie, in: RoundedRectangle(cornerRadius: Radio.ficha, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tablaFrecuencias")
    }

    @ViewBuilder
    private func casilla(_ c: F.Celda?, fila: String, columna: String) -> some View {
        if let c {
            if c.dada {
                Text(c.valor).font(.numerica(.subheadline)).foregroundStyle(Paleta.textoPrincipal)
                    .frame(maxWidth: .infinity, minHeight: Medidas.tactilMinimo)
                    .accessibilityLabel("\(fila), \(columna.lowercased()): \(c.valor)")
            } else {
                let valor = r.valores[c.id] ?? ""
                let mal = marcarFallos && !p.correcta(c, r)
                Button { campo = c.id } label: {
                    Text(valor.isEmpty ? "?" : valor).font(.numerica(.subheadline)).foregroundStyle(Paleta.textoPrincipal)
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity, minHeight: Medidas.tactilMinimo)
                        .superficiePulsable(Paleta.fondo, radio: Radio.celda,
                                            borde: mal ? Paleta.fallo : (campo == c.id ? Paleta.matematicas : Paleta.borde),
                                            grosor: campo == c.id || mal ? Trazo.estado : Trazo.fino)
                }
                .buttonStyle(.pulsable)
                .accessibilityLabel("\(fila), \(columna.lowercased())")
                .accessibilityValue(valor.isEmpty ? "vacía" : valor + (mal ? ", revisa esta casilla" : ""))
                .accessibilityAddTraits(campo == c.id ? .isSelected : [])
                .accessibilityIdentifier("celda_\(c.id)")
            }
        } else {
            Text("").frame(maxWidth: .infinity)
        }
    }

    // MARK: Pregunta final

    private func preguntaFinal(_ q: F.Pregunta) -> some View {
        let valor = r.valores[F.idPregunta] ?? ""
        let mal = errores.contains { $0 == F.idPregunta || q.erroneos[$0] != nil }
        return VStack(alignment: .leading, spacing: Espacio.s) {
            Text(q.texto).font(.headline).foregroundStyle(Paleta.textoPrincipal).fixedSize(horizontal: false, vertical: true)
            Button { campo = F.idPregunta } label: {
                HStack {
                    Text("Respuesta").foregroundStyle(Paleta.textoSecundario)
                    Spacer()
                    Text(valor.isEmpty ? "?" : valor + (q.unidad.map { " \($0)" } ?? "")).font(.numerica(.title3)).foregroundStyle(Paleta.textoPrincipal)
                }
                .padding(Espacio.m)
                .frame(minHeight: Medidas.tactilMinimo)
                .superficiePulsable(Paleta.superficie, radio: Radio.ficha, borde: campo == F.idPregunta ? Paleta.matematicas : Paleta.borde,
                                    grosor: campo == F.idPregunta ? Trazo.estado : Trazo.fino)
            }
            .buttonStyle(.pulsable)
            .accessibilityLabel(q.texto)
            .accessibilityValue(valor.isEmpty ? "vacía" : valor + (q.unidad.map { " \($0)" } ?? ""))
            .accessibilityIdentifier("campo_pregunta")
            if mal { MarcaError(texto: "La respuesta no es correcta") }
        }
    }

    /// Texto que edita el teclado: la casilla elegida.
    private var textoCampo: Binding<String> {
        Binding {
            r.valores[campo] ?? ""
        } set: { nuevo in
            let id = campo
            actualizar { $0.valores[id] = nuevo }
        }
    }
}
