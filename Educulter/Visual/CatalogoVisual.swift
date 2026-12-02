import Foundation

enum IDVisual: String, CaseIterable, Codable, Identifiable, Sendable {
    case baseDiez = "numero.base-diez"
    case tira = "fraccion.tira", rectangulo = "fraccion.rectangulo", centesimas = "fraccion.centesimas"
    case reparto = "numero.reparto"
    case compuesta = "geometria.compuesta", capas = "solido.capas", prisma = "solido.prisma"
    case cilindro = "solido.cilindro", red = "solido.red-cubo"
    case barras = "datos.barras", sectores = "datos.sectores", lineas = "datos.lineas"
    case pictograma = "datos.pictograma", recuento = "datos.recuento"
    case urna = "probabilidad.urna", dado = "probabilidad.dado", ruleta = "probabilidad.ruleta"
    case carta = "probabilidad.carta-espanola"
    case recta = "medida.recta", termometro = "medida.termometro", cartesiano = "medida.cartesiano"
    case reloj = "medida.reloj", cronologia = "medida.cronologia"
    case angulo = "geometria.angulo", circunferencia = "geometria.circunferencia"
    case pitagoras = "geometria.pitagoras", dinero = "medida.dinero"
    case silabas = "lengua.silabas", vocales = "lengua.vocales", rayosX = "lengua.rayos-x"
    case escena = "lengua.escena", recuerdo = "lengua.recuerdo", pareja = "lengua.pareja"

    var id: String { rawValue }
}

enum TramaVisual: String, Codable, CaseIterable, Sendable {
    case lisa, diagonal, cruzada, punteada

    var nombre: String {
        switch self {
        case .lisa: "lisa"
        case .diagonal: "con rayas"
        case .cruzada: "con aspas"
        case .punteada: "con puntos"
        }
    }
}

struct PuntoVisual: Codable, Hashable, Sendable {
    var x: Int
    var y: Int
}

struct PiezaVisual: Codable, Identifiable, Equatable, Sendable {
    var id: String
    var vertices: [PuntoVisual]
    var trama: TramaVisual = .lisa
    var hueco = false
    var radio: Int? = nil
    var traslado: PuntoVisual? = nil
}

struct CotaVisual: Codable, Equatable, Sendable {
    var desde: PuntoVisual
    var hasta: PuntoVisual
    var unidad: String = ""
}

struct DatoVisual: Codable, Equatable, Sendable {
    var etiqueta: String
    var valor: Int
}

struct FichaVisual: Codable, Identifiable, Equatable, Sendable {
    var id: String
    var rotulo: String
    var trama: TramaVisual
}

struct PalabraVisual: Codable, Identifiable, Equatable, Sendable {
    var id: String
    var texto: String
    var capas: [TramaVisual] = []
}

enum PaloVisual: String, Codable, CaseIterable, Sendable {
    case oros, copas, espadas, bastos
}

enum RedVisual: String, Codable, CaseIterable, Sendable {
    case cruz, escalera, fila, rectangulo

    var celdas: [PuntoVisual] {
        let coords: [(Int, Int)] = switch self {
        case .cruz: [(1, 0), (0, 1), (1, 1), (2, 1), (3, 1), (1, 2)]
        case .escalera: [(0, 0), (1, 0), (1, 1), (2, 1), (2, 2), (3, 2)]
        case .fila: [(0, 0), (1, 0), (2, 0), (3, 0), (4, 0), (5, 0)]
        case .rectangulo: [(0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (2, 1)]
        }
        return coords.map { PuntoVisual(x: $0.0, y: $0.1) }
    }
}

enum ObjetoVisual: String, Codable, CaseIterable, Sendable {
    case tubo, fuente, persiana, puerta, altavoz, atril, escenario, sobre, hojaArbol, papel, banco

