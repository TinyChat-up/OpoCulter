import Foundation
import Testing
@testable import Educulter

// Fase 05L: «Datos vivos» (frecuencias con gráfico) y medidas de centralización, y las decisiones
// sobre la fase 06 (bundle ID, textos de la dirección de los errores de la 05K).

private let banco: BancoContenido = (try? CargadorContenido.desdeBundle().cargar(politica: .todos, semillaBase: 5))!
private let release: BancoContenido = (try? CargadorContenido.desdeBundle().cargar(politica: .soloAprobados, semillaBase: 5))!

// MARK: - Oráculos independientes (no usan el código de los generadores)

enum Oraculo05L {
    static func comprobar(_ tipo: String, _ m: Muestra, _ item: Item) -> [String] {
        switch tipo {
        case "frecuencias": frecuencias(m, item)
        case "medidasCentrales": centrales(m, item)
        default: ["sin oráculo"]
        }
    }

    /// Valor de un texto con coma o fracción, con aritmética de Double (independiente de `Racional`).
    static func numero(_ t: String) -> Double? {
        let s = t.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        let partes = s.split(separator: "/")
        if partes.count == 2, let a = Double(partes[0]), let b = Double(partes[1]), b != 0 { return a / b }
        return Double(s)
    }
    static func igual(_ a: Double?, _ b: Double) -> Bool { a.map { abs($0 - b) < 1e-9 } ?? false }
    static func decimalesPorcentaje(_ v: Double) -> Bool { abs(v * 10 - (v * 10).rounded()) < 1e-9 }

    // MARK: Frecuencias: cada casilla, recalculada desde las frecuencias absolutas de los datos

