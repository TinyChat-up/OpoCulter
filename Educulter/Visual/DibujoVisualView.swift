import Charts
import SwiftUI

/// La respuesta del ejercicio pertenece al motor. La vista solo recibe su estímulo.
struct DibujoVisualView: View {
    let dibujo: DibujoVisual
    var mostrarCotas = true
    var permitePasos = false
    var seleccionadas: Set<String> = []
    var alTocar: ((String) -> Void)? = nil

    @State private var paso = false
    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento

    var body: some View {
        if dibujo.esValido {
            VStack(alignment: .leading, spacing: Espacio.s) {
                contenido
                if permitePasos && admitePaso {
                    Button(action: cambiarPaso) {
                        Text(tituloPaso)
                            .frame(minWidth: Medidas.tactilMinimo, minHeight: Medidas.tactilMinimo)
                    }
                    .buttonStyle(.bordered)
                }
            }
            .onChange(of: dibujo) { _, _ in paso = false }
        } else {
            Label("Dibujo no disponible", systemImage: "exclamationmark.triangle")
        }
    }

    private var admitePaso: Bool {
        switch dibujo {
        case .recuerdo: true
        case let .compuesta(_, _, piezas, _): piezas.contains { $0.traslado != nil }
        default: false
        }
    }

    private var tituloPaso: LocalizedStringKey {
        if case .recuerdo = dibujo { return paso ? "Ver anverso" : "Ver reverso" }
        return paso ? "Volver al inicio" : "Ver paso"
    }

    private func cambiarPaso() {
        withAnimation(reducirMovimiento ? nil : .easeInOut(duration: 0.25)) { paso.toggle() }
    }

    @ViewBuilder private var contenido: some View {
        switch dibujo {
        case let .barras(datos):
            grafico(datos, tipo: .barras)
        case let .sectores(datos):
            grafico(datos, tipo: .sectores)
        case let .lineas(datos):
            grafico(datos, tipo: .lineas)
        case let .pictograma(datos, escala):
            marcas(datos, escala: escala)
        case let .recuento(datos):
            marcas(datos, escala: nil)
        case let .silabas(palabras), let .vocales(palabras), let .rayosX(palabras):
            fichas(palabras)
        case let .compuesta(_, _, piezas, _):
            lienzo
            if alTocar != nil {
                fichas(piezas.filter { !$0.hueco }.enumerated().map { indice, pieza in
                    PalabraVisual(id: pieza.id, texto: "Pieza \(indice + 1)", capas: [pieza.trama])
                })
            }
        case let .urna(fichasUrna):
            lienzo
            if alTocar != nil {
                fichas(fichasUrna.map { PalabraVisual(id: $0.id, texto: $0.rotulo, capas: [$0.trama]) })
            }
        case let .cronologia(_, _, hitos):
            lienzo
            flujo(hitos.indices) { i in
                let hito = hitos[i]
                Text(verbatim: mostrarCotas ? "\(letra(i)) · \(hito.etiqueta) · \(hito.valor)" : "\(letra(i)) · \(hito.etiqueta)")
                    .font(.footnote)
            }
            .accessibilityHidden(true)
        case let .recuerdo(anverso, reverso):
            Text(permitePasos && paso ? reverso : anverso)
                .font(.exhibicion(.title3))
                .frame(maxWidth: .infinity, minHeight: 92)
                .padding(Espacio.m)
                .background(Paleta.superficie, in: RoundedRectangle(cornerRadius: Radio.tarjeta))
                .contornoTinta(radio: Radio.tarjeta)
                .transition(.opacity)
                .id(paso)
        case let .pareja(texto, puerto):
            ficha(PalabraVisual(id: puerto, texto: texto))
        case let .dinero(centimos):
            flujo(centimos.indices) { i in
                Text(formatoEuros(centimos[i]))
                    .font(.numerica(.body))
                    .padding(Espacio.s)
                    .background(Paleta.superficie, in: RoundedRectangle(cornerRadius: Radio.celda))
                    .contornoTinta(radio: Radio.celda, color: Paleta.contorno)
            }
        default:
            lienzo
        }
    }

