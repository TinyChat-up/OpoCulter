import SwiftUI

extension PapelVisual {
    func urna(_ fichas: [FichaVisual], _ seleccionadas: Set<String>) {
        figura(poli([p(47, 22), p(193, 22), p(180, 138), p(60, 138)]))
        linea([p(43, 22), p(197, 22)], grosor: 2)
        for (i, ficha) in fichas.enumerated() {
            let centro = p(75 + CGFloat(i % 4) * 30, 43 + CGFloat(i / 4) * 35)
            figura(elipse(centro, 26, 26), trama: ficha.trama, relleno: Paleta.lenguaTinte,
                   borde: seleccionadas.contains(ficha.id) ? 2.6 : 1.15)
            rotulo(ficha.rotulo, centro)
        }
    }

    func dado(_ cara: Int) {
        figura(Path(roundedRect: CGRect(x: 62, y: 20, width: 116, height: 116), cornerRadius: 16))
        if !cara.isMultiple(of: 2) { disco(p(120, 78), radio: 7) }
        if cara >= 2 {
            disco(p(90, 48), radio: 7)
            disco(p(150, 108), radio: 7)
        }
        if cara >= 4 {
            disco(p(90, 108), radio: 7)
            disco(p(150, 48), radio: 7)
        }
        if cara == 6 {
            disco(p(90, 78), radio: 7)
            disco(p(150, 78), radio: 7)
        }
    }

    func ruleta(_ cantidad: Int, _ destacadas: Set<Int>) {
        let centro = p(120, 78)
        for i in 0..<cantidad {
            let desde = -90 + Double(i) * 360 / Double(cantidad)
            let hasta = -90 + Double(i + 1) * 360 / Double(cantidad)
            var sector = Path()
            sector.move(to: centro)
            sector.addArc(center: centro, radius: 65, startAngle: .degrees(desde), endAngle: .degrees(hasta), clockwise: false)
            sector.closeSubpath()
            let marcada = destacadas.contains(i)
            figura(sector, trama: marcada ? .diagonal : .lisa, relleno: marcada ? Paleta.lengua : Paleta.superficie)
            rotulo("\(i + 1)", polar(centro, 43, (desde + hasta) / 2))
        }
        disco(centro, radio: 3)
    }

    func carta(_ palo: PaloVisual, _ rango: Int) {
        let centro = p(120, 75)
        figura(Path(roundedRect: CGRect(x: 75, y: 12, width: 90, height: 132), cornerRadius: 8))
        texto("\(rango)", p(88, 26), tamano: 12)
        let simbolo: Path = switch palo {
        case .oros: elipse(centro, 36, 36)
        case .copas: poli([p(101, 57), p(139, 57), p(120, 91)])
        case .espadas: poli([p(120, 54), p(138, 75), p(120, 96), p(102, 75)])
        case .bastos: poli([p(106, 57), p(134, 57), p(134, 93), p(106, 93)])
        }
        figura(simbolo, trama: .diagonal, relleno: Paleta.lengua)
        texto(nombreCarta(rango), p(120, 113), tamano: 11)
        texto(palo.rawValue.capitalized, p(120, 128), tamano: 10)
    }

    func recta(_ minimo: Int, _ maximo: Int, _ marcas: [Int], _ cotas: Bool) {
        func x(_ valor: Int) -> CGFloat { 18 + CGFloat(valor - minimo) * 204 / CGFloat(maximo - minimo) }
        eje(p(12, 71), p(228, 71))
        for n in minimo...maximo {
            linea([p(x(n), 67), p(x(n), 75)])
            if cotas && (n == minimo || n == maximo || n == 0 || (maximo - minimo <= 12 && abs(n) <= 99)) {
                texto("\(n)", p(x(n), n == 0 ? 99 : 87), tamano: 9)
            }
        }
        for n in marcas { disco(p(x(n), 61), radio: 3) }
    }