    static func frecuencias(_ m: Muestra, _ item: Item) -> [String] {
        guard case .frecuencias(let p) = item.payload else { return ["payload"] }
        var f: [String] = []
        let nivel = Int(m.datos["nivel"] ?? "") ?? 0
        if m.datos["estimada"] == "1" {
            let intentos = (m.datos["intentos"] ?? "").split(separator: ";").compactMap { Double($0) }
            let aciertos = (m.datos["aciertos"] ?? "").split(separator: ";").compactMap { Double($0) }
            guard intentos.count == 5, aciertos.count == 5, let q = p.pregunta else { return ["estimada: datos"] }
            let (ti, ta) = (intentos.reduce(0, +), aciertos.reduce(0, +))
            if !igual(numero(q.valor), ta / ti) { f.append("estimada: \(q.valor) ≠ \(ta)/\(ti)") }
            if zip(intentos, aciertos).contains(where: { $1 >= $0 || $1 < 1 }) { f.append("estimada: aciertos fuera de rango") }
            for c in p.celdas {
                let fila = c.categoria.flatMap { Int($0.dropFirst()) }.map { $0 - 1 }
                let esperado: Double = c.columna == "intentos" ? (fila.map { intentos[$0] } ?? ti) : (fila.map { aciertos[$0] } ?? ta)
                if !igual(numero(c.valor), esperado) { f.append("estimada: casilla \(c.id)") }
            }
            return f
        }
        let abs = (m.datos["absolutas"] ?? "").split(separator: ";").compactMap { Double($0) }
        let n = abs.reduce(0, +)
        guard !abs.isEmpty, abs.count == p.categorias.count, n == Double(p.total) else { return ["absolutas"] }
        for (i, c) in p.categorias.enumerated() where Double(c.absoluta) != abs[i] { f.append("categoría \(c.id)") }
        // Cada casilla con su fórmula.
        for c in p.celdas {
            let fr = c.categoria.flatMap { id in p.categorias.firstIndex { $0.id == id } }.map { abs[$0] / n } ?? 1
            let esperado: Double
            switch c.columna {
            case "absoluta": esperado = fr * n
            case "relativa": esperado = fr
            case "porcentaje": esperado = fr * 100
            case "angulo": esperado = fr * 360
            default: f.append("columna \(c.columna)"); continue
            }
            if !igual(numero(c.valor), esperado) { f.append("casilla \(c.id): \(c.valor) ≠ \(esperado)") }
            if c.columna == "porcentaje", !decimalesPorcentaje(esperado) { f.append("porcentaje con más de 1 decimal") }
            if c.columna == "angulo", Swift.abs(esperado - esperado.rounded()) > 1e-9 { f.append("ángulo no entero") }
            if c.erroneos.values.contains(where: { igual(numero($0), esperado) }) { f.append("error típico = correcto en \(c.id)") }
        }
        // Fichas: tantas como datos, y las de cada categoría dan su frecuencia.
        if !p.fichas.isEmpty {
            if Double(p.fichas.count) != n { f.append("fichas ≠ total") }
            for (i, c) in p.categorias.enumerated() where Double(p.fichas.filter { $0.categoria == c.id }.count) != abs[i] { f.append("fichas de \(c.id)") }
        }
        // Lo que pide cada nivel.
        switch nivel {
        case 1:
            if p.fichas.isEmpty || p.categorias.count != 3 || !(8...12).contains(Int(n)) { f.append("nivel 1: recuento de 8–12 en 3 categorías") }
        case 2:
            if p.fichas.isEmpty || ![10, 20].contains(Int(n)) { f.append("nivel 2: recuento con total 10 o 20") }
            if !p.celdasPorRellenar.contains(where: { $0.columna == "relativa" && $0.valor.contains("/") }) { f.append("nivel 2: relativa como fracción") }
        case 3:
            if !p.fichas.isEmpty || ![20, 25, 50].contains(Int(n)) { f.append("nivel 3: tabla con total 20, 25 o 50") }
            if !p.celdasPorRellenar.contains(where: { $0.categoria == nil }) { f.append("nivel 3: falta la comprobación de la suma") }
        case 4:
            if ![40, 80, 120, 125, 200].contains(Int(n)) { f.append("nivel 4: total no redondo") }
            if !p.celdasPorRellenar.contains(where: { $0.columna == "absoluta" }) { f.append("nivel 4: falta hallar una absoluta") }
        case 5:
            guard let q = p.pregunta, p.grafico == .barras, p.graficoCompleto else { f.append("nivel 5: lectura de barras"); break }
            let a = p.categorias.firstIndex { $0.id == m.datos["a"] }.map { abs[$0] } ?? -1
            let b = p.categorias.firstIndex { $0.id == m.datos["b"] }.map { abs[$0] } ?? -1
            let esperado: Double = switch m.datos["pregunta"] {
            case "mas": Swift.abs(a - b)
            case "fraccion": a / n
            default: a / n * 100
            }
            if !igual(numero(q.valor), esperado) { f.append("nivel 5: \(q.valor) ≠ \(esperado)") }
            if q.erroneos.values.contains(where: { igual(numero($0), esperado) }) { f.append("nivel 5: error típico = correcto") }
        case 6:
            if p.grafico != .sectores { f.append("nivel 6: sectores") }
            if let q = p.pregunta {
                let a = p.categorias.firstIndex { $0.id == m.datos["a"] }.map { abs[$0] } ?? -1
                let esperado = m.datos["sectores"] == "frecuencia" ? a : a / n * 100
                if !igual(numero(q.valor), esperado) { f.append("nivel 6: \(q.valor) ≠ \(esperado)") }
            } else if !p.celdasPorRellenar.contains(where: { $0.columna == "angulo" }) { f.append("nivel 6: ángulos por rellenar") }
        default: f.append("nivel")
        }
        if p.descripcion.isEmpty { f.append("sin descripción") }
        // La descripción para VoiceOver no da las respuestas de las casillas por rellenar.
        let titulos = Dictionary(p.columnas.map { ($0.id, $0.titulo.lowercased()) }, uniquingKeysWith: { a, _ in a })
        let tramos = p.descripcion.components(separatedBy: "; ")
        for c in p.celdasPorRellenar {
            guard let cat = p.categorias.first(where: { $0.id == c.categoria }), let col = titulos[c.columna] else { continue }
            if tramos.contains(where: { $0.contains("\(cat.nombre),") && $0.contains("\(col): \(c.valor)") }) { f.append("la descripción da \(c.id)") }
        }
        return f
    }

    // MARK: Medidas centrales: media, moda, mediana y rango recalculados de los datos

