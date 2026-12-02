import SwiftUI

/// El papel usa unidades de dibujo en un plano fijo. El lienzo lo escala de forma uniforme.
struct PapelVisual {
    var ctx: GraphicsContext

    init(_ contexto: GraphicsContext, _ tamano: CGSize) {
        ctx = contexto
        let escala = min(tamano.width / 240, tamano.height / 156)
        ctx.translateBy(x: (tamano.width - 240 * escala) / 2, y: (tamano.height - 156 * escala) / 2)
        ctx.scaleBy(x: escala, y: escala)
    }

    func dibujar(_ dibujo: DibujoVisual, cotas: Bool, progreso: CGFloat, seleccionadas: Set<String>) {
        switch dibujo {
        case let .baseDiez(placas, barras, unidades):
            baseDiez(placas, barras, unidades)
        case let .tira(anchos, tramadas):
            fracciones(anchos, [1], tramadas, caja: CGRect(x: 18, y: 49, width: 204, height: 58))
        case let .rectangulo(anchos, altos, tramadas):
            fracciones(anchos, altos, tramadas, caja: CGRect(x: 18, y: 19, width: 204, height: 118))
        case let .centesimas(tramadas):
            let diez = Array(repeating: 1, count: 10)
            fracciones(diez, diez, tramadas, caja: CGRect(x: 54, y: 12, width: 132, height: 132))
        case let .reparto(grupos, fuera):
            reparto(grupos, fuera)
        case let .compuesta(ancho, alto, piezas, medidas):
            compuesta(ancho, alto, piezas, medidas, cotas && progreso == 0, progreso, seleccionadas)
        case let .capas(columnas, filas, alturas):
            capas(columnas, filas, alturas)
        case let .prisma(ancho, fondo, alto, unidad):
            prisma(ancho, fondo, alto, cotas ? unidad : nil)
        case let .cilindro(radio, altura, unidad):
            cilindro(radio, altura, cotas ? unidad : nil)
        case let .red(red):
            redCubo(red)
        case let .urna(fichas):
            urna(fichas, seleccionadas)
        case let .dado(cara):
            dado(cara)
        case let .ruleta(sectores, destacadas):
            ruleta(sectores, destacadas)
        case let .carta(palo, rango):
            carta(palo, rango)
        case let .recta(minimo, maximo, marcas):
            recta(minimo, maximo, marcas, cotas)
        case let .termometro(minimo, maximo, lectura):
            termometro(minimo, maximo, lectura, cotas)
        case let .cartesiano(limite, puntos):
            cartesiano(limite, puntos, cotas)
        case let .reloj(hora, minuto):
            reloj(hora, minuto, cotas)
        case let .cronologia(inicio, fin, hitos):
            cronologia(inicio, fin, hitos, cotas)
        case let .angulo(grados, transportador):
            angulo(grados, transportador, cotas)
        case let .circunferencia(radio, mostrarRadio, diametro, cuerda):
            circunferencia(radio, mostrarRadio, diametro, cuerda, cotas)
        case let .pitagoras(base, altura, unidad):
            pitagoras(base, altura, cotas ? unidad : nil)
        case let .escena(objeto, numero):
            escena(objeto, numero)
        default:
            break
        }
    }

