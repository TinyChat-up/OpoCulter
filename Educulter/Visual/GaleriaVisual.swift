import SwiftUI

extension IDVisual {
    var muestra: DibujoVisual {
        let datos = [
            DatoVisual(etiqueta: "Lunes", valor: 6),
            DatoVisual(etiqueta: "Martes", valor: 4),
            DatoVisual(etiqueta: "Miércoles", valor: 8)
        ]
        switch self {
        case .baseDiez: return .baseDiez(placas: 2, barras: 4, unidades: 3)
        case .tira: return .tira(anchos: [1, 1, 1, 1], tramadas: [0, 1, 2])
        case .rectangulo: return .rectangulo(anchos: [2, 1, 2], altos: [1, 2], tramadas: [0, 3])
        case .centesimas: return .centesimas(tramadas: Set(0..<36))
        case .reparto: return .reparto(grupos: [4, 4, 4], fuera: 2)
        case .compuesta:
            return .compuesta(ancho: 12, alto: 9, piezas: [
                PiezaVisual(id: "cuerpo", vertices: [.init(x: 1, y: 1), .init(x: 7, y: 1),
                                                    .init(x: 7, y: 7), .init(x: 1, y: 7)], trama: .diagonal),
                PiezaVisual(id: "punta", vertices: [.init(x: 7, y: 1), .init(x: 7, y: 7), .init(x: 10, y: 7)],
                            trama: .punteada, traslado: .init(x: 1, y: 1)),
                PiezaVisual(id: "ventana", vertices: [.init(x: 3, y: 4)], hueco: true, radio: 1)
            ], cotas: [CotaVisual(desde: .init(x: 1, y: 0), hasta: .init(x: 7, y: 0), unidad: "cm")])
        case .capas: return .capas(columnas: 3, filas: 2, alturas: [2, 2, 1, 1, 2, 0])
        case .prisma: return .prisma(ancho: 4, fondo: 3, alto: 2, unidad: "cm")
        case .cilindro: return .cilindro(radio: 3, altura: 5, unidad: "cm")
        case .red: return .red(.cruz)
        case .barras: return .barras(datos)
        case .sectores: return .sectores(datos)
        case .lineas: return .lineas(datos)
        case .pictograma: return .pictograma(datos: datos, valorPorMarca: 2)
        case .recuento: return .recuento(datos)
        case .urna:
            return .urna([FichaVisual(id: "a", rotulo: "A", trama: .lisa),
                          FichaVisual(id: "b", rotulo: "B", trama: .diagonal),
                          FichaVisual(id: "c", rotulo: "C", trama: .punteada)])
        case .dado: return .dado(cara: 5)
        case .ruleta: return .ruleta(sectores: 7, destacadas: [0, 3])
        case .carta: return .carta(palo: .espadas, rango: 10)
        case .recta: return .recta(minimo: -5, maximo: 5, marcas: [-3, 2])
        case .termometro: return .termometro(minimo: -12, maximo: 12, lectura: -4)
        case .cartesiano: return .cartesiano(limite: 4, puntos: [.init(x: -3, y: 2), .init(x: 1, y: -3)])
        case .reloj: return .reloj(hora: 8, minuto: 35)
        case .cronologia:
            return .cronologia(inicio: 1450, fin: 1900, hitos: [
                DatoVisual(etiqueta: "Cervantes", valor: 1547),
                DatoVisual(etiqueta: "Bécquer", valor: 1836)
            ])
        case .angulo: return .angulo(grados: 65, transportador: true)
        case .circunferencia: return .circunferencia(radio: 5, mostrarRadio: true, diametro: true, cuerda: true)
        case .pitagoras: return .pitagoras(base: 4, altura: 3, unidad: "cm")
        case .dinero: return .dinero(centimos: [75, 120, 500])
        case .silabas:
            return .silabas([PalabraVisual(id: "1", texto: "ven"),
                             PalabraVisual(id: "2", texto: "ta", capas: [.diagonal]),
                             PalabraVisual(id: "3", texto: "na")])
        case .vocales:
            return .vocales([PalabraVisual(id: "1", texto: "a"),
                             PalabraVisual(id: "2", texto: "é", capas: [.punteada])])
        case .rayosX:
            return .rayosX([PalabraVisual(id: "1", texto: "La", capas: [.diagonal]),
                            PalabraVisual(id: "2", texto: "luz", capas: [.diagonal]),
                            PalabraVisual(id: "3", texto: "ilumina", capas: [.cruzada]),
                            PalabraVisual(id: "4", texto: "el", capas: [.cruzada, .punteada]),
                            PalabraVisual(id: "5", texto: "puerto.", capas: [.cruzada, .punteada])])
        case .escena: return .escena(.puerta, numeroPuerta: 12)
        case .recuerdo: return .recuerdo(anverso: "Diptongo", reverso: "Dos vocales en una misma sílaba.")
        case .pareja: return .pareja(texto: "Superficie", puerto: "A")
        }
    }
}

struct GaleriaVisual: View {
    private let columnas = [GridItem(.adaptive(minimum: 150), spacing: Espacio.m, alignment: .top)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columnas, alignment: .leading, spacing: Espacio.m) {
                ForEach(IDVisual.allCases) { id in
                    tarjeta(id.rawValue, id.muestra)
                }
                ForEach(ObjetoVisual.allCases, id: \.self) { objeto in
                    tarjeta(objeto.nombre, .escena(objeto, numeroPuerta: nil))
                }
                ForEach(RedVisual.allCases, id: \.self) { red in
                    tarjeta(red.rawValue, .red(red))
                }
            }
            .padding(Espacio.m)
        }
        .background(Paleta.fondo)
        .foregroundStyle(Paleta.textoPrincipal)
    }

    private func tarjeta(_ titulo: String, _ dibujo: DibujoVisual) -> some View {
        VStack(alignment: .leading, spacing: Espacio.s) {
            Text(verbatim: titulo).font(.footnote.weight(.semibold))
            DibujoVisualView(dibujo: dibujo, permitePasos: true)
        }
        .padding(Espacio.s)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Paleta.superficie, in: RoundedRectangle(cornerRadius: Radio.ficha))
        .contornoTinta(radio: Radio.ficha)
    }
}

#Preview("Biblioteca · claro") {
    GaleriaVisual().preferredColorScheme(.light)
}

#Preview("Biblioteca · oscuro") {
    GaleriaVisual().preferredColorScheme(.dark)
}