    func termometro(_ minimo: Int, _ maximo: Int, _ lectura: Int, _ cotas: Bool) {
        func y(_ valor: Int) -> CGFloat { 120 - CGFloat(valor - minimo) * 100 / CGFloat(maximo - minimo) }
        figura(Path(roundedRect: CGRect(x: 108, y: 13, width: 24, height: 115), cornerRadius: 12))
        figura(elipse(p(120, 129), 29, 29), trama: .diagonal, relleno: Paleta.lengua)
        if lectura > minimo {
            figura(Path(CGRect(x: 116, y: y(lectura), width: 8, height: 120 - y(lectura))),
                   trama: .diagonal, relleno: Paleta.lengua)
        }
        for n in minimo...maximo {
            let fuerte = n == minimo || n == maximo || n.isMultiple(of: 5)
            linea([p(135, y(n)), p(fuerte ? 143 : 139, y(n))], grosor: 0.6)
            if cotas && (n == minimo || n == maximo || (n == 0 && minimo < 0 && maximo > 0)) {
                texto("\(n)°", p(150, y(n)), tamano: 10, ancla: .leading)
            }
        }
    }

    func cartesiano(_ limite: Int, _ puntos: [PuntoVisual], _ cotas: Bool) {
        let unidad = 59 / CGFloat(limite)
        func punto(_ x: Int, _ y: Int) -> CGPoint { p(120 + CGFloat(x) * unidad, 78 - CGFloat(y) * unidad) }
        for n in -limite...limite where n != 0 {
            linea([punto(n, -limite), punto(n, limite)], grosor: 0.55, color: Paleta.borde)
            linea([punto(-limite, n), punto(limite, n)], grosor: 0.55, color: Paleta.borde)
        }
        eje(p(53, 78), p(188, 78))
        eje(p(120, 145), p(120, 11))
        for n in -limite...limite where n != 0 {
            let x = punto(n, 0), y = punto(0, n)
            linea([x + p(0, -2), x + p(0, 2)], grosor: 0.6)
            linea([y + p(-2, 0), y + p(2, 0)], grosor: 0.6)
            if cotas && (limite <= 4 || abs(n) == limite) {
                texto("\(n)", x + p(0, 9), tamano: 8)
                texto("\(n)", y + p(-10, 0), tamano: 8)
            }
        }
        for (i, marca) in puntos.enumerated() {
            let centro = punto(marca.x, marca.y)
            disco(centro, radio: 2.8)
            rotulo(letra(i), centro + p(9, -8))
        }
    }

    func reloj(_ hora: Int, _ minuto: Int, _ cotas: Bool) {
        let centro = p(120, 78)
        figura(elipse(centro, 132, 132))
        for i in 0..<60 {
            let grados = Double(i * 6 - 90)
            let principal = i.isMultiple(of: 5)
            linea([polar(centro, principal ? 58 : 61, grados), polar(centro, 64, grados)], grosor: principal ? 1.6 : 0.65)
            if principal && cotas {
                texto("\(i == 0 ? 12 : i / 5)", polar(centro, 50, grados), tamano: 9)
            }
        }
        linea([centro, polar(centro, 30, Double((hora % 12) * 30) + Double(minuto) / 2 - 90)], grosor: 4)
        linea([centro, polar(centro, 46, Double(minuto * 6 - 90))], grosor: 1.8)
        disco(centro, radio: 3)
    }

    func cronologia(_ inicio: Int, _ fin: Int, _ hitos: [DatoVisual], _ cotas: Bool) {
        func x(_ ano: Int) -> CGFloat { 20 + CGFloat(ano - inicio) * 200 / CGFloat(fin - inicio) }
        eje(p(12, 78), p(230, 78))
        if cotas {
            texto("\(inicio)", p(22, 111), tamano: 10)
            texto("\(fin)", p(218, 111), tamano: 10)
        }
        for (i, hito) in hitos.enumerated() {
            let x = x(hito.valor)
            let fila = CGFloat(i / 2)
            let y = i.isMultiple(of: 2) ? 63 - fila * 17 : 93 + fila * 17
            linea([p(x, 78), p(x, y)], discontinua: true)
            disco(p(x, 78))
            rotulo(letra(i), p(x, y))
        }
    }