    var nombre: String {
        switch self {
        case .hojaArbol: "hoja de árbol"
        case .papel: "hoja de papel"
        case .banco: "banco para sentarse"
        case .puerta: "puerta"
        default: rawValue
        }
    }
}

/// Los parámetros modelan el estímulo visible. No aceptan soluciones ni claves de corrección.
enum DibujoVisual: Codable, Equatable, Sendable {
    case baseDiez(placas: Int, barras: Int, unidades: Int)
    case tira(anchos: [Int], tramadas: Set<Int>)
    case rectangulo(anchos: [Int], altos: [Int], tramadas: Set<Int>)
    case centesimas(tramadas: Set<Int>)
    case reparto(grupos: [Int], fuera: Int)
    case compuesta(ancho: Int, alto: Int, piezas: [PiezaVisual], cotas: [CotaVisual])
    case capas(columnas: Int, filas: Int, alturas: [Int])
    case prisma(ancho: Double, fondo: Double, alto: Double, unidad: String)
    case cilindro(radio: Double, altura: Double, unidad: String)
    case red(RedVisual)
    case barras([DatoVisual])
    case sectores([DatoVisual])
    case lineas([DatoVisual])
    case pictograma(datos: [DatoVisual], valorPorMarca: Int)
    case recuento([DatoVisual])
    case urna([FichaVisual])
    case dado(cara: Int)
    case ruleta(sectores: Int, destacadas: Set<Int>)
    case carta(palo: PaloVisual, rango: Int)
    case recta(minimo: Int, maximo: Int, marcas: [Int])
    case termometro(minimo: Int, maximo: Int, lectura: Int)
    case cartesiano(limite: Int, puntos: [PuntoVisual])
    case reloj(hora: Int, minuto: Int)
    case cronologia(inicio: Int, fin: Int, hitos: [DatoVisual])
    case angulo(grados: Int, transportador: Bool)
    case circunferencia(radio: Int, mostrarRadio: Bool, diametro: Bool, cuerda: Bool)
    case pitagoras(base: Double, altura: Double, unidad: String)
    case dinero(centimos: [Int])
    case silabas([PalabraVisual])
    case vocales([PalabraVisual])
    case rayosX([PalabraVisual])
    case escena(ObjetoVisual, numeroPuerta: Int?)
    case recuerdo(anverso: String, reverso: String)
    case pareja(texto: String, puerto: String)

    var id: IDVisual {
        switch self {
        case .baseDiez: .baseDiez
        case .tira: .tira
        case .rectangulo: .rectangulo
        case .centesimas: .centesimas
        case .reparto: .reparto
        case .compuesta: .compuesta
        case .capas: .capas
        case .prisma: .prisma
        case .cilindro: .cilindro
        case .red: .red
        case .barras: .barras
        case .sectores: .sectores
        case .lineas: .lineas
        case .pictograma: .pictograma
        case .recuento: .recuento
        case .urna: .urna
        case .dado: .dado
        case .ruleta: .ruleta
        case .carta: .carta
        case .recta: .recta
        case .termometro: .termometro
        case .cartesiano: .cartesiano
        case .reloj: .reloj
        case .cronologia: .cronologia
        case .angulo: .angulo
        case .circunferencia: .circunferencia
        case .pitagoras: .pitagoras
        case .dinero: .dinero
        case .silabas: .silabas
        case .vocales: .vocales
        case .rayosX: .rayosX
        case .escena: .escena
        case .recuerdo: .recuerdo
        case .pareja: .pareja
        }
    }
}

enum ErrorVisual: Error, Equatable, Sendable {
    case idDesconocido, idIncompatible, parametrosInvalidos
}

struct SolicitudVisual: Decodable, Sendable {
    let dibujo: DibujoVisual
    let mostrarCotas: Bool

    private enum CodingKeys: String, CodingKey { case id, dibujo, mostrarCotas }