    private var lienzo: some View {
        LienzoVisual(dibujo: dibujo, cotas: mostrarCotas, seleccionadas: seleccionadas,
                     progreso: permitePasos && paso ? 1 : 0)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: dibujo.descripcionObservable(cotas: mostrarCotas, paso: permitePasos && paso)))
    }

    private func fichas(_ palabras: [PalabraVisual]) -> some View {
        FlujoVisual {
            ForEach(palabras) { palabra in ficha(palabra) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private func ficha(_ palabra: PalabraVisual) -> some View {
        let activa = seleccionadas.contains(palabra.id)
        let etiquetas = palabra.capas.map(\.nombre).joined(separator: ", ")
        let etiquetaAccesible = etiquetas.isEmpty ? palabra.texto : "\(palabra.texto), \(etiquetas)"
        let etiqueta = HStack(spacing: Espacio.xs) {
            Text(verbatim: palabra.texto)
                .fixedSize(horizontal: false, vertical: true)
            if case let .pareja(_, puerto) = dibujo {
                Text(verbatim: puerto).font(.caption.monospaced())
                    .padding(4)
                    .contornoTinta(radio: Radio.celda)
            }
        }
        .padding(.horizontal, Espacio.s)
        .frame(minWidth: Medidas.tactilMinimo, minHeight: Medidas.tactilMinimo)
        .padding(.bottom, palabra.capas.isEmpty ? 0 : 6)
        .background(activa ? Paleta.lenguaTinte : Paleta.superficie, in: RoundedRectangle(cornerRadius: Radio.celda))
        .contornoTinta(radio: Radio.celda, grosor: activa ? Trazo.estado : Trazo.fino, color: Paleta.contorno)
        .overlay(alignment: .bottom) {
            VStack(spacing: 2) {
                ForEach(palabra.capas.indices, id: \.self) { i in
                    let trazo = palabra.capas[i]
                    if trazo != .lisa {
                        Rectangle().fill(Paleta.contorno)
                            .frame(height: 1.5)
                            .mask {
                                Canvas { ctx, tam in
                                    var linea = Path()
                                    linea.move(to: CGPoint(x: 0, y: tam.height / 2))
                                    linea.addLine(to: CGPoint(x: tam.width, y: tam.height / 2))
                                    let dash: [CGFloat] = trazo == .punteada ? [1, 3] : trazo == .diagonal ? [5, 3] : [5, 2, 1, 2]
                                    ctx.stroke(linea, with: .color(.white), style: StrokeStyle(lineWidth: 2, dash: dash))
                                }
                            }
                    }
                }
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 3)
            .accessibilityHidden(true)
        }
        .contentShape(Rectangle())

        if let alTocar {
            Button { alTocar(palabra.id) } label: { etiqueta }
                .buttonStyle(.plain)
                .accessibilityIdentifier(palabra.id)
                .accessibilityLabel(Text(verbatim: etiquetaAccesible + textoPuerto))
                .accessibilityAddTraits(activa ? .isSelected : [])
        } else {
            etiqueta.accessibilityLabel(Text(verbatim: etiquetaAccesible + textoPuerto))
        }
    }

    private var textoPuerto: String {
        if case let .pareja(_, puerto) = dibujo { return ", puerto \(puerto)" }
        return ""
    }

    private enum TipoGrafico { case barras, sectores, lineas }

    private func grafico(_ datos: [DatoVisual], tipo: TipoGrafico) -> some View {
        VStack(alignment: .leading, spacing: Espacio.s) {
            Chart(datos.indices, id: \.self) { i in
                let dato = datos[i]
                let categoria = String(i + 1)
                switch tipo {
                case .barras:
                    BarMark(x: .value("Categoría", categoria), y: .value("Cantidad", dato.valor))
                        .foregroundStyle(Paleta.matematicas)
                        .annotation(position: .top) {
                            if mostrarCotas { Text(dato.valor, format: .number).font(.caption) }
                        }
                case .sectores:
                    SectorMark(angle: .value("Cantidad", dato.valor))
                        .foregroundStyle(Paleta.pares[i % Paleta.pares.count])
                        .annotation(position: .overlay) {
                            Text(i + 1, format: .number)
                                .font(.caption2.weight(.semibold))
                                .padding(3)
                                .background(Paleta.fondo, in: Circle())
                        }
                case .lineas:
                    LineMark(x: .value("Categoría", categoria), y: .value("Cantidad", dato.valor))
                        .foregroundStyle(Paleta.matematicasTinta)
                    PointMark(x: .value("Categoría", categoria), y: .value("Cantidad", dato.valor))
                        .symbol(.square)
                        .foregroundStyle(Paleta.matematicasTinta)
                }
            }
            .chartYScale(domain: 0...max(1, (datos.map(\.valor).max() ?? 0) * 12 / 10 + 1))
            .frame(height: 152)
            .accessibilityHidden(true)
            flujo(datos.indices) { i in
                let categoria = "\(i + 1). \(datos[i].etiqueta)"
                Text(verbatim: mostrarCotas ? "\(categoria) · \(datos[i].valor)" : categoria)
                    .font(.footnote)
            }
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: dibujo.descripcionObservable(cotas: mostrarCotas)))
    }

    private func marcas(_ datos: [DatoVisual], escala: Int?) -> some View {
        VStack(alignment: .leading, spacing: Espacio.s) {
            if let escala { Text("Cada marca representa \(escala)").font(.footnote) }
            ForEach(datos, id: \.etiqueta) { dato in
                VStack(alignment: .leading, spacing: Espacio.xs) {
                    Text(verbatim: dato.etiqueta).font(.subheadline)
                    if let escala {
                        flujo(0..<(dato.valor / escala)) { _ in
                            DiamondVisual()
                                .fill(Paleta.matematicasTinta)
                                .frame(width: 14, height: 14)
                        }
                    } else {
                        flujo(0..<((dato.valor + 4) / 5)) { grupo in
                            MarcaRecuentoVisual(cantidad: min(5, dato.valor - grupo * 5))
                                .stroke(Paleta.contorno, lineWidth: 1.5)
                                .frame(width: 26, height: 18)
                        }
                    }
                    if dato.valor == 0 { Text("Sin marcas").font(.footnote) }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: dibujo.descripcionObservable(cotas: mostrarCotas)))
    }

    private func flujo<C: View>(_ rango: Range<Int>, @ViewBuilder contenido: (Int) -> C) -> some View {
        FlujoVisual { ForEach(rango, id: \.self, content: contenido) }
    }
}

private struct LienzoVisual: View, Animatable {
    let dibujo: DibujoVisual
    let cotas: Bool
    let seleccionadas: Set<String>
    var progreso: CGFloat

    var animatableData: CGFloat {
        get { progreso }
        set { progreso = newValue }
    }

    var body: some View {
        Canvas { contexto, espacio in
            PapelVisual(contexto, espacio).dibujar(dibujo, cotas: cotas, progreso: progreso, seleccionadas: seleccionadas)
        }
        .aspectRatio(240.0 / 156, contentMode: .fit)
        .frame(maxWidth: .infinity)
    }
}

private struct FlujoVisual: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        medir(ancho: proposal.width ?? .infinity, subviews: subviews).tamano
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let resultado = medir(ancho: bounds.width, subviews: subviews)
        for (vista, marco) in zip(subviews, resultado.marcos) {
            vista.place(at: CGPoint(x: bounds.minX + marco.minX, y: bounds.minY + marco.minY),
                        anchor: .topLeading, proposal: ProposedViewSize(marco.size))
        }
    }

    private func medir(ancho: CGFloat, subviews: Subviews) -> (tamano: CGSize, marcos: [CGRect]) {
        let espacio: CGFloat = Espacio.s
        var x: CGFloat = 0, y: CGFloat = 0, altoFila: CGFloat = 0, usado: CGFloat = 0
        var marcos: [CGRect] = []
        for vista in subviews {
            let ideal = vista.sizeThatFits(.unspecified)
            let limite = min(ancho, ideal.width)
            let tamano = vista.sizeThatFits(ProposedViewSize(width: limite, height: nil))
            if x > 0 && x + tamano.width > ancho {
                y += altoFila + espacio
                x = 0
                altoFila = 0
            }
            marcos.append(CGRect(x: x, y: y, width: tamano.width, height: tamano.height))
            usado = max(usado, x + tamano.width)
            x += tamano.width + espacio
            altoFila = max(altoFila, tamano.height)
        }
        return (CGSize(width: usado, height: y + altoFila), marcos)
    }
}

private struct DiamondVisual: Shape {
    func path(in r: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: r.midX, y: r.minY))
        path.addLines([CGPoint(x: r.maxX, y: r.midY), CGPoint(x: r.midX, y: r.maxY),
                       CGPoint(x: r.minX, y: r.midY)])
        path.closeSubpath()
        return path
    }
}

private struct MarcaRecuentoVisual: Shape {
    var cantidad: Int

    func path(in r: CGRect) -> Path {
        var path = Path()
        for i in 0..<min(cantidad, 4) {
            let x = r.minX + CGFloat(i + 1) * r.width / 5
            path.move(to: CGPoint(x: x, y: r.minY + 1))
            path.addLine(to: CGPoint(x: x, y: r.maxY - 1))
        }
        if cantidad == 5 {
            path.move(to: CGPoint(x: r.minX + 1, y: r.maxY - 3))
            path.addLine(to: CGPoint(x: r.maxX - 1, y: r.minY + 3))
        }
        return path
    }
}

func formatoEuros(_ centimos: Int) -> String {
    (Decimal(centimos) / 100).formatted(.currency(code: "EUR").locale(Locale(identifier: "es_ES")))
}