    func angulo(_ grados: Int, _ transportador: Bool, _ cotas: Bool) {
        let centro = p(120, 118)
        if transportador {
            for i in stride(from: 0, through: 180, by: 5) {
                let gruesa = i.isMultiple(of: 15)
                linea([polar(centro, 77, -Double(i)), polar(centro, gruesa ? 68 : 73, -Double(i))],
                      grosor: gruesa ? 1.1 : 0.6)
                if gruesa && i.isMultiple(of: 30) && cotas {
                    texto("\(i)°", polar(centro, 91, -Double(i)), tamano: 9)
                }
            }
        }
        if grados > 0 {
            var arco = Path()
            arco.addArc(center: centro, radius: 26, startAngle: .degrees(-Double(grados)), endAngle: .zero, clockwise: false)
            ctx.stroke(arco, with: .color(Paleta.recompensaTexto), lineWidth: 2)
        }
        eje(centro, polar(centro, 97, 0))
        eje(centro, polar(centro, 97, -Double(grados)))
        disco(centro)
        if cotas && !transportador { rotulo("\(grados)°", p(120, 138)) }
    }

    func circunferencia(_ radio: Int, _ conRadio: Bool, _ diametro: Bool, _ cuerda: Bool, _ cotas: Bool) {
        let centro = p(120, 78)
        let r: CGFloat = 60
        figura(elipse(centro, 2 * r, 2 * r))
        if diametro {
            linea([p(60, 78), p(180, 78)], discontinua: true)
            if cotas { rotulo("d: \(radio * 2)", p(120, 91)) }
        }
        if conRadio {
            linea([centro, p(120, 18)])
            if cotas { rotulo("r: \(radio)", p(134, 47)) }
        }
        if cuerda {
            linea([polar(centro, r, 30), polar(centro, r, 150)], grosor: 2)
        }
        disco(centro)
    }

    func pitagoras(_ base: Double, _ altura: Double, _ unidad: String?) {
        let vertices = [p(0, 0), p(CGFloat(base), 0), p(0, -CGFloat(altura))]
        let aristas = zip(vertices, Array(vertices.dropFirst()) + [vertices[0]])
        let cuadrados = aristas.map { a, b -> [CGPoint] in
            let rumbo = b - a
            let exterior = p(-rumbo.y, rumbo.x)
            return [a, b, b + exterior, a + exterior]
        }
        let caja = poli(cuadrados.flatMap { $0 }).boundingRect
        let escala = min(188 / caja.width, 120 / caja.height)
        let origen = p(120 - caja.midX * escala, 78 - caja.midY * escala)
        func proyectar(_ punto: CGPoint) -> CGPoint { origen + punto * escala }
        figura(poli(vertices.map(proyectar)))
        for (i, cuadrado) in cuadrados.enumerated() {
            figura(poli(cuadrado.map(proyectar)), trama: [.diagonal, .cruzada, .punteada][i], relleno: Paleta.lenguaTinte)
        }
        let esquina = proyectar(vertices[0])
        linea([esquina + p(0, -5), esquina + p(5, -5), esquina + p(5, 0)], grosor: 0.8)
        if let unidad {
            cota(proyectar(vertices[0]), proyectar(vertices[1]), medida(base, unidad))
            cota(proyectar(vertices[2]), proyectar(vertices[0]), medida(altura, unidad))
        }
    }

    private func eje(_ a: CGPoint, _ b: CGPoint) {
        let angulo = atan2(b.y - a.y, b.x - a.x) * 180 / .pi
        linea([a, b])
        linea([polar(b, 5, Double(angulo + 150)), b, polar(b, 5, Double(angulo - 150))])
    }

