import Foundation
import SwiftData
import Testing
@testable import Educulter

// Fase 07: calidad completa antes de TestFlight.

private let banco07: BancoContenido = (try? CargadorContenido.desdeBundle().cargar(politica: .todos, semillaBase: 5))!

// MARK: - §0.2 Mediana y rango desde una tabla (2022 O 17)

@Suite("Fase 07 · Mediana y rango desde una tabla")
struct Fase07TablasTests {
    static let ids = ["MAT.EST.CENTRAL.G07", "MAT.EST.CENTRAL.G08"]
    static let validador = ValidadorContenido(anioActual: 2026)
    static let competencias = Set(banco07.catalogo.todasLasCompetencias.map(\.id))

    func item(_ id: String, d: Int, semilla: UInt64) throws -> (Muestra, Item) {
        let p = MotorGeneradores.ajustada(try #require(banco07.plantilla(id: id)), dificultad: d)
        let m = try MotorGeneradores.muestra(p, semilla: semilla, recursos: banco07.recursos)
        return (m, MotorGeneradores.item(p, semilla: semilla, muestra: m))
    }

    @Test("Las 2 plantillas están aprobadas por la dirección y su remedio de error existe")
    func catalogo() throws {
        for id in Self.ids {
            let p = try #require(banco07.plantilla(id: id))
            #expect(p.validacion == Validacion(estado: .aprobado, revisor: "direccion", fecha: "2026-11-29"))
            #expect(p.tipo == "medidasCentrales" && p.competencia == "MAT.EST.CENTRAL")
        }
        let errores = banco07.recursos.errores.errores.filter { $0.competencia == "MAT.EST.CENTRAL" }
        #expect(errores.map(\.id).last == "ERR.MAT.EST.CENTRAL.11" && errores.count == 11)
    }

    @Test("200 semillas × 6 niveles: validador, oráculo independiente, errores etiquetados, solución y determinismo", arguments: ids)
    func propiedades(_ id: String) throws {
        let base = try #require(banco07.plantilla(id: id))
        var fallos: [String] = []
        for d in 1...6 {
            let p = MotorGeneradores.ajustada(base, dificultad: d)
            for semilla in UInt64(0)..<200 {
                let m = try MotorGeneradores.muestra(p, semilla: semilla, recursos: banco07.recursos)
                let item = MotorGeneradores.item(p, semilla: semilla, muestra: m)
                let errores = Self.validador.validar(item: item, competencias: Self.competencias)
                if !errores.isEmpty { fallos.append("\(item.id): \(errores)") }
                fallos += Oraculo05L.comprobar(p.tipo, m, item).map { "\(item.id): \($0)" }
                if item.erroresHabituales.count < 2 { fallos.append("\(item.id): menos de 2 distractores") }
                if let sin = item.erroresHabituales.first(where: { $0.error == nil }) { fallos.append("\(item.id): error sin etiquetar «\(sin.feedback)»") }
                if !Evaluador.evaluar(RespuestaEjemplo.correcta(item.payload), para: item).correcto { fallos.append("\(item.id): la solución no es correcta") }
                if Evaluador.evaluar(RespuestaEjemplo.conUnError(item.payload, erroresHabituales: item.erroresHabituales), para: item).correcto {
                    fallos.append("\(item.id): una respuesta con un error se da por buena")
                }
                if semilla.isMultiple(of: 50), try MotorGeneradores.generar(p, semilla: semilla, recursos: banco07.recursos) != item { fallos.append("\(item.id): no determinista") }
                if fallos.count > 5 { break }
            }
        }
        #expect(fallos.isEmpty, "\(fallos.prefix(6))")
    }

    @Test("Mediana: N impar en los niveles 1–2; desde el 3, N par e impar; los pasos acumulan las frecuencias")
    func medianaParImpar() throws {
        var pares = 0, impares = 0
        for s in UInt64(0)..<80 {
            let (m, it) = try item("MAT.EST.CENTRAL.G07", d: 4, semilla: s)
            let n = (m.datos["tabla"] ?? "").split(separator: ";").compactMap { Int($0.split(separator: "x").last ?? "") }.reduce(0, +)
            if n % 2 == 0 { pares += 1 } else { impares += 1 }
            #expect(it.pasos.first?.frase == "Acumula las frecuencias")
        }
        #expect(pares > 10 && impares > 10)
        for s in UInt64(0)..<40 {
            let (m, _) = try item("MAT.EST.CENTRAL.G07", d: 2, semilla: s)
            let n = (m.datos["tabla"] ?? "").split(separator: ";").compactMap { Int($0.split(separator: "x").last ?? "") }.reduce(0, +)
            #expect(n % 2 == 1)
        }
    }

    @Test("Rango: desde el nivel 4 aparecen valores con frecuencia 0 en un extremo, y no cuentan")
    func rangoConCeros() throws {
        var conCero = 0
        for s in UInt64(0)..<80 {
            let (m, it) = try item("MAT.EST.CENTRAL.G08", d: 5, semilla: s)
            if (m.datos["tabla"] ?? "").contains("x0") {
                conCero += 1
                #expect(it.erroresHabituales.contains { $0.feedback.contains("frecuencia 0") }, "\(it.id)")
            }
        }
        #expect(conCero > 10)
        for s in UInt64(0)..<40 { #expect(!(try item("MAT.EST.CENTRAL.G08", d: 2, semilla: s).0.datos["tabla"] ?? "").contains("x0")) }
    }
}

// MARK: - §1.2 Migración de datos: el progreso no se pierde nunca

@Suite("Fase 07 · Migración del progreso", .serialized)
@MainActor
struct MigracionProgresoTests {
    static func urlTemporal() -> URL {
        let carpeta = URL.temporaryDirectory.appending(path: "migracion-\(UUID().uuidString)", directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: carpeta, withIntermediateDirectories: true)
        return carpeta.appending(path: "Progreso.store")
    }

    /// Progreso de ejemplo: intentos, estado de una competencia, racha, un error, ajustes y un logro.
    static func escribirProgreso(_ repo: RepositorioSwiftData) throws {
        try repo.registrarIntento(Intento(fecha: Fx.fecha(2026, 11, 20), itemId: "MAT.EST.CENTRAL.G04#3", competenciaId: "MAT.EST.CENTRAL",
                                          peldano: 3, correcto: true, fraccionCorrecta: 1, xp: 12))
        try repo.registrarIntento(Intento(fecha: Fx.fecha(2026, 11, 21), itemId: "LEN.ORT.AGU.0001", competenciaId: "LEN.ORT.AGU",
                                          peldano: 2, correcto: false, fraccionCorrecta: 0))
        try repo.guardar(EstadoCompetencia(competenciaId: "MAT.EST.CENTRAL", escalera: EstadoEscalera(peldano: 4, ventana: [true, true, false, true])))
        var perfil = try repo.perfil()
        perfil.xpTotal = 1234
        perfil.racha = EstadoRacha(actual: 17, record: 23, protectores: 1, ultimoDiaActivo: DiaCivil(clave: 20261121), ultimoDiaProcesado: DiaCivil(clave: 20261121))
        perfil.avatar = 3
        try repo.guardar(perfil)
        try repo.registrar(EventoError(fecha: Fx.fecha(2026, 11, 21), errorId: "ERR.MAT.EST.CENTRAL.6", tipo: .fallo, itemId: "MAT.EST.CENTRAL.G04#3"))
        try repo.guardar(Ajustes(sonido: false, vibracion: true, recordatorio: true, minutoRecordatorio: 20 * 60, recordatorioPreguntado: true))
        try repo.registrarLogro(LogroObtenido(logroId: "racha7", fecha: Fx.fecha(2026, 11, 14)))
    }

    static func comprobarProgreso(_ repo: RepositorioSwiftData) throws {
        #expect(try repo.intentos(desde: nil).count == 2)
        #expect(try repo.intentos(desde: nil).contains { $0.itemId == "MAT.EST.CENTRAL.G04#3" && $0.xp == 12 })
        #expect(try repo.estadosCompetencia()["MAT.EST.CENTRAL"]?.escalera.peldano == 4)
        let perfil = try repo.perfil()
        #expect(perfil.xpTotal == 1234 && perfil.racha.actual == 17 && perfil.racha.record == 23 && perfil.racha.protectores == 1 && perfil.avatar == 3)
        #expect(try repo.eventosError().map(\.errorId) == ["ERR.MAT.EST.CENTRAL.6"])
        #expect(try repo.ajustes().minutoRecordatorio == 20 * 60 && repo.ajustes().sonido == false)
        #expect(try repo.logros().map(\.logroId) == ["racha7"])
    }

    @Test("La ruta del almacén no cambia: es la que usaba SwiftData por defecto con el nombre «Progreso»")
    func rutaEstable() {
        let anterior = ModelConfiguration("Progreso", schema: Schema(EsquemaProgreso.modelos), cloudKitDatabase: .none)
        #expect(anterior.url.standardizedFileURL == EsquemaProgreso.urlPorDefecto.standardizedFileURL)
        #expect(EsquemaProgresoV1.versionIdentifier == Schema.Version(1, 0, 0) && PlanMigracionProgreso.schemas.count == 1)
    }

    @Test("Un almacén creado antes del versionado (sin plan) se abre con la V1 y el plan, y conserva todo el progreso")
    func almacenAnterior() throws {
        let url = Self.urlTemporal()
        do {
            // Exactamente como lo creaba la app hasta la 05L: Schema(modelos) sin versión ni plan.
            let esquema = Schema(EsquemaProgreso.modelos)
            let anterior = try ModelContainer(for: esquema, configurations: ModelConfiguration("Progreso", schema: esquema, url: url, cloudKitDatabase: .none))
            try Self.escribirProgreso(RepositorioSwiftData(contenedor: anterior))
        }
        let (contenedor, recuperacion) = try AperturaAlmacen.abrir(url: url)
        #expect(recuperacion == nil, "No debe hacer falta recuperar nada")
        try Self.comprobarProgreso(RepositorioSwiftData(contenedor: contenedor))
    }

    @Test("Un almacén de la V1 se vuelve a abrir con el plan (actualización de la app) sin perder nada")
    func almacenV1() throws {
        let url = Self.urlTemporal()
        do { try Self.escribirProgreso(RepositorioSwiftData(contenedor: try EsquemaProgreso.contenedor(url: url))) }
        let (contenedor, recuperacion) = try AperturaAlmacen.abrir(url: url)
        #expect(recuperacion == nil)
        try Self.comprobarProgreso(RepositorioSwiftData(contenedor: contenedor))
    }

    @Test("Si el almacén no se puede abrir, se copia a Copias/, se anota y se empieza con uno limpio; nunca se borra sin copia")
    func almacenDanado() throws {
        let url = Self.urlTemporal()
        let basura = Data("esto no es una base de datos SQLite".utf8)
        try basura.write(to: url)
        let fecha = Fx.fecha(2026, 11, 29)
        let (contenedor, recuperacion) = try AperturaAlmacen.abrir(url: url, fecha: fecha)
        let r = try #require(recuperacion)
        let copia = AperturaAlmacen.carpetaCopias(junto: url).appending(path: r.copia).appending(path: "Progreso.store")
        #expect(try Data(contentsOf: copia) == basura, "La copia guarda el archivo original intacto")
        #expect(AperturaAlmacen.recuperaciones(junto: url) == [r])
        // El almacén nuevo funciona.
        let repo = RepositorioSwiftData(contenedor: contenedor)
        try Self.escribirProgreso(repo)
        try Self.comprobarProgreso(repo)
    }

    @Test("Las compras locales (caché del Premium en UserDefaults) no dependen del almacén y siguen tras actualizar")
    func comprasLocales() throws {
        let defaults = try #require(UserDefaults(suiteName: "migracion-\(UUID().uuidString)"))
        let almacen = AlmacenUserDefaults(defaults)
        let estado = EstadoPremium(producto: ProductosPremium.anual, caducidad: Fx.fecha(2027, 11, 29), enPrueba: false, actualizado: Fx.fecha(2026, 11, 29))
        almacen.guardar(valor: estado, "acceso.estado")
        // Una instancia nueva (la app actualizada) lee la misma caché.
        let servicio = ServicioAcceso(almacen: AlmacenUserDefaults(defaults), reloj: RelojFijo(ahora: Fx.fecha(2026, 12, 1)))
        #if DEBUG
        servicio.simulacion = nil
        #endif
        #expect(servicio.estado == estado && servicio.premium)
    }
}

// MARK: - §4 Calidad de los textos del contenido

/// Revisión mecánica de los textos que ve el usuario (enunciado, opciones, pistas, explicación,
/// feedback de los errores y pasos). Cada regla devuelve el tipo de fallo.
enum RevisorTextos {
    static let reglas: [(tipo: String, patron: NSRegularExpression)] = [
        // Llaves con un nombre dentro ({x}, {{x}}); no las de los conjuntos ({1, 2, 3}) ni las de agrupar ({[(…)]}).
        // Los conjuntos de colores o palos de Sucesos ({roja}, {azul}) sí son notación correcta.
        ("marcador sin rellenar", #"\{\{|\}\}|\{(?!(roja|azul|verde|amarilla|oros|copas|espadas|bastos)\})[A-Za-z_][A-Za-z0-9_]*\}|%@|\bnil\b|Optional\(|\bnan\b|\binf\b|\bNaN\b"#),
        ("doble espacio", #"\S  +\S"#),
        // « : » con espacios es el signo de dividir.
        ("espacio antes de un signo", #" [,.;?!)»]| :(?! )"#),
        ("«..»", #"(?<!\.)\.\.(?!\.)"#),
        ("punto decimal", #"(?<![\d.])\d+\.\d{1,2}(?![\d.º])|(?<![\d.])\d+\.\d{4,}"#),
        ("palabra en inglés", #"\b(the|and|with|true|false|null|none|undefined|Optional|answer|question|wrong|hint|TODO|FIXME)\b"#),
        ("unidad mal escrita", #"\b(c|d|k|h|da|m)?m[23]\b|\bKg\b|\bKG\b|\bKm\b|\bKM\b|\bgrs?\b\.?|ºC|\bmts\b|\blts\b"#),
    ].map { ($0.0, try! NSRegularExpression(pattern: $0.1)) }

    static func fallos(_ texto: String) -> [String] {
        var tipos: [String] = []
        let rango = NSRange(texto.startIndex..., in: texto)
        for r in reglas where r.patron.firstMatch(in: texto, range: rango) != nil { tipos.append(r.tipo) }
        // Signos de apertura: cada «?» y «!» tiene su «¿» y «¡» (en frases; no en una palabra suelta de
        // las que se tocan, como «día!», cuya frase sí los lleva).
        guard texto.contains(" ") else { return tipos }
        if texto.filter({ $0 == "?" }).count > texto.filter({ $0 == "¿" }).count { tipos.append("falta «¿»") }
        if texto.filter({ $0 == "!" }).count > texto.filter({ $0 == "¡" }).count { tipos.append("falta «¡»") }
        return tipos
    }

    /// Textos visibles de un ítem: los campos de texto y los textos del payload (cadenas con letras y
    /// espacio; los ids como «w1» u «o3» no se ven).
    static func textos(_ item: Item) -> [String] {
        var t = [item.enunciado, item.explicacion] + item.pistas + item.erroresHabituales.map(\.feedback)
        t += item.pasos.flatMap { [$0.frase, $0.resultado] + ($0.porque.map { [$0] } ?? []) }
        // Los huecos que dibuja la pantalla ({h1} en las frases; {id} en la plantilla de «construir») no se ven.
        let hueco = try! NSRegularExpression(pattern: #"\{h\d+\}"#), huecoConstruir = try! NSRegularExpression(pattern: #"\{[A-Za-z0-9_]+\}"#)
        func sinHuecos(_ s: String, _ r: NSRegularExpression) -> String { r.stringByReplacingMatches(in: s, range: NSRange(s.startIndex..., in: s), withTemplate: "___") }
        func recorrer(_ v: Any, etiqueta: String? = nil) {
            if let s = v as? String {
                guard s.contains(" ") || s.contains(where: { $0.isLetter && !$0.isASCII }) else { return }
                t.append(sinHuecos(etiqueta == "plantilla" ? sinHuecos(s, huecoConstruir) : s, hueco))
                return
            }
            for hijo in Mirror(reflecting: v).children { recorrer(hijo.value, etiqueta: hijo.label ?? etiqueta) }
        }
        recorrer(item.payload)
        return t.filter { !$0.isEmpty }
    }
}

@Suite("Fase 07 · Calidad de los textos del contenido")
struct Fase07TextosTests {
    static let aprobadas = banco07.plantillas.filter { $0.validacion.estado == .aprobado }.map(\.id)

    @Test("Las reglas detectan lo que deben y no saltan con el español correcto")
    func reglas() {
        #expect(RevisorTextos.fallos("Calcula {{x}} y Optional(3)").contains("marcador sin rellenar"))
        #expect(RevisorTextos.fallos("Precio: {precio} €").contains("marcador sin rellenar"))
        #expect(RevisorTextos.fallos("Ω = {1, 2, 3}; calcula 3 + {[(5 + 1) × 2]} y 5 : 3").isEmpty)
        #expect(RevisorTextos.fallos("Comparten resultados ({azul}).").isEmpty)
        #expect(RevisorTextos.fallos("Hay  dos espacios").contains("doble espacio"))
        #expect(RevisorTextos.fallos("Mide 3.5 cm").contains("punto decimal"))
        #expect(RevisorTextos.fallos("Volumen: 8 cm3").contains("unidad mal escrita"))
        #expect(RevisorTextos.fallos("Cuánto mide?").contains("falta «¿»"))
        #expect(RevisorTextos.fallos("Hola , qué tal").contains("espacio antes de un signo"))
        #expect(RevisorTextos.fallos("¿Cuánto es 3,5 + 1.000? El 1.º lado mide 8 cm³ y pesa 2 kg; 12 °C.").isEmpty)
    }

    /// Todas las plantillas aprobadas, 200 semillas × 6 niveles. También es la red de seguridad de los
    /// desempaquetados forzados de los generadores (D-174): ninguna combinación se cierra.
    @Test("200 semillas × 6 niveles de todas las plantillas aprobadas: textos sin fallos mecánicos", arguments: aprobadas)
    func plantilla(_ id: String) throws {
        let base = try #require(banco07.plantilla(id: id))
        var fallos: [String: [String]] = [:]
        for d in 1...6 {
            let p = MotorGeneradores.ajustada(base, dificultad: d)
            for semilla in UInt64(0)..<200 {
                guard let item = try? MotorGeneradores.generar(p, semilla: semilla, recursos: banco07.recursos) else { continue }
                for texto in RevisorTextos.textos(item) {
                    for tipo in RevisorTextos.fallos(texto) where (fallos[tipo]?.count ?? 0) < 3 { fallos[tipo, default: []].append("\(item.id): «\(texto.prefix(120))»") }
                }
            }
        }
        #expect(fallos.isEmpty, "\(fallos.map { "\($0.key): \($0.value)" }.sorted())")
    }

    @Test("Los ítems escritos a mano (aprobados) tampoco tienen fallos mecánicos")
    func estaticos() {
        var fallos: [String] = []
        for item in banco07.itemsEstaticos where item.validacion.estado == .aprobado {
            for texto in RevisorTextos.textos(item) { fallos += RevisorTextos.fallos(texto).map { "\(item.id) \($0): «\(texto.prefix(100))»" } }
        }
        #expect(fallos.isEmpty, "\(fallos.count): \(fallos.prefix(15))")
    }
}

// MARK: - §6 Política de privacidad y soporte

@Suite("Fase 07 · Web de privacidad y soporte")
struct Fase07WebTests {
    static let web = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appending(path: "docs/web")

    @Test("La app enlaza la privacidad publicada (no la provisional) y la página existe en docs/web")
    func enlaces() throws {
        #expect(EnlacesLegales.privacidad.absoluteString == "https://tinychat-up.github.io/educulter-web/privacidad.html")
        #expect(EnlacesLegales.soporte.absoluteString == "https://tinychat-up.github.io/educulter-web/soporte.html")
        #expect(EnlacesLegales.terminos.host == "www.apple.com")
        for pagina in ["index.html", "privacidad.html", "soporte.html"] {
            let html = try String(contentsOf: Self.web.appending(path: pagina), encoding: .utf8)
            #expect(html.contains("<html lang=\"es\">") && html.contains("name=\"viewport\""), "\(pagina)")
        }
        let privacidad = try String(contentsOf: Self.web.appending(path: "privacidad.html"), encoding: .utf8)
        for frase in ["Alejandro Payá Varea", "Privacidad y anuncios", "RGPD", "aepd.es", "UMP", "App Tracking Transparency"] {
            #expect(privacidad.contains(frase), "\(frase)")
        }
    }
}

// MARK: - §3 Rendimiento: operaciones del hilo principal (< 250 ms)

@Suite("Fase 07 · Tiempos del hilo principal", .serialized)
@MainActor
struct Fase07TiemposTests {
    /// Mediana de 5 medidas, en milisegundos.
    static func medir(_ bloque: () throws -> Void) rethrows -> Double {
        var t: [Double] = []
        for _ in 0..<5 {
            let inicio = ContinuousClock.now
            try bloque()
            let d = ContinuousClock.now - inicio
            t.append(Double(d.components.seconds) * 1000 + Double(d.components.attoseconds) / 1e15)
        }
        return t.sorted()[2]
    }

    /// Lo que la app hace en el hilo principal al tocar (simulador en Debug, con el contenido de
    /// Release y progreso jugado). Los tiempos se guardan para el informe (build/tiempos_07.txt).
    @Test("Hoy, sesión diaria, ronda de un área, Camino, Tribunal y registrar una respuesta: menos de 250 ms cada una")
    func operaciones() throws {
        let cargar = try Self.medir { _ = try CargadorContenido.desdeBundle().cargar(politica: .soloAprobados, semillaBase: 5) }
        let banco = try CargadorContenido.desdeBundle().cargar(politica: .soloAprobados, semillaBase: 5)
        let s = ServicioSesion(banco: banco, repositorio: RepositorioEnMemoria(), rng: GeneradorConSemilla(semilla: 3))
        #if DEBUG
        ProgresoDemo.jugar(s)
        #endif
        var tiempos: [(String, Double)] = [("cargar el contenido (arranque)", cargar)]
        tiempos.append(("estado de Hoy", try Self.medir { _ = try s.estadoHoy() }))
        tiempos.append(("preparar la sesión diaria (10 min)", try Self.medir { _ = try s.prepararSesion(duracion: .diez, foco: .mixto) }))
        tiempos.append(("preparar una ronda de Lengua", try Self.medir { _ = try s.prepararRonda(.area("LEN")) }))
        tiempos.append(("Camino de Matemáticas", try Self.medir { _ = try s.camino(area: "MAT") }))
        tiempos.append(("empezar un examen del Tribunal (2026 O)", try Self.medir { _ = try s.empezarExamen(.oficial("OF.2026.O")) }))
        tiempos.append(("empezar un simulacro generado", try Self.medir { _ = try s.empezarExamen(.simulacro(semilla: 7)) }))
        let ronda = try s.prepararRonda(.area("MAT"))
        let item = try #require(ronda.items.first.flatMap { banco.item(id: $0.itemId) })
        tiempos.append(("registrar una respuesta", try Self.medir {
            _ = try s.registrar(item: item, resultado: Evaluador.evaluar(RespuestaEjemplo.correcta(item.payload), para: item), usoPista: false, combo: 0, motivo: .enCurso)
        }))
        let texto = tiempos.map { "\($0.0): \(String(format: "%.0f", $0.1)) ms" }.joined(separator: "\n")
        if let raiz = ProcessInfo.processInfo.environment["SIMULATOR_HOST_HOME"] {
            try? texto.write(to: URL(fileURLWithPath: raiz).appendingPathComponent("Desktop/OpoCulter/build/tiempos_07.txt"), atomically: true, encoding: .utf8)
        }
        for (nombre, ms) in tiempos.dropFirst() { #expect(ms < 250, "\(nombre): \(ms) ms") }
    }
}

// MARK: - §2 VoiceOver: las figuras se describen sin dar la solución

@Suite("Fase 07 · Descripción de figuras y gráficos para VoiceOver")
struct Fase07DescripcionesTests {
    /// Campo de texto de un valor por su nombre (Mirror): «descripcion», «total», «resultado», «unidad».
    static func campo(_ v: Any, _ nombre: String) -> String? {
        Mirror(reflecting: v).children.first { $0.label == nombre }?.value as? String
    }

    @Test("Área, volumen y frecuencias: descripción no vacía, sin la operación y sin el resultado con su unidad (200 semillas × 6 niveles)")
    func sinSolucion() throws {
        let plantillas = banco07.plantillas.filter { $0.validacion.estado == .aprobado && [.figuraArea, .figuraVolumen, .frecuencias].contains($0.mecanica) }
        #expect(plantillas.count >= 18)
        var fallos: [String] = []
        for base in plantillas {
            for d in 1...6 {
                let p = MotorGeneradores.ajustada(base, dificultad: d)
                for semilla in UInt64(0)..<200 {
                    guard let item = try? MotorGeneradores.generar(p, semilla: semilla, recursos: banco07.recursos) else { continue }
                    let figura: Any
                    switch item.payload {
                    case .figuraArea(let f): figura = f
                    case .figuraVolumen(let f): figura = f
                    case .frecuencias(let f): figura = f
                    default: continue
                    }
                    let descripcion = Self.campo(figura, "descripcion") ?? ""
                    if descripcion.isEmpty { fallos.append("\(item.id): sin descripción"); continue }
                    if descripcion.contains("=") { fallos.append("\(item.id): la descripción lleva «=»") }
                    if let solucion = Self.campo(figura, "total") ?? Self.campo(figura, "resultado"), let unidad = Self.campo(figura, "unidad"),
                       descripcion.contains("\(solucion) \(unidad)") {
                        fallos.append("\(item.id): la descripción dice la solución «\(solucion) \(unidad)»")
                    }
                    if fallos.count > 5 { break }
                }
            }
        }
        #expect(fallos.isEmpty, "\(fallos.prefix(6))")
    }
}
