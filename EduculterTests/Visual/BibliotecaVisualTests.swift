import Foundation
import SwiftUI
import Testing
import UIKit
@testable import Educulter

struct BibliotecaVisualTests {
    @Test(arguments: IDVisual.allCases)
    @MainActor
    func cadaIDProduceUnaImagenEnAmbosTemas(_ id: IDVisual) throws {
        let dibujo = try CatalogoVisual.validar(id: id.rawValue, dibujo: id.muestra)
        #expect(!dibujo.descripcionObservable().isEmpty)
        for tema in [ColorScheme.light, ColorScheme.dark] {
            let vista = DibujoVisualView(dibujo: dibujo, permitePasos: true)
                .environment(\.colorScheme, tema)
                .frame(width: 320)
            let imagen = try #require(ImageRenderer(content: vista).uiImage)
            #expect(imagen.size.width == 320)
            #expect(imagen.size.height > 0)
            let bitmap = try #require(imagen.cgImage)
            #expect(contieneTinta(bitmap))
        }
    }

    private func contieneTinta(_ bitmap: CGImage) -> Bool {
        let lado = 64
        var pixeles = [UInt8](repeating: 0, count: lado * lado * 4)
        return pixeles.withUnsafeMutableBytes { (datos: UnsafeMutableRawBufferPointer) in
            guard let contexto = CGContext(data: datos.baseAddress, width: lado, height: lado,
                                           bitsPerComponent: 8, bytesPerRow: lado * 4,
                                           space: CGColorSpaceCreateDeviceRGB(),
                                           bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return false }
            contexto.draw(bitmap, in: CGRect(x: 0, y: 0, width: CGFloat(lado), height: CGFloat(lado)))
            return stride(from: 3, to: datos.count, by: 4).contains { datos[$0] > 0 }
        }
    }

    @Test
    func describePartesSinDarLaFraccion() {
        let dibujo = DibujoVisual.tira(anchos: [1, 1, 1, 1], tramadas: [0, 1, 2])
        let descripcion = dibujo.descripcionObservable()
        #expect(descripcion.contains("Columnas: 4"))
        #expect(descripcion.contains("columnas con rayas: 1, 2, 3"))
        for respuesta in ["3/4", "¾", "tres cuartos", "0,75", "75 %"] {
            #expect(!descripcion.localizedCaseInsensitiveContains(respuesta))
        }
    }

    @Test
    func lasCotasRetiradasYElReversoNoSeAnuncian() {
        let prisma = DibujoVisual.prisma(ancho: 2.5, fondo: 1.2, alto: 0.8, unidad: "m")
        let tarjeta = DibujoVisual.recuerdo(anverso: "Diptongo", reverso: "Dos vocales en una misma sílaba.")
        #expect(prisma.descripcionObservable().contains("2,5 m"))
        for cota in ["2,5 m", "1,2 m", "0,8 m", "2,4 m³", "2400"] {
            #expect(!prisma.descripcionObservable(cotas: false).contains(cota))
        }
        #expect(tarjeta.descripcionObservable() == "Diptongo")
        #expect(tarjeta.descripcionObservable(paso: true) == "Dos vocales en una misma sílaba.")
    }

    @Test
    func elHuecoDebePertenecerAUnaSolaPieza() {
        let rectangulo = PiezaVisual(id: "marco", vertices: [
            .init(x: 0, y: 0), .init(x: 8, y: 0), .init(x: 8, y: 8), .init(x: 0, y: 8)
        ])
        var circulo = PiezaVisual(id: "hueco", vertices: [.init(x: 4, y: 4)], hueco: true, radio: 2)
        let valido = DibujoVisual.compuesta(ancho: 10, alto: 10, piezas: [rectangulo, circulo], cotas: [])
        #expect(valido.esValido)
        #expect(valido.descripcionObservable().contains("Radio: 2 divisiones"))
        #expect(!valido.descripcionObservable(cotas: false).contains("Radio: 2 divisiones"))
        circulo.vertices = [.init(x: 7, y: 4)]
        let invalido = DibujoVisual.compuesta(ancho: 10, alto: 10, piezas: [rectangulo, circulo], cotas: [])
        #expect(!invalido.esValido)
    }