    static func centrales(_ m: Muestra, _ item: Item) -> [String] {
        let pregunta = m.datos["pregunta"] ?? ""
        var datos: [Double] = []
        var filas: [(Double, Int)] = []
        if m.datos["tabla"] != nil || (m.datos["datos"] ?? "").hasPrefix("tabla=") {
            let texto = (m.datos["tabla"] ?? m.datos["datos"] ?? "").replacingOccurrences(of: "tabla=", with: "")
            filas = texto.split(separator: ";").compactMap { s in
                let p = s.split(separator: "x")
                guard p.count == 2, let v = numero(String(p[0])), let f = Int(p[1]) else { return nil }
                return (v, f)
            }
            datos = filas.flatMap { Array(repeating: $0.0, count: $0.1) }
        } else {
            datos = (m.datos["datos"] ?? "").replacingOccurrences(of: "lista=", with: "").split(separator: ";").compactMap { numero(String($0)) }
        }
        guard !datos.isEmpty else { return ["datos"] }
        let o = datos.sorted()
        let n = datos.count
        switch pregunta {
        case "media", "mediaTabla", "mediana", "rango", "medianaTabla", "rangoTabla":
            guard case .numerico(let num) = item.payload, let r = numero(num.respuesta) else { return ["payload"] }
            let esperado: Double = switch pregunta {
            // Los datos se despliegan de la tabla: un valor con frecuencia 0 no aparece.
            case "mediana", "medianaTabla": n % 2 == 1 ? o[n / 2] : (o[n / 2 - 1] + o[n / 2]) / 2
            case "rango", "rangoTabla": o.last! - o.first!
            default: datos.reduce(0, +) / Double(n)
            }
            var f: [String] = []
            if !igual(r, esperado) { f.append("\(pregunta): \(num.respuesta) ≠ \(esperado)") }
            if item.erroresHabituales.contains(where: { igual(numero($0.respuesta), esperado) }) { f.append("distractor = correcto") }
            if pregunta == "mediana", item.dificultad >= 3, n % 2 == 1 { f.append("mediana: N par desde el nivel 3") }
            if pregunta == "mediaTabla", filas.count < 3 { f.append("tabla con menos de 3 filas") }
            return f
        case "moda":
            guard case .eleccion(let e) = item.payload else { return ["payload"] }
            var veces: [Double: Int] = [:]
            for v in datos { veces[v, default: 0] += 1 }
            let maximo = veces.values.max() ?? 0
            let modas = veces.filter { $0.value == maximo }.map(\.key).sorted()
            func texto(_ v: Double) -> String {
                v == v.rounded() ? String(Int(v)) : String(format: "%.1f", v).replacingOccurrences(of: ".", with: ",")
            }
            let verdad = modas.count == 2 ? "Las dos: \(texto(modas[0])) y \(texto(modas[1]))" : texto(modas[0])
            var f: [String] = []
            if maximo < 2 { f.append("moda sin repetidos") }
            // Una única respuesta correcta: solo la opción correcta describe la moda de verdad.
            let correctas = e.opciones.filter { $0.texto == verdad }
            if correctas.count != 1 || correctas.first?.id != e.correcta { f.append("moda: la correcta no es «\(verdad)»") }
            if modas.count == 1, e.opciones.contains(where: { $0.id != e.correcta && $0.texto == texto(modas[0]) }) { f.append("moda repetida en otra opción") }
            return f
        default:
            return ["pregunta \(pregunta)"]
        }
    }
}

// MARK: - Propiedades: 200 semillas × 6 niveles

@Suite("Fase 05L · Propiedades de las 11 plantillas")
struct Fase05LPropiedadesTests {
    static let plantillas = banco.plantillas.filter { $0.procedencia.notas?.hasPrefix("Fase 05L") == true }
    static let validador = ValidadorContenido(anioActual: 2026)
    static let competencias = Set(banco.catalogo.todasLasCompetencias.map(\.id))

    @Test("11 plantillas aprobadas de las 2 competencias (ids existentes), con su tarjeta de teoría")
    func catalogoDePlantillas() {
        #expect(Self.plantillas.count == 11)
        #expect(Set(Self.plantillas.map(\.competencia)) == ["MAT.EST.FREC", "MAT.EST.CENTRAL"])
        #expect(Self.plantillas.allSatisfy { $0.validacion == Validacion(estado: .aprobado, revisor: "direccion", fecha: "2026-11-28") })
        #expect(Self.plantillas.filter { $0.competencia == "MAT.EST.FREC" }.map(\.dificultad).sorted() == [1, 2, 3, 4, 5, 6])
        for c in ["MAT.EST.FREC", "MAT.EST.CENTRAL"] {
            #expect(release.teoria.contains { $0.id == "\(c).T01" }, "\(c)")
            #expect(release.plantillas.contains { $0.competencia == c }, "\(c)")
        }
        // No se duplican competencias: las de estadística ya existían en el catálogo.
        #expect(!Self.competencias.contains("MAT.EST.CENT"))
    }