    func figura(_ camino: Path, trama: TramaVisual = .lisa, relleno: Color = Paleta.superficie,
                borde: CGFloat = 1.15) {
        ctx.fill(camino, with: .color(relleno))
        if trama != .lisa {
            var interior = ctx
            interior.clip(to: camino)
            let caja = camino.boundingRect
            var rayas = Path()
            let paso: CGFloat = 5
            if trama == .punteada {
                for x in stride(from: caja.minX + 2, to: caja.maxX, by: paso) {
                    for y in stride(from: caja.minY + 2, to: caja.maxY, by: paso) {
                        rayas.addEllipse(in: CGRect(x: x, y: y, width: 1.1, height: 1.1))
                    }
                }
                interior.fill(rayas, with: .color(Paleta.contorno))
            } else {
                for x in stride(from: caja.minX - caja.height, to: caja.maxX + caja.height, by: paso) {
                    rayas.move(to: CGPoint(x: x, y: caja.minY))
                    rayas.addLine(to: CGPoint(x: x + caja.height, y: caja.maxY))
                    if trama == .cruzada {
                        rayas.move(to: CGPoint(x: x, y: caja.maxY))
                        rayas.addLine(to: CGPoint(x: x + caja.height, y: caja.minY))
                    }
                }
                interior.stroke(rayas, with: .color(Paleta.contorno), lineWidth: 0.7)
            }
        }
        ctx.stroke(camino, with: .color(Paleta.contorno), lineWidth: borde)
    }

    func texto(_ texto: String, _ punto: CGPoint, tamano: CGFloat = 12, ancla: UnitPoint = .center) {
        ctx.draw(Text(verbatim: texto).font(.system(size: tamano, weight: .semibold))
            .foregroundStyle(Paleta.textoPrincipal), at: punto, anchor: ancla)
    }

    func rotulo(_ valor: String, _ punto: CGPoint) {
        let mensaje = ctx.resolve(Text(verbatim: valor).font(.system(size: 10, weight: .semibold))
            .foregroundStyle(Paleta.textoPrincipal))
        let medida = mensaje.measure(in: CGSize(width: 185, height: 24))
        let caja = CGRect(x: punto.x - medida.width / 2 - 3, y: punto.y - medida.height / 2 - 1,
                          width: medida.width + 6, height: medida.height + 2)
        ctx.fill(Path(roundedRect: caja, cornerRadius: 2), with: .color(Paleta.fondo))
        ctx.draw(mensaje, at: punto)
    }

    func linea(_ puntos: [CGPoint], grosor: CGFloat = 1.15, discontinua: Bool = false, color: Color = Paleta.contorno) {
        ctx.stroke(poli(puntos, cerrar: false), with: .color(color),
                   style: StrokeStyle(lineWidth: grosor, lineCap: .round, lineJoin: .round,
                                      dash: discontinua ? [3, 3] : []))
    }

    func cota(_ a: CGPoint, _ b: CGPoint, _ etiqueta: String) {
        let dx = b.x - a.x, dy = b.y - a.y
        let longitud = hypot(dx, dy)
        guard longitud > 0 else { return }
        let marca = CGPoint(x: -dy / longitud * 3, y: dx / longitud * 3)
        linea([a, b], discontinua: true)
        for p in [a, b] {
            linea([p - marca, p + marca])
        }
        rotulo(etiqueta, (a + b) * 0.5)
    }