    @Test
    func noAnunciaLaValidezDeLasRedesNiLaHoraDigital() {
        for red in RedVisual.allCases {
            let descripcion = DibujoVisual.red(red).descripcionObservable()
            #expect(!descripcion.contains("válida"))
            #expect(!descripcion.contains("se pliega"))
        }
        let reloj = DibujoVisual.reloj(hora: 8, minuto: 35)
        #expect(!reloj.descripcionObservable().contains("8:35"))
        #expect(!reloj.descripcionObservable().contains("35 minutos"))
    }

    @Test
    func losParametrosInvalidosProducenUnErrorRecuperable() {
        let invalidos: [DibujoVisual] = [
            .baseDiez(placas: 10, barras: 0, unidades: 0),
            .tira(anchos: [1, 0], tramadas: []),
            .rectangulo(anchos: [1], altos: [1], tramadas: [1]),
            .centesimas(tramadas: [-1]),
            .reparto(grupos: [], fuera: 0),
            .compuesta(ancho: 4, alto: 4, piezas: [PiezaVisual(id: "cruce", vertices: [
                .init(x: 0, y: 0), .init(x: 4, y: 4), .init(x: 0, y: 4), .init(x: 4, y: 0)
            ])], cotas: []),
            .capas(columnas: 2, filas: 2, alturas: [2, 1]),
            .prisma(ancho: .nan, fondo: 3, alto: 4, unidad: "m"),
            .sectores([DatoVisual(etiqueta: "A", valor: 0)]),
            .pictograma(datos: [DatoVisual(etiqueta: "A", valor: 3)], valorPorMarca: 2),
            .dado(cara: 7),
            .ruleta(sectores: 3, destacadas: []),
            .carta(palo: .copas, rango: 8),
            .recta(minimo: .min, maximo: .max, marcas: [0]),
            .cartesiano(limite: .min, puntos: []),
            .angulo(grados: 181, transportador: false),
            .rayoXDuplicado,
            .escena(.tubo, numeroPuerta: 3)
        ]
        for dibujo in invalidos {
            #expect(throws: ErrorVisual.parametrosInvalidos) {
                try CatalogoVisual.validar(id: dibujo.id.rawValue, dibujo: dibujo)
            }
            #expect(dibujo.descripcionObservable() == "Dibujo no disponible")
        }
        #expect(throws: ErrorVisual.idDesconocido) {
            try CatalogoVisual.validar(id: "sin.registrar", dibujo: .dado(cara: 1))
        }
        #expect(throws: ErrorVisual.idIncompatible) {
            try CatalogoVisual.validar(id: IDVisual.reloj.rawValue, dibujo: .dado(cara: 1))
        }
    }

    @Test
    func leeUnaSolicitudPorSuIDEstable() throws {
        let json = #"{"id":"fraccion.tira","dibujo":{"tira":{"anchos":[1,1,1,1],"tramadas":[0,1,2]}},"mostrarCotas":false}"#
        let solicitud = try JSONDecoder().decode(SolicitudVisual.self, from: Data(json.utf8))
        #expect(solicitud.dibujo == IDVisual.tira.muestra)
        #expect(!solicitud.mostrarCotas)
    }

    @Test
    func laBarajaTieneCuarentaCartasYCuatroPalos() {
        let cartas = PaloVisual.allCases.flatMap { palo in
            ((1...7).map { $0 } + [10, 11, 12]).map { DibujoVisual.carta(palo: palo, rango: $0) }
        }
        #expect(cartas.count == 40)
        #expect(cartas.allSatisfy(\.esValido))
        #expect(Set(cartas.map { $0.descripcionObservable() }).count == 40)
    }
}

private extension DibujoVisual {
    static var rayoXDuplicado: Self {
        let palabra = PalabraVisual(id: "uno", texto: "uno")
        return .rayosX([palabra, palabra])
    }
}