    @Test("Validador, oráculo, determinismo, errores etiquetados y la solución correcta", arguments: plantillas.map(\.id))
    func propiedades(_ id: String) throws {
        let base = try #require(Self.plantillas.first { $0.id == id })
        var fallos: [String] = []
        for d in 1...6 {
            let p = MotorGeneradores.ajustada(base, dificultad: d)
            for semilla in UInt64(0)..<200 {
                let m = try MotorGeneradores.muestra(p, semilla: semilla, recursos: banco.recursos)
                let item = MotorGeneradores.item(p, semilla: semilla, muestra: m)
                let errores = Self.validador.validar(item: item, competencias: Self.competencias)
                if !errores.isEmpty { fallos.append("\(item.id): \(errores)") }
                fallos += Oraculo05L.comprobar(p.tipo, m, item).map { "\(item.id): \($0)" }
                if case .eleccion(let e) = item.payload, Set(e.opciones.map(\.texto)).count != e.opciones.count { fallos.append("\(item.id): opciones repetidas") }
                if let sin = item.erroresHabituales.first(where: { $0.error == nil }) { fallos.append("\(item.id): error sin etiquetar «\(sin.feedback)»") }
                if !Evaluador.evaluar(RespuestaEjemplo.correcta(item.payload), para: item).correcto { fallos.append("\(item.id): la solución no es correcta") }
                if Evaluador.evaluar(RespuestaEjemplo.conUnError(item.payload, erroresHabituales: item.erroresHabituales), para: item).correcto {
                    fallos.append("\(item.id): una respuesta con un error se da por buena")
                }
                if semilla.isMultiple(of: 50), try MotorGeneradores.generar(p, semilla: semilla, recursos: banco.recursos) != item { fallos.append("\(item.id): no determinista") }
                if fallos.count > 5 { break }
            }
        }
        #expect(fallos.isEmpty, "\(fallos.prefix(6))")
    }
}

// MARK: - Casos fijos