    func elipse(_ centro: CGPoint, _ ancho: CGFloat, _ alto: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: centro.x - ancho / 2, y: centro.y - alto / 2, width: ancho, height: alto))
    }

    func disco(_ centro: CGPoint, radio: CGFloat = 2.5) {
        ctx.fill(elipse(centro, radio * 2, radio * 2), with: .color(Paleta.contorno))
    }

    private func fracciones(_ anchos: [Int], _ altos: [Int], _ trama: Set<Int>, caja: CGRect) {
        let horizontal = caja.width / CGFloat(anchos.reduce(0, +))
        let vertical = caja.height / CGFloat(altos.reduce(0, +))
        var y = caja.minY
        for (fila, pesoY) in altos.enumerated() {
            var x = caja.minX
            for (columna, pesoX) in anchos.enumerated() {
                let w = CGFloat(pesoX) * horizontal, h = CGFloat(pesoY) * vertical
                let marcada = trama.contains(fila * anchos.count + columna)
                figura(Path(CGRect(x: x, y: y, width: w, height: h)),
                       trama: marcada ? .diagonal : .lisa,
                       relleno: marcada ? Paleta.lengua : Paleta.superficie, borde: 0.65)
                x += w
            }
            y += CGFloat(pesoY) * vertical
        }
    }

    private func baseDiez(_ placas: Int, _ barras: Int, _ unidades: Int) {
        for (columna, entrada) in [(placas, "Placas"), (barras, "Barras"), (unidades, "Unidades")].enumerated() {
            let inicio = CGFloat(columna) * 76 + 9
            texto(entrada.1, CGPoint(x: inicio + 34, y: 19), tamano: 11)
            for i in 0..<entrada.0 {
                let x = inicio + CGFloat(i % 3) * 23, y = 31 + CGFloat(i / 3) * 29
                let columnas = columna == 0 ? 10 : 1
                let filas = columna == 2 ? 1 : 10
                let lado: CGFloat = 1.9
                let caja = CGRect(x: x + (23 - CGFloat(columnas) * lado) / 2, y: y,
                                  width: CGFloat(columnas) * lado, height: CGFloat(filas) * lado)
                figura(Path(caja), relleno: Paleta.lengua, borde: 0.55)
                for c in 1..<columnas {
                    let x = caja.minX + CGFloat(c) * lado
                    linea([CGPoint(x: x, y: caja.minY), CGPoint(x: x, y: caja.maxY)], grosor: 0.25)
                }
                for f in 1..<filas {
                    let y = caja.minY + CGFloat(f) * lado
                    linea([CGPoint(x: caja.minX, y: y), CGPoint(x: caja.maxX, y: y)], grosor: 0.25)
                }
            }
        }
    }

    private func reparto(_ grupos: [Int], _ fuera: Int) {
        let cajas = grupos + [fuera]
        for (i, cantidad) in cajas.enumerated() {
            let x = 8 + CGFloat(i % 4) * 57, y = 14 + CGFloat(i / 4) * 67
            figura(Path(roundedRect: CGRect(x: x, y: y, width: 52, height: 58), cornerRadius: 6),
                   trama: i == grupos.count ? .punteada : .lisa)
            texto(i == grupos.count ? "Fuera" : "\(i + 1)", CGPoint(x: x + 26, y: y + 11), tamano: 10)
            for n in 0..<cantidad {
                disco(CGPoint(x: x + 11 + CGFloat(n % 4) * 10, y: y + 23 + CGFloat(n / 4) * 10), radio: 3)
            }
        }
    }

    private func compuesta(_ ancho: Int, _ alto: Int, _ piezas: [PiezaVisual], _ cotas: [CotaVisual],
                           _ conCotas: Bool, _ progreso: CGFloat, _ seleccionadas: Set<String>) {
        let escala = min(198 / CGFloat(ancho), 110 / CGFloat(alto))
        let origen = CGPoint(x: 120 - CGFloat(ancho) * escala / 2, y: 78 - CGFloat(alto) * escala / 2)
        func punto(_ p: PuntoVisual) -> CGPoint {
            origen + CGPoint(x: CGFloat(p.x) * escala, y: CGFloat(p.y) * escala)
        }
        for x in 0...ancho {
            linea([punto(.init(x: x, y: 0)), punto(.init(x: x, y: alto))], grosor: 0.5, color: Paleta.borde)
        }
        for y in 0...alto {
            linea([punto(.init(x: 0, y: y)), punto(.init(x: ancho, y: y))], grosor: 0.5, color: Paleta.borde)
        }
        let huecos = piezas.filter(\.hueco)
        for (i, pieza) in piezas.filter({ !$0.hueco }).enumerated() {
            let t = pieza.traslado ?? PuntoVisual(x: 0, y: 0)
            let desplazamiento = CGPoint(x: CGFloat(t.x) * escala * progreso,
                                         y: CGFloat(t.y) * escala * progreso)
            let vertices = pieza.vertices.map { punto($0) + desplazamiento }
            let camino = poli(vertices)
            let aberturas = huecos.filter { contieneHueco($0, en: pieza) }.map { hueco in
                let puntos = hueco.vertices.map { punto($0) + desplazamiento }
                if let radio = hueco.radio, let centro = puntos.first {
                    let diametro = CGFloat(radio) * escala * 2
                    return elipse(centro, diametro, diametro)
                }
                return poli(puntos)
            }
            // Se enmascara la tinta de la pieza para que el hueco deje ver la malla.
            var sinHuecos = camino
            for abertura in aberturas { sinHuecos.addPath(abertura) }
            var interior = self
            if !aberturas.isEmpty { interior.ctx.clip(to: sinHuecos, style: FillStyle(eoFill: true)) }
            interior.figura(camino, trama: pieza.trama, relleno: Paleta.superficie, borde: 0.75)
            ctx.stroke(camino, with: .color(Paleta.contorno), lineWidth: seleccionadas.contains(pieza.id) ? 2.6 : 1.15)
            for abertura in aberturas {
                ctx.stroke(abertura, with: .color(Paleta.contorno), style: StrokeStyle(lineWidth: 1.2, dash: [3, 3]))
            }
            let b = camino.boundingRect
            let candidatos = [CGPoint(x: b.midX, y: b.midY)] + vertices.map {
                ($0 + CGPoint(x: b.midX, y: b.midY)) * 0.5
            }
            if let centro = candidatos.first(where: { sinHuecos.contains($0, eoFill: true) }) {
                rotulo("\(i + 1)", centro)
            }
        }
        if conCotas {
            for marca in cotas {
                cota(punto(marca.desde), punto(marca.hasta), textoCota(marca))
            }
            for hueco in huecos {
                if let radio = hueco.radio, let origen = hueco.vertices.first {
                    let centro = punto(origen)
                    linea([centro, centro + CGPoint(x: CGFloat(radio) * escala, y: 0)], discontinua: true)
                    rotulo("r: \(radio)", centro + CGPoint(x: 0, y: -8))
                }
            }
        }
    }

    private func capas(_ columnas: Int, _ filas: Int, _ alturas: [Int]) {
        let maximo = alturas.max() ?? 1
        let proyectar = proyeccion(Double(columnas), Double(filas), Double(maximo))
        for f in (0..<filas).reversed() {
            for c in 0..<columnas {
                for a in 0..<alturas[f * columnas + c] {
                    caja3D(CGFloat(c), CGFloat(f), CGFloat(a), 1, 1, 1, proyectar: proyectar)
                }
            }
        }
    }

    private func prisma(_ ancho: Double, _ fondo: Double, _ alto: Double, _ unidad: String?) {
        let proyectar = proyeccion(ancho, fondo, alto)
        let x = CGFloat(ancho), y = CGFloat(fondo), z = CGFloat(alto)
        caja3D(0, 0, 0, x, y, z, proyectar: proyectar)
        if let unidad {
            let origen = proyectar(0, 0, 0)
            cota(origen, proyectar(x, 0, 0), medida(ancho, unidad))
            cota(proyectar(x, 0, 0), proyectar(x, y, 0), medida(fondo, unidad))
            cota(origen, proyectar(0, 0, z), medida(alto, unidad))
        }
    }

    private func proyeccion(_ ancho: Double, _ fondo: Double, _ alto: Double) -> (CGFloat, CGFloat, CGFloat) -> CGPoint {
        let w = CGFloat(ancho), d = CGFloat(fondo), h = CGFloat(alto)
        let escala = min(180 / ((w + d) * 0.866), 112 / ((w + d) * 0.5 + h))
        let origen = CGPoint(x: 120 - (w - d) * 0.866 * escala / 2,
                             y: 78 + (h - (w + d) * 0.5) * escala / 2 + d * escala * 0.5)
        return { x, y, z in
            origen + CGPoint(x: (x - y) * 0.866 * escala, y: (x * 0.5 - y * 0.5 - z) * escala)
        }
    }

    private func caja3D(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat, _ d: CGFloat, _ h: CGFloat,
                        proyectar p: (CGFloat, CGFloat, CGFloat) -> CGPoint) {
        let a = p(x, y, z), b = p(x+w, y, z), c = p(x+w, y+d, z)
        let aa = p(x, y, z+h), bb = p(x+w, y, z+h), cc = p(x+w, y+d, z+h), dd = p(x, y+d, z+h)
        figura(poli([a, b, bb, aa]), relleno: Paleta.superficie)
        figura(poli([b, c, cc, bb]), trama: .diagonal, relleno: Paleta.lenguaTinte)
        figura(poli([aa, bb, cc, dd]), relleno: Paleta.lengua)
    }

    private func cilindro(_ radio: Double, _ altura: Double, _ unidad: String?) {
        let escala = min(150 / (CGFloat(radio) * 2), 116 / (CGFloat(altura) + CGFloat(radio) * 0.66))
        let r = CGFloat(radio) * escala, h = CGFloat(altura) * escala
        let altoElipse = r * 0.66
        let arriba = CGPoint(x: 120, y: 78 - h / 2), abajo = CGPoint(x: 120, y: 78 + h / 2)
        var cuerpo = Path()
        cuerpo.move(to: CGPoint(x: arriba.x - r, y: arriba.y))
        cuerpo.addLine(to: CGPoint(x: abajo.x - r, y: abajo.y))
        cuerpo.addQuadCurve(to: CGPoint(x: abajo.x + r, y: abajo.y),
                            control: CGPoint(x: abajo.x, y: abajo.y + altoElipse))
        cuerpo.addLine(to: CGPoint(x: arriba.x + r, y: arriba.y))
        cuerpo.closeSubpath()
        figura(cuerpo, trama: .diagonal)
        figura(elipse(arriba, 2 * r, altoElipse), relleno: Paleta.lengua)
        if let unidad {
            cota(arriba, arriba + CGPoint(x: r, y: 0), "r: \(medida(radio, unidad))")
            cota(arriba + CGPoint(x: r + 10, y: 0), abajo + CGPoint(x: r + 10, y: 0), medida(altura, unidad))
        }
    }

    private func redCubo(_ red: RedVisual) {
        let puntos = red.celdas
        let w = CGFloat((puntos.map(\.x).max() ?? 0) + 1), h = CGFloat((puntos.map(\.y).max() ?? 0) + 1)
        let paso = min(204 / w, 114 / h)
        let x = 120 - w * paso / 2, y = 78 - h * paso / 2
        for punto in puntos {
            figura(Path(CGRect(x: x + CGFloat(punto.x) * paso, y: y + CGFloat(punto.y) * paso,
                               width: paso, height: paso)))
        }
    }
}