    func escena(_ objeto: ObjetoVisual, _ numero: Int?) {
        func caja(_ x: CGFloat, _ y: CGFloat, _ ancho: CGFloat, _ alto: CGFloat, radio: CGFloat = 3) {
            figura(Path(roundedRect: CGRect(x: x, y: y, width: ancho, height: alto), cornerRadius: radio))
        }
        switch objeto {
        case .tubo:
            figura(poli([p(70, 57), p(164, 57), p(164, 98), p(70, 98)]))
            figura(elipse(p(70, 77.5), 28, 41), trama: .diagonal)
            figura(elipse(p(70, 77.5), 14, 28), relleno: Paleta.fondo)
            ctx.stroke(elipse(p(164, 77.5), 28, 41), with: .color(Paleta.contorno), lineWidth: 1)
        case .fuente:
            figura(poli([p(70, 89), p(170, 89), p(158, 111), p(82, 111)]), trama: .diagonal)
            caja(111, 111, 18, 19)
            linea([p(120, 89), p(120, 41)])
            for angulo in [-45.0, -70, -110, -135] {
                var chorro = Path()
                chorro.move(to: p(120, 82))
                chorro.addQuadCurve(to: polar(p(120, 91), 43, angulo / 2),
                                    control: polar(p(120, 62), 53, angulo))
                ctx.stroke(chorro, with: .color(Paleta.contorno), lineWidth: 1)
            }
        case .persiana:
            caja(73, 24, 94, 105)
            for y in stride(from: 34, through: 107, by: 8) { linea([p(78, CGFloat(y)), p(162, CGFloat(y))]) }
            linea([p(161, 30), p(161, 119)])
            disco(p(161, 120))
        case .puerta:
            caja(82, 18, 76, 120)
            caja(89, 24, 62, 113)
            disco(p(140, 82), radio: 3)
            if let numero { texto("\(numero)", p(120, 52), tamano: 17) }
        case .altavoz:
            figura(poli([p(75, 65), p(103, 65), p(138, 42), p(138, 112), p(103, 89), p(75, 89)]), trama: .diagonal)
            for radio in [CGFloat(24), 38, 51] {
                var onda = Path()
                onda.addArc(center: p(133, 77), radius: radio, startAngle: .degrees(-37), endAngle: .degrees(37), clockwise: false)
                ctx.stroke(onda, with: .color(Paleta.contorno), lineWidth: 1.5)
            }
        case .atril:
            figura(poli([p(76, 43), p(144, 43), p(165, 73), p(91, 73)]), trama: .diagonal)
            caja(115, 73, 10, 52)
            linea([p(90, 129), p(150, 129)], grosor: 3)
        case .escenario:
            caja(53, 20, 134, 111)
            figura(poli([p(58, 25), p(91, 25), p(75, 114), p(58, 114)]), trama: .diagonal)
            figura(poli([p(149, 25), p(182, 25), p(182, 114), p(165, 114)]), trama: .diagonal)
            caja(52, 113, 136, 18)
        case .sobre:
            caja(61, 43, 118, 71)
            linea([p(62, 44), p(120, 87), p(178, 44)])
            linea([p(62, 113), p(102, 74)])
            linea([p(178, 113), p(138, 74)])
        case .hojaArbol:
            var hoja = Path()
            hoja.move(to: p(75, 117))
            hoja.addQuadCurve(to: p(160, 32), control: p(65, 34))
            hoja.addQuadCurve(to: p(75, 117), control: p(168, 119))
            hoja.closeSubpath()
            figura(hoja, relleno: Paleta.lengua)
            linea([p(67, 125), p(146, 47)])
            linea([p(98, 96), p(98, 65)])
            linea([p(115, 78), p(142, 78)])
        case .papel:
            figura(poli([p(82, 21), p(136, 21), p(158, 44), p(158, 135), p(82, 135)]))
            linea([p(136, 21), p(136, 44), p(158, 44)])
            for y in [62.0, 75, 88, 101] { linea([p(95, y), p(143, y)]) }
        case .banco:
            caja(68, 51, 104, 13)
            caja(68, 70, 104, 13)
            caja(61, 92, 118, 11)
            for x in [79.0, 161] {
                linea([p(x, 48), p(x, 92)], grosor: 2)
                linea([p(x, 103), p(x, 123)], grosor: 3)
            }
        }
    }
}

func nombreCarta(_ rango: Int) -> String {
    switch rango {
    case 10: "Sota"
    case 11: "Caballo"
    case 12: "Rey"
    default: "\(rango)"
    }
}

func letra(_ i: Int) -> String {
    String(UnicodeScalar(65 + i) ?? "?")
}

private func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

private func polar(_ centro: CGPoint, _ radio: CGFloat, _ grados: Double) -> CGPoint {
    let angulo = grados * .pi / 180
    return centro + p(radio * CGFloat(cos(angulo)), radio * CGFloat(sin(angulo)))
}