@Suite("Fase 05L · Casos fijos")
struct Fase05LCasosTests {
    func item(_ id: String, d: Int, semilla: UInt64) throws -> (Muestra, Item) {
        let p = MotorGeneradores.ajustada(try #require(banco.plantilla(id: id)), dificultad: d)
        let m = try MotorGeneradores.muestra(p, semilla: semilla, recursos: banco.recursos)
        return (m, MotorGeneradores.item(p, semilla: semilla, muestra: m))
    }

    @Test("Nivel 4 = perfil del examen: completar la tabla (2026 O 19) y la probabilidad estimada en fracción (2026 O 15)")
    func perfilExamen() throws {
        var tabla = false, estimada = false
        for s in UInt64(0)..<60 {
            let (m, it) = try item("MAT.EST.FREC.G04", d: 4, semilla: s)
            guard case .frecuencias(let p) = it.payload else { Issue.record("payload"); return }
            if m.datos["estimada"] == "1" {
                estimada = true
                // Como 2026 O 15: aciertos entre intentos, sumados en 5 filas; vale la fracción sin simplificar y su decimal.
                let q = try #require(p.pregunta)
                #expect(p.categorias.count == 5 && q.valor.contains("/"))
                var r = p.respuestaCorrecta
                let partes = q.valor.split(separator: "/").compactMap { Int($0) }
                r.valores[Payload.Frecuencias.idPregunta] = "\(partes[0] * 2)/\(partes[1] * 2)"
                #expect(p.evaluar(r).correcto, "una fracción equivalente también vale")
            } else {
                tabla = true
                #expect([40, 80, 120, 125, 200].contains(p.total))
                #expect(p.celdasPorRellenar.contains { $0.columna == "absoluta" })
            }
        }
        #expect(tabla && estimada)
    }

    @Test("Errores típicos de las frecuencias: al revés, decimal como porcentaje y × 100 en los sectores")
    func erroresFrecuencias() throws {
        for s in UInt64(0)..<40 {
            let (_, it) = try item("MAT.EST.FREC.G03", d: 3, semilla: s)
            guard case .frecuencias(let p) = it.payload, let c = p.celdasPorRellenar.first(where: { $0.columna == "porcentaje" }) else { continue }
            var r = p.respuestaCorrecta
            r.valores[c.id] = c.erroneos["sinPor100"]
            let res = p.evaluar(r)
            #expect(!res.correcto && res.errores.contains("sinPor100"))
            #expect(it.erroresHabituales.first { $0.respuesta == "sinPor100" }?.error == "ERR.MAT.EST.FREC.4")
            return
        }
        Issue.record("sin caso")
    }

    @Test("Moda con dos modas: la única correcta es «Las dos»")
    func dosModas() throws {
        var vistas = 0
        for s in UInt64(0)..<300 {
            let (_, it) = try item("MAT.EST.CENTRAL.G03", d: 3, semilla: s)
            guard case .eleccion(let e) = it.payload, let c = e.opciones.first(where: { $0.id == e.correcta }), c.texto.hasPrefix("Las dos") else { continue }
            vistas += 1
            #expect(e.opciones.filter { $0.texto.hasPrefix("Las dos") }.count == 1)
            #expect(it.erroresHabituales.allSatisfy { $0.error != nil })
        }
        #expect(vistas > 10)
    }

    @Test("Media desde una tabla: el distractor sin ponderar es el error de la dirección")
    func mediaTabla() throws {
        let (_, it) = try item("MAT.EST.CENTRAL.G05", d: 4, semilla: 3)
        #expect(it.erroresHabituales.contains { $0.error == "ERR.MAT.EST.CENTRAL.5" })
        #expect(it.erroresHabituales.contains { $0.error == "ERR.MAT.EST.CENTRAL.7" })
    }

    @Test("Mediana con N par: tomar un central es el error de la dirección")
    func medianaPar() throws {
        let (_, it) = try item("MAT.EST.CENTRAL.G04", d: 4, semilla: 1)
        #expect(it.erroresHabituales.contains { $0.error == "ERR.MAT.EST.CENTRAL.6" })
        #expect(it.erroresHabituales.contains { $0.error == "ERR.MAT.EST.CENTRAL.3" })
    }

    @Test("Tarjetas con el texto de la dirección")
    func tarjetas() throws {
        func bloque(_ id: String, _ tipo: TarjetaTeoria.BloqueTeoria.Tipo) -> String? {
            release.teoria.first { $0.id == id }?.bloques.first { $0.tipo == tipo }?.contenido
        }
        #expect(bloque("MAT.EST.FREC.T01", .truco) == "Comprueba al final: las frecuencias absolutas suman el total y los porcentajes, 100.")
        #expect(bloque("MAT.EST.FREC.T01", .regla)?.hasPrefix("La frecuencia absoluta es el número de veces que aparece un dato.") == true)
        #expect(bloque("MAT.EST.CENTRAL.T01", .truco) == "En una tabla de frecuencias, multiplica cada valor por su frecuencia antes de sumar.")
        #expect(bloque("MAT.EST.CENTRAL.T01", .esquema)?.contains("Rango: mayor − menor") == true)
        #expect(bloque("LEN.CLA.VAR.T01", .truco) == "Prueba a cambiarla: ponla en plural, en femenino o, si es un verbo, en otra persona. Si no admite ningún cambio, es invariable.")
    }

    @Test("Errores de la 05K revisados por la dirección: el texto es el suyo, sin cambios")
    func erroresRevisados() throws {
        let e = Dictionary(release.recursos.errores.errores.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        #expect(e["ERR.MAT.GEO.VOL.8"]?.descripcion == "Das lo que baja el agua, no la altura que queda.")
        #expect(e["ERR.MAT.GEO.VOL.8"]?.remedio.explicacion == "Pasa los litros que se sacan a dm³, divide entre el área de la base para saber cuánto baja el agua y réstalo de la altura que tenía.")
        #expect(e["ERR.MAT.GEO.VOL.9"]?.descripcion == "Te saltas una medida o multiplicas mal.")
        #expect(e["ERR.MAT.GEO.VOL.9"]?.remedio.explicacion == "Calcula primero el área de la base (largo · ancho) y después multiplícala por la altura. Comprueba que has usado las tres medidas.")
        #expect(e["ERR.LEN.CLA.VAR.1"]?.remedio.explicacion == "Prueba a cambiarla: ponla en plural, en femenino o, si es un verbo, en otra persona (canto, cantamos). Si no admite ningún cambio, es invariable.")
        #expect(e["ERR.LEN.CLA.VAR.2"]?.remedio.explicacion == "Sustantivos: varían en número (y algunos en género). Adjetivos, determinantes y pronombres: en género y número. Verbos: en persona y número (y también en tiempo y modo).")
    }

    @Test("Bundle ID definitivo y productos con su prefijo")
    func bundle() {
        #expect(Bundle.main.bundleIdentifier == "com.educulter.app")
        #expect(ProductosPremium.mensual == "com.educulter.app.premium.mensual" && ProductosPremium.anual == "com.educulter.app.premium.anual")
    }
}