func poli(_ puntos: [CGPoint], cerrar: Bool = true) -> Path {
    var path = Path()
    guard let primero = puntos.first else { return path }
    path.move(to: primero)
    path.addLines(Array(puntos.dropFirst()))
    if cerrar { path.closeSubpath() }
    return path
}

func medida(_ valor: Double, _ unidad: String) -> String {
    let cifra = valor.formatted(.number.precision(.fractionLength(0...3)).locale(Locale(identifier: "es_ES")))
    return unidad.isEmpty ? cifra : "\(cifra) \(unidad)"
}

func textoCota(_ cota: CotaVisual) -> String {
    let largo = hypot(Double(cota.desde.x - cota.hasta.x), Double(cota.desde.y - cota.hasta.y))
    let rotulo: String
    if largo.rounded() == largo {
        rotulo = String(Int(largo))
    } else {
        let dx = cota.desde.x - cota.hasta.x, dy = cota.desde.y - cota.hasta.y
        rotulo = "√\(dx * dx + dy * dy)"
    }
    return cota.unidad.isEmpty ? rotulo : "\(rotulo) \(cota.unidad)"
}

func + (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x + b.x, y: a.y + b.y) }
func - (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x - b.x, y: a.y - b.y) }
func * (a: CGPoint, escala: CGFloat) -> CGPoint { CGPoint(x: a.x * escala, y: a.y * escala) }