    init(from decoder: Decoder) throws {
        let datos = try decoder.container(keyedBy: CodingKeys.self)
        let id = try datos.decode(String.self, forKey: .id)
        let propuesta = try datos.decode(DibujoVisual.self, forKey: .dibujo)
        dibujo = try CatalogoVisual.validar(id: id, dibujo: propuesta)
        mostrarCotas = try datos.decodeIfPresent(Bool.self, forKey: .mostrarCotas) ?? true
    }
}

enum CatalogoVisual {
    static func validar(id: String, dibujo: DibujoVisual) throws -> DibujoVisual {
        guard let registrado = IDVisual(rawValue: id) else { throw ErrorVisual.idDesconocido }
        guard registrado == dibujo.id else { throw ErrorVisual.idIncompatible }
        guard dibujo.esValido else { throw ErrorVisual.parametrosInvalidos }
        return dibujo
    }
}

extension DibujoVisual {
    var esValido: Bool {
        switch self {
        case let .baseDiez(placas, barras, unidades):
            [placas, barras, unidades].allSatisfy((0...9).contains)
        case let .tira(anchos, tramadas):
            pesosValidos(anchos) && indicesValidos(tramadas, en: anchos.count)
        case let .rectangulo(anchos, altos, tramadas):
            pesosValidos(anchos) && pesosValidos(altos) && indicesValidos(tramadas, en: anchos.count * altos.count)
        case let .centesimas(tramadas):
            indicesValidos(tramadas, en: 100)
        case let .reparto(grupos, fuera):
            (1...6).contains(grupos.count) && grupos.allSatisfy((0...12).contains) && (0...12).contains(fuera)
        case let .compuesta(ancho, alto, piezas, cotas):
            figuraValida(ancho: ancho, alto: alto, piezas: piezas, cotas: cotas)
        case let .capas(columnas, filas, alturas):
            (1...5).contains(columnas) && (1...5).contains(filas) && alturas.count == columnas * filas
                && alturas.allSatisfy((0...5).contains) && alturas.contains { $0 > 0 }
        case let .prisma(ancho, fondo, alto, unidad):
            [ancho, fondo, alto].allSatisfy(dimensionValida) && unidad.count <= 8
        case let .cilindro(radio, altura, unidad):
            [radio, altura].allSatisfy(dimensionValida) && unidad.count <= 8
        case .red:
            true
        case let .barras(datos), let .lineas(datos):
            datosValidos(datos)
        case let .sectores(datos):
            datosValidos(datos) && datos.allSatisfy { $0.valor > 0 }
        case let .pictograma(datos, valor):
            datosValidos(datos) && (1...100).contains(valor)
                && datos.allSatisfy { $0.valor.isMultiple(of: valor) && $0.valor / valor <= 12 }
        case let .recuento(datos):
            datosValidos(datos) && datos.allSatisfy { $0.valor <= 30 }
        case let .urna(fichas):
            (1...12).contains(fichas.count) && identificadoresValidos(fichas.map(\.id))
                && fichas.allSatisfy { (1...4).contains($0.rotulo.count) }
        case let .dado(cara):
            (1...6).contains(cara)
        case let .ruleta(sectores, destacadas):
            (4...10).contains(sectores) && indicesValidos(destacadas, en: sectores)
        case let .carta(_, rango):
            (1...7).contains(rango) || (10...12).contains(rango)
        case let .recta(minimo, maximo, marcas):
            rangoValido(minimo, maximo, amplitud: 20) && marcas.count <= 12
                && marcas.allSatisfy { $0 >= minimo && $0 <= maximo }
        case let .termometro(minimo, maximo, lectura):
            rangoValido(minimo, maximo, amplitud: 60) && lectura >= minimo && lectura <= maximo
        case let .cartesiano(limite, puntos):
            (1...10).contains(limite) && puntos.count <= 8
                && puntos.allSatisfy { (-limite...limite).contains($0.x) && (-limite...limite).contains($0.y) }
        case let .reloj(hora, minuto):
            (0...23).contains(hora) && (0...59).contains(minuto)
        case let .cronologia(inicio, fin, hitos):
            rangoValido(inicio, fin, amplitud: 10000) && hitos.count <= 6
                && hitos.allSatisfy { $0.valor >= inicio && $0.valor <= fin && rotuloValido($0.etiqueta) }
        case let .angulo(grados, _):
            (0...180).contains(grados)
        case let .circunferencia(radio, _, _, _):
            (1...100).contains(radio)
        case let .pitagoras(base, altura, unidad):
            dimensionValida(base) && dimensionValida(altura) && unidad.count <= 8
        case let .dinero(centimos):
            (1...12).contains(centimos.count) && centimos.allSatisfy((1...100000).contains)
        case let .silabas(palabras), let .vocales(palabras), let .rayosX(palabras):
            (1...36).contains(palabras.count) && identificadoresValidos(palabras.map(\.id))
                && palabras.allSatisfy { rotuloValido($0.texto) && $0.capas.count <= 3 }
        case let .escena(objeto, numero):
            numero.map { objeto == .puerta && (0...999).contains($0) } ?? true
        case let .recuerdo(anverso, reverso):
            [anverso, reverso].allSatisfy { (1...360).contains($0.count) }
        case let .pareja(texto, puerto):
            rotuloValido(texto) && (1...12).contains(puerto.count)
        }
    }
}

private func dimensionValida(_ valor: Double) -> Bool {
    guard (0.01...100).contains(valor) else { return false }
    let milesimas = valor * 1000
    return abs(milesimas - milesimas.rounded()) < 0.000001
}

private func rangoValido(_ minimo: Int, _ maximo: Int, amplitud: Int) -> Bool {
    (-9999...9999).contains(minimo) && (-9999...9999).contains(maximo)
        && minimo < maximo && maximo - minimo <= amplitud
}

private func pesosValidos(_ pesos: [Int]) -> Bool {
    (1...12).contains(pesos.count) && pesos.allSatisfy((1...100).contains)
}

private func indicesValidos(_ indices: Set<Int>, en cantidad: Int) -> Bool {
    indices.allSatisfy { $0 >= 0 && $0 < cantidad }
}

private func rotuloValido(_ texto: String) -> Bool {
    (1...60).contains(texto.count) && texto.contains { !$0.isWhitespace }
}

private func identificadoresValidos(_ ids: [String]) -> Bool {
    ids.allSatisfy(rotuloValido) && Set(ids).count == ids.count
}

private func datosValidos(_ datos: [DatoVisual]) -> Bool {
    (1...8).contains(datos.count) && identificadoresValidos(datos.map(\.etiqueta))
        && datos.allSatisfy { (0...10000).contains($0.valor) }
}

private func figuraValida(ancho: Int, alto: Int, piezas: [PiezaVisual], cotas: [CotaVisual]) -> Bool {
    guard (1...24).contains(ancho), (1...24).contains(alto), (1...8).contains(piezas.count),
          cotas.count <= 6, identificadoresValidos(piezas.map(\.id)),
          piezas.contains(where: { !$0.hueco }) else { return false }
    func dentro(_ p: PuntoVisual) -> Bool { (0...ancho).contains(p.x) && (0...alto).contains(p.y) }
    let formasValidas = piezas.allSatisfy { pieza in
        guard pieza.vertices.allSatisfy(dentro) else { return false }
        if let radio = pieza.radio {
            return pieza.hueco && pieza.traslado == nil && pieza.vertices.count == 1 && (1...min(ancho, alto)).contains(radio)
        }
        guard (3...12).contains(pieza.vertices.count), poligonoSimple(pieza.vertices) else { return false }
        if let t = pieza.traslado {
            guard !pieza.hueco, (-ancho...ancho).contains(t.x), (-alto...alto).contains(t.y) else { return false }
            return pieza.vertices.allSatisfy { dentro(PuntoVisual(x: $0.x + t.x, y: $0.y + t.y)) }
        }
        return true
    }
    guard formasValidas else { return false }
    let huecos = piezas.filter(\.hueco)
    let solidas = piezas.filter { !$0.hueco }
    for (i, hueco) in huecos.enumerated() {
        if huecos.dropFirst(i + 1).contains(where: { huecosSeTocan(hueco, $0) }) { return false }
    }
    return huecos.allSatisfy { hueco in solidas.filter { contieneHueco(hueco, en: $0) }.count == 1 }
        && cotas.allSatisfy { dentro($0.desde) && dentro($0.hasta) && $0.desde != $0.hasta && $0.unidad.count <= 8 }
}

func contieneHueco(_ hueco: PiezaVisual, en soporte: PiezaVisual) -> Bool {
    let exterior = aristas(soporte.vertices)
    guard hueco.vertices.allSatisfy({ p in puntoInterior(p, en: exterior) }) else { return false }
    if let radio = hueco.radio, let centro = hueco.vertices.first {
        return exterior.allSatisfy { distancia(centro, a: $0) > Double(radio) }
    }
    return !aristas(hueco.vertices).contains { arista in exterior.contains { seCruzan(arista, $0) } }
}

private func huecosSeTocan(_ a: PiezaVisual, _ b: PiezaVisual) -> Bool {
    if let ra = a.radio, let rb = b.radio, let pa = a.vertices.first, let pb = b.vertices.first {
        return hypot(Double(pa.x - pb.x), Double(pa.y - pb.y)) <= Double(ra + rb)
    }
    if let radio = b.radio, let centro = b.vertices.first {
        let contorno = aristas(a.vertices)
        return puntoInterior(centro, en: contorno) || contorno.contains { distancia(centro, a: $0) <= Double(radio) }
    }
    if a.radio != nil { return huecosSeTocan(b, a) }
    let contornoA = aristas(a.vertices), contornoB = aristas(b.vertices)
    return a.vertices.contains { puntoInterior($0, en: contornoB) }
        || b.vertices.contains { puntoInterior($0, en: contornoA) }
        || contornoA.contains { tramo in contornoB.contains { seCruzan(tramo, $0) } }
}

private func aristas(_ vertices: [PuntoVisual]) -> [(PuntoVisual, PuntoVisual)] {
    guard let primero = vertices.first else { return [] }
    return zip(vertices, Array(vertices.dropFirst()) + [primero]).map { ($0, $1) }
}

private func puntoInterior(_ p: PuntoVisual, en aristas: [(PuntoVisual, PuntoVisual)]) -> Bool {
    var dentro = false
    for (a, b) in aristas {
        if distancia(p, a: (a, b)) < 0.000001 { return false }
        if (a.y > p.y) != (b.y > p.y) {
            let cruceX = Double(a.x) + Double((p.y - a.y) * (b.x - a.x)) / Double(b.y - a.y)
            if Double(p.x) < cruceX { dentro.toggle() }
        }
    }
    return dentro
}

private func distancia(_ p: PuntoVisual, a segmento: (PuntoVisual, PuntoVisual)) -> Double {
    let (a, b) = segmento
    let x = Double(b.x - a.x), y = Double(b.y - a.y)
    let dx = Double(p.x - a.x), dy = Double(p.y - a.y)
    let t = min(1, max(0, (dx * x + dy * y) / (x * x + y * y)))
    return hypot(dx - t * x, dy - t * y)
}

private func poligonoSimple(_ vertices: [PuntoVisual]) -> Bool {
    guard Set(vertices).count == vertices.count else { return false }
    let tramos = aristas(vertices)
    let areaDoble = tramos.reduce(0) { $0 + $1.0.x * $1.1.y - $1.0.y * $1.1.x }
    guard areaDoble != 0 else { return false }
    for i in tramos.indices {
        for j in tramos.indices where j > i + 1 && !(i == 0 && j == tramos.count - 1) {
            if seCruzan(tramos[i], tramos[j]) { return false }
        }
    }
    return true
}

private func seCruzan(_ a: (PuntoVisual, PuntoVisual), _ b: (PuntoVisual, PuntoVisual)) -> Bool {
    func giro(_ p: PuntoVisual, _ q: PuntoVisual, _ r: PuntoVisual) -> Int {
        (q.x - p.x) * (r.y - p.y) - (q.y - p.y) * (r.x - p.x)
    }
    func dentro(_ p: PuntoVisual, _ tramo: (PuntoVisual, PuntoVisual)) -> Bool {
        (min(tramo.0.x, tramo.1.x)...max(tramo.0.x, tramo.1.x)).contains(p.x)
            && (min(tramo.0.y, tramo.1.y)...max(tramo.0.y, tramo.1.y)).contains(p.y)
    }
    let g1 = giro(a.0, a.1, b.0), g2 = giro(a.0, a.1, b.1)
    let g3 = giro(b.0, b.1, a.0), g4 = giro(b.0, b.1, a.1)
    if g1 == 0 && dentro(b.0, a) { return true }
    if g2 == 0 && dentro(b.1, a) { return true }
    if g3 == 0 && dentro(a.0, b) { return true }
    if g4 == 0 && dentro(a.1, b) { return true }
    return g1 * g2 < 0 && g3 * g4 < 0
}
