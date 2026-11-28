import Foundation

/// «Datos vivos» (MAT.EST.FREC, fase 05L §2): frecuencias absolutas, relativas, porcentajes y
/// sectores, con un gráfico de barras que crece con cada frecuencia absoluta correcta.
///
/// | Nivel | Tarea |
/// |---|---|
/// | 1 | Recuento de 8–12 fichas en 3 categorías → frecuencia absoluta |
/// | 2 | Recuento (total 10 o 20) → absoluta y relativa como fracción |
/// | 3 | Tabla con las absolutas (total 20, 25 o 50) → relativa en decimal, porcentaje y la suma |
/// | 4 | Perfil del examen: total no redondo (40, 80, 120, 125, 200) con una absoluta que falta a partir de su porcentaje o de su relativa (2026 O 19), o la probabilidad estimada como frecuencia relativa de aciertos entre intentos (2026 O 15) |
/// | 5 | Leer un gráfico de barras: cuántos más, qué fracción o qué porcentaje |
/// | 6 | Sectores: ángulo = fr · 360° (tabla), o del ángulo al porcentaje o a la frecuencia |
///
/// Los datos se eligen para que todo salga exacto (porcentajes con una cifra decimal como mucho).
/// El oráculo independiente de los tests recalcula cada casilla a partir de las absolutas.
struct GeneradorFrecuencias: GeneradorItems {
    let tipo = "frecuencias"
    let mecanicas: Set<Mecanica> = [.frecuencias]
    let marcadores: Set<String> = ["pregunta", "contexto"]

    typealias F = Payload.Frecuencias
    static let juego = "Datos vivos"

    /// Contextos inventados y neutros: título (con «{n}»), nombre de lo contado y categorías.
    struct Contexto {
        var titulo: String
        var unidad: String
        var categorias: [(String, String)]
    }

    static let contextos: [Contexto] = [
        Contexto(titulo: "Deporte favorito de {n} alumnos de 4.º", unidad: "alumnos",
                 categorias: [("Fútbol", "soccerball"), ("Baloncesto", "basketball.fill"), ("Natación", "figure.pool.swim"), ("Tenis", "tennisball.fill")]),
        Contexto(titulo: "{n} libros prestados en la biblioteca, por tipo", unidad: "libros",
                 categorias: [("Aventuras", "map"), ("Misterio", "magnifyingglass"), ("Cómic", "text.bubble"), ("Poesía", "text.quote")]),
        Contexto(titulo: "Menú elegido por {n} alumnos en el comedor", unidad: "alumnos",
                 categorias: [("Pasta", "fork.knife"), ("Pescado", "fish"), ("Verduras", "leaf"), ("Arroz", "takeoutbag.and.cup.and.straw")]),
        Contexto(titulo: "Excursión preferida por {n} alumnos", unidad: "alumnos",
                 categorias: [("Museo", "building.columns"), ("Granja", "hare"), ("Playa", "beach.umbrella"), ("Montaña", "mountain.2")]),
        Contexto(titulo: "Cómo llegan al colegio {n} alumnos", unidad: "alumnos",
                 categorias: [("Andando", "figure.walk"), ("En bici", "bicycle"), ("En coche", "car"), ("En autobús", "bus")]),
    ]

    /// Contextos de la probabilidad estimada (2026 O 15): fila, intentos, aciertos y el suceso.
    static let contextosEstimada: [(titulo: String, fila: String, intentos: String, aciertos: String, suceso: String)] = [
        ("Tiros libres de una jugadora del equipo del colegio", "Partido", "Lanzados", "Encestados", "enceste su próximo tiro libre"),
        ("Penaltis del equipo de fútbol sala del colegio", "Partido", "Lanzados", "Marcados", "marque el próximo penalti"),
        ("Semillas del huerto escolar", "Semana", "Plantadas", "Germinadas", "germine la próxima semilla que se plante"),
    ]

    static func t(_ v: Racional) -> String { FormatoNumero.numero(v) }
    static func dec(_ v: Racional) -> Int? { FormatoNumero.decimal(v).map { $0.split(separator: ",").dropFirst().first?.count ?? 0 } }

    /// `total` repartido en `k` frecuencias ≥ 1 que cumplen `vale` (todas distintas si `distintas`).
    static func reparto(_ total: Int, _ k: Int, rng: inout GeneradorConSemilla, distintas: Bool = false, vale: (Int) -> Bool = { _ in true }) -> [Int]? {
        for _ in 0..<400 {
            var f = Array(repeating: 0, count: k)
            var resto = total
            for i in 0..<(k - 1) {
                let maximo = resto - (k - 1 - i)
                guard maximo >= 1 else { break }
                f[i] = rng.entero(1...max(1, min(maximo, total * 2 / k)))
                resto -= f[i]
            }
            f[k - 1] = resto
            if f.allSatisfy({ $0 >= 1 && vale($0) }) && (!distintas || Set(f).count == k) { return f }
        }
        return nil
    }

    struct Caso {
        var payload: F
        var enunciado: String
        var pasos: [PasoResuelto]
        var explicacion: String
        var clave: String
        var datos: [String: String]
        var pista: String
    }

    // MARK: Piezas comunes

    static func categorias(_ c: Contexto, _ f: [Int], rng: inout GeneradorConSemilla) -> [F.Categoria] {
        zip(c.categorias.prefix(f.count), f).enumerated().map { i, par in
            F.Categoria(id: "c\(i + 1)", nombre: par.0.0, simbolo: par.0.1, absoluta: par.1)
        }
    }

    static func fichas(_ cats: [F.Categoria], rng: inout GeneradorConSemilla) -> [F.Ficha] {
        let todas = cats.flatMap { c in Array(repeating: c.id, count: c.absoluta) }
        return rng.barajar(todas).enumerated().map { F.Ficha(id: "f\($0.offset + 1)", categoria: $0.element) }
    }

    static func titulo(_ c: Contexto, _ n: Int) -> String { c.titulo.replacingOccurrences(of: "{n}", with: "\(n)") }

    /// Casilla de la frecuencia relativa o del porcentaje con sus errores típicos.
    static func celdaRelativa(_ cat: F.Categoria, n: Int, columna: String, comoFraccion: Bool) -> F.Celda {
        let fr = rac(cat.absoluta, n)
        let valor: String
        var erroneos: [String: String] = ["invertida": t(rac(n, cat.absoluta) * (columna == "porcentaje" ? rac(100) : rac(1)))]
        switch columna {
        case "porcentaje":
            valor = t(fr * rac(100))
            erroneos["sinPor100"] = t(fr)
        default:
            valor = comoFraccion ? "\(cat.absoluta)/\(n)" : t(fr)
        }
        return F.Celda(id: "\(cat.id)_\(columna)", categoria: cat.id, columna: columna, valor: valor, dada: false,
                       erroneos: erroneos.filter { Racional.interpretar($0.value)?.valor != Racional.interpretar(valor)?.valor })
    }

    static func celdaAbsoluta(_ cat: F.Categoria, dada: Bool, recuento: Bool = false) -> F.Celda {
        var erroneos: [String: String] = [:]
        if recuento {
            erroneos["recuentoMas"] = "\(cat.absoluta + 1)"
            if cat.absoluta > 1 { erroneos["recuentoMenos"] = "\(cat.absoluta - 1)" }
        }
        return F.Celda(id: "\(cat.id)_absoluta", categoria: cat.id, columna: "absoluta", valor: "\(cat.absoluta)", dada: dada, erroneos: erroneos)
    }

    static func filaTotal(_ n: Int, columnas: [String], porRellenar: Set<String> = []) -> [F.Celda] {
        columnas.map { col in
            let valor = ["absoluta": "\(n)", "relativa": "1", "porcentaje": "100", "angulo": "360"][col] ?? ""
            return F.Celda(id: "total_\(col)", categoria: nil, columna: col, valor: valor, dada: !porRellenar.contains(col),
                           siFalla: porRellenar.contains(col) ? "noSuma" : nil)
        }
    }

    static let columnasNombre = ["absoluta": "Frecuencia absoluta", "relativa": "Frecuencia relativa", "porcentaje": "Porcentaje (%)", "angulo": "Ángulo (°)"]
    static func columnas(_ ids: [String]) -> [F.Columna] { ids.map { F.Columna(id: $0, titulo: columnasNombre[$0] ?? $0) } }

    static func descripcion(_ titulo: String, _ cats: [F.Categoria], _ celdas: [F.Celda], _ cols: [F.Columna]) -> String {
        let filas = cats.map { cat -> String in
            let datos = cols.compactMap { col -> String? in
                guard let c = celdas.first(where: { $0.categoria == cat.id && $0.columna == col.id }) else { return nil }
                return "\(col.titulo.lowercased()): \(c.dada ? c.valor : "sin completar")"
            }
            return "\(cat.nombre), " + datos.joined(separator: ", ")
        }
        return "Tabla \(titulo). " + filas.joined(separator: "; ") + "."
    }

    // MARK: Niveles

    /// Niveles 1 y 2: recuento con fichas (y en el 2, la relativa como fracción).
    func recuento(_ nivel: Int, rng: inout GeneradorConSemilla) -> Caso? {
        let c = rng.elemento(Self.contextos)
        let n = nivel == 1 ? rng.entero(8...12) : rng.elemento([10, 20])
        let k = nivel == 1 ? 3 : rng.entero(3...4)
        guard let f = Self.reparto(n, k, rng: &rng, distintas: nivel == 1) else { return nil }
        let cats = Self.categorias(c, f, rng: &rng)
        let fichas = Self.fichas(cats, rng: &rng)
        let ids = nivel == 1 ? ["absoluta"] : ["absoluta", "relativa"]
        var celdas = cats.map { Self.celdaAbsoluta($0, dada: false, recuento: true) }
        if nivel == 2 { celdas += cats.map { Self.celdaRelativa($0, n: n, columna: "relativa", comoFraccion: true) } }
        celdas += Self.filaTotal(n, columnas: ids)
        let titulo = Self.titulo(c, n)
        let cols = Self.columnas(ids)
        let p = F(titulo: titulo, categorias: cats, fichas: fichas, columnas: cols, celdas: celdas, total: n, grafico: .barras,
                  graficoCompleto: false, rotularAngulos: false, pregunta: nil, descripcion: Self.descripcion(titulo, cats, celdas, cols))
        let primera = cats[0]
        var pasos = [Pasos.dato("Lleva cada ficha a su categoría y cuenta las marcas", cats.map { "\($0.nombre): \($0.absoluta)" }.joined(separator: "; "),
                                porque: "porque la frecuencia absoluta es el número de veces que aparece cada dato"),
                     Pasos.op("Comprueba que el recuento suma el total", cats.map { "\($0.absoluta)" }.joined(separator: " + "), rac(n))]
        if nivel == 2 {
            pasos.append(Pasos.dato("Divide cada frecuencia absoluta entre el total", "\(primera.nombre): \(primera.absoluta)/\(n)",
                                    porque: "porque la frecuencia relativa es la parte del total que corresponde a cada dato"))
        }
        pasos.append(Pasos.solucion("Completa la tabla", payload: .frecuencias(p)))
        return Caso(payload: p, enunciado: nivel == 1 ? "Cuenta los datos y completa la frecuencia absoluta de cada categoría."
                                                         : "Cuenta los datos y completa la tabla: la frecuencia absoluta y la relativa, como fracción.",
                    pasos: pasos,
                    explicacion: "Recuento: \(cats.map { "\($0.nombre) \($0.absoluta)" }.joined(separator: ", ")); total \(n)."
                        + (nivel == 2 ? " Frecuencia relativa = absoluta : total (por ejemplo, \(primera.absoluta)/\(n))." : ""),
                    clave: "recuento\(nivel)|\(c.titulo)|\(f.map(String.init).joined(separator: ","))",
                    datos: ["nivel": "\(nivel)", "n": "\(n)", "absolutas": f.map(String.init).joined(separator: ";")],
                    pista: "Toca cada ficha y después su categoría: cada ficha es una marca.")
    }

    /// Nivel 3: relativa en decimal y porcentaje, con la comprobación de la suma.
    func relativas(_ rng: inout GeneradorConSemilla) -> Caso? {
        let c = rng.elemento(Self.contextos)
        let n = rng.elemento([20, 25, 50])
        let k = rng.entero(3...4)
        guard let f = Self.reparto(n, k, rng: &rng) else { return nil }
        let cats = Self.categorias(c, f, rng: &rng)
        let ids = ["absoluta", "relativa", "porcentaje"]
        var celdas = cats.map { Self.celdaAbsoluta($0, dada: true) }
        celdas += cats.map { Self.celdaRelativa($0, n: n, columna: "relativa", comoFraccion: false) }
        celdas += cats.map { Self.celdaRelativa($0, n: n, columna: "porcentaje", comoFraccion: false) }
        celdas += Self.filaTotal(n, columnas: ids, porRellenar: ["relativa", "porcentaje"])
        let titulo = Self.titulo(c, n)
        let cols = Self.columnas(ids)
        let p = F(titulo: titulo, categorias: cats, fichas: [], columnas: cols, celdas: celdas, total: n, grafico: .barras,
                  graficoCompleto: false, rotularAngulos: false, pregunta: nil, descripcion: Self.descripcion(titulo, cats, celdas, cols))
        let a = cats[0]
        let pasos = [Pasos.op("Divide la absoluta entre el total (\(a.nombre))", "\(a.absoluta) : \(n)", rac(a.absoluta, n),
                              porque: "porque la frecuencia relativa es la absoluta entre el total"),
                     Pasos.op("Multiplica por 100 para el porcentaje", "\(Self.t(rac(a.absoluta, n))) · 100", rac(a.absoluta * 100, n)),
                     Pasos.dato("Comprueba la suma", "relativas: 1; porcentajes: 100"),
                     Pasos.solucion("Completa la tabla", payload: .frecuencias(p))]
        return Caso(payload: p, enunciado: "Completa la frecuencia relativa (en decimal), el porcentaje y la fila del total.",
                    pasos: pasos, explicacion: "Frecuencia relativa = absoluta : \(n); porcentaje = relativa · 100. Las relativas suman 1 y los porcentajes, 100.",
                    clave: "relativas|\(c.titulo)|\(n)|\(f.map(String.init).joined(separator: ","))",
                    datos: ["nivel": "3", "n": "\(n)", "absolutas": f.map(String.init).joined(separator: ";")],
                    pista: "Divide cada frecuencia absoluta entre el total y multiplica por 100 para el porcentaje.")
    }

    /// Nivel 4 (2026 O 19): total no redondo, una absoluta que falta a partir de su porcentaje o relativa.
    func perfilTabla(_ rng: inout GeneradorConSemilla) -> Caso? {
        let c = rng.elemento(Self.contextos)
        let n = rng.elemento([40, 80, 120, 125, 200])
        let k = 4
        let vale: (Int) -> Bool = { f in Self.dec(rac(f * 100, n)).map { $0 <= 1 } ?? false }
        guard let f = Self.reparto(n, k, rng: &rng, vale: vale) else { return nil }
        let cats = Self.categorias(c, f, rng: &rng)
        let falta = rng.entero(0...(k - 1))
        let desdePorcentaje = rng.probabilidad(0.5)
        let ids = ["absoluta", "relativa", "porcentaje"]
        var celdas: [F.Celda] = []
        for (i, cat) in cats.enumerated() {
            let fr = rac(cat.absoluta, n)
            if i == falta {
                // La absoluta que falta: dada su relativa o su porcentaje.
                var abs = Self.celdaAbsoluta(cat, dada: false)
                abs.erroneos = desdePorcentaje ? ["desdePorcentaje": Self.t(fr * rac(100) * rac(n))] : ["invertida": Self.t(rac(n * n, cat.absoluta))]
                abs.erroneos = abs.erroneos.filter { $0.value != abs.valor }
                celdas.append(abs)
                var rel = Self.celdaRelativa(cat, n: n, columna: "relativa", comoFraccion: false)
                var por = Self.celdaRelativa(cat, n: n, columna: "porcentaje", comoFraccion: false)
                if desdePorcentaje { por.dada = true; por.erroneos = [:] } else { rel.dada = true; rel.erroneos = [:] }
                celdas += [rel, por]
            } else {
                celdas += [Self.celdaAbsoluta(cat, dada: true), Self.celdaRelativa(cat, n: n, columna: "relativa", comoFraccion: false),
                           Self.celdaRelativa(cat, n: n, columna: "porcentaje", comoFraccion: false)]
            }
        }
        celdas += Self.filaTotal(n, columnas: ids, porRellenar: ["relativa", "porcentaje"])
        let titulo = Self.titulo(c, n)
        let cols = Self.columnas(ids)
        let p = F(titulo: titulo, categorias: cats, fichas: [], columnas: cols, celdas: celdas, total: n, grafico: .barras,
                  graficoCompleto: false, rotularAngulos: false, pregunta: nil, descripcion: Self.descripcion(titulo, cats, celdas, cols))
        let x = cats[falta]
        let dato = desdePorcentaje ? "\(Self.t(rac(x.absoluta * 100, n))) %" : Self.t(rac(x.absoluta, n))
        let pasos = [
            desdePorcentaje
                ? Pasos.op("Halla la absoluta de \(x.nombre) a partir de su porcentaje", "\(n) · \(Self.t(rac(x.absoluta * 100, n))) : 100", rac(x.absoluta),
                           porque: "porque el porcentaje es la parte de cada 100 y hay \(n) datos")
                : Pasos.op("Halla la absoluta de \(x.nombre) a partir de su relativa", "\(Self.t(rac(x.absoluta, n))) · \(n)", rac(x.absoluta),
                           porque: "porque la relativa es la absoluta entre el total: absoluta = relativa · total"),
            Pasos.op("Calcula las relativas que faltan (\(cats[(falta + 1) % k].nombre))", "\(cats[(falta + 1) % k].absoluta) : \(n)", rac(cats[(falta + 1) % k].absoluta, n)),
            Pasos.dato("Comprueba la suma", "relativas: 1; porcentajes: 100"),
            Pasos.solucion("Completa la tabla", payload: .frecuencias(p)),
        ]
        return Caso(payload: p, enunciado: "Completa la tabla de frecuencias. A \(x.nombre) le falta la frecuencia absoluta: tienes su \(desdePorcentaje ? "porcentaje" : "frecuencia relativa") (\(dato)).",
                    pasos: pasos, explicacion: "Absoluta = relativa · total; relativa = absoluta : \(n); porcentaje = relativa · 100.",
                    clave: "perfil|\(c.titulo)|\(n)|\(f.map(String.init).joined(separator: ","))|\(falta)|\(desdePorcentaje)",
                    datos: ["nivel": "4", "n": "\(n)", "absolutas": f.map(String.init).joined(separator: ";"), "falta": "\(falta)"],
                    pista: "Si sabes el porcentaje o la relativa y el total, la absoluta es relativa · total.")
    }

    /// Nivel 4 (2026 O 15): probabilidad estimada = frecuencia relativa de aciertos entre intentos.
    func estimada(_ rng: inout GeneradorConSemilla) -> Caso? {
        let c = rng.elemento(Self.contextosEstimada)
        let filas = 5
        let intentos = (0..<filas).map { _ in rng.entero(6...16) }
        let aciertos = intentos.map { rng.entero(max(1, $0 / 3)...($0 - 1)) }
        let (ti, ta) = (intentos.reduce(0, +), aciertos.reduce(0, +))
        let sol = rac(ta, ti)
        let cats = (0..<filas).map { i in F.Categoria(id: "c\(i + 1)", nombre: "\(c.fila) \(i + 1).º", simbolo: "number", absoluta: aciertos[i]) }
        var celdas: [F.Celda] = []
        for (i, cat) in cats.enumerated() {
            celdas.append(F.Celda(id: "\(cat.id)_intentos", categoria: cat.id, columna: "intentos", valor: "\(intentos[i])", dada: true))
            celdas.append(F.Celda(id: "\(cat.id)_aciertos", categoria: cat.id, columna: "aciertos", valor: "\(aciertos[i])", dada: true))
        }
        celdas.append(F.Celda(id: "total_intentos", categoria: nil, columna: "intentos", valor: "\(ti)", dada: false))
        celdas.append(F.Celda(id: "total_aciertos", categoria: nil, columna: "aciertos", valor: "\(ta)", dada: false))
        let cols = [F.Columna(id: "intentos", titulo: c.intentos), F.Columna(id: "aciertos", titulo: c.aciertos)]
        var erroneos = ["invertida": "\(ti)/\(ta)", "unaFila": "\(aciertos[filas - 1])/\(intentos[filas - 1])", "otraCategoria": "\(ta)/\(ti - ta)"]
        erroneos = erroneos.filter { Racional.interpretar($0.value)?.valor != sol }
        let pregunta = F.Pregunta(texto: "Probabilidad estimada de que \(c.suceso) (en fracción o en decimal)", valor: "\(ta)/\(ti)", erroneos: erroneos)
        let p = F(titulo: c.titulo, categorias: cats, fichas: [], columnas: cols, celdas: celdas, total: ti, grafico: nil,
                  graficoCompleto: true, rotularAngulos: false, pregunta: pregunta, descripcion: Self.descripcion(c.titulo, cats, celdas, cols))
        let pasos = [Pasos.op("Suma los intentos", intentos.map(String.init).joined(separator: " + "), rac(ti)),
                     Pasos.op("Suma los aciertos", aciertos.map(String.init).joined(separator: " + "), rac(ta)),
                     Pasos.dato("Divide aciertos entre intentos", "\(ta)/\(ti)", porque: "porque la probabilidad estimada es la frecuencia relativa de los aciertos"),
                     Pasos.solucion("Escribe la probabilidad estimada", payload: .frecuencias(p))]
        return Caso(payload: p, enunciado: "\(c.titulo). Completa los totales y calcula la probabilidad estimada de que \(c.suceso). No hace falta el porcentaje: puedes responder con una fracción.",
                    pasos: pasos, explicacion: "Intentos: \(ti); aciertos: \(ta). Probabilidad estimada = frecuencia relativa = \(ta)/\(ti).",
                    clave: "estimada|\(c.titulo)|\(intentos.map(String.init).joined(separator: ","))|\(aciertos.map(String.init).joined(separator: ","))",
                    datos: ["nivel": "4", "estimada": "1", "intentos": intentos.map(String.init).joined(separator: ";"), "aciertos": aciertos.map(String.init).joined(separator: ";")],
                    pista: "Suma todos los intentos y todos los aciertos; la probabilidad estimada es aciertos entre intentos.")
    }

    /// Nivel 5: leer el gráfico de barras (cuántos más, qué fracción, qué porcentaje).
    func lectura(_ rng: inout GeneradorConSemilla) -> Caso? {
        let c = rng.elemento(Self.contextos)
        let n = rng.elemento([20, 25, 40, 50, 80, 100, 125, 200])
        guard let f = Self.reparto(n, 4, rng: &rng, distintas: true) else { return nil }
        let cats = Self.categorias(c, f, rng: &rng)
        let (a, b) = (cats[rng.entero(0...3)], cats[rng.entero(0...3)])
        guard a.id != b.id, a.absoluta != b.absoluta else { return nil }
        let tipoPregunta = rng.elemento(["mas", "fraccion", "porcentaje"])
        let pregunta: F.Pregunta
        let pasoClave: PasoResuelto
        switch tipoPregunta {
        case "mas":
            let (mayor, menor) = a.absoluta > b.absoluta ? (a, b) : (b, a)
            pregunta = F.Pregunta(texto: "¿Cuántos \(c.unidad) más hay en «\(mayor.nombre)» que en «\(menor.nombre)»?", valor: "\(mayor.absoluta - menor.absoluta)",
                                  erroneos: [:], unidad: c.unidad)
            pasoClave = Pasos.op("Resta las dos barras", "\(mayor.absoluta) − \(menor.absoluta)", rac(mayor.absoluta - menor.absoluta),
                                 porque: "porque «cuántos más» es la diferencia entre las dos frecuencias")
        case "fraccion":
            pregunta = F.Pregunta(texto: "¿Qué fracción del total corresponde a «\(a.nombre)»?", valor: "\(a.absoluta)/\(n)",
                                  erroneos: ["invertida": "\(n)/\(a.absoluta)", "otraCategoria": "\(a.absoluta)/\(b.absoluta)"].filter { Racional.interpretar($0.value)?.valor != rac(a.absoluta, n) })
            pasoClave = Pasos.dato("Divide la barra entre el total", "\(a.absoluta)/\(n)", porque: "porque la fracción del total es la frecuencia relativa")
        default:
            guard Self.dec(rac(a.absoluta * 100, n)).map({ $0 <= 1 }) == true else { return nil }
            let pct = rac(a.absoluta * 100, n)
            var e = ["sinPor100": Self.t(rac(a.absoluta, n)), "invertida": Self.t(rac(n * 100, a.absoluta))]
            if let x = FormatoNumero.decimal(rac(a.absoluta * 100, b.absoluta)) { e["otraCategoria"] = x }
            pregunta = F.Pregunta(texto: "¿Qué porcentaje del total corresponde a «\(a.nombre)»?", valor: Self.t(pct),
                                  erroneos: e.filter { Racional.interpretar($0.value)?.valor != pct }, unidad: "%")
            pasoClave = Pasos.op("Divide entre el total y multiplica por 100", "\(a.absoluta) : \(n) · 100", pct,
                                 porque: "porque el porcentaje es la frecuencia relativa por 100")
        }
        let titulo = Self.titulo(c, n)
        let p = F(titulo: titulo, categorias: cats, fichas: [], columnas: [], celdas: [], total: n, grafico: .barras,
                  graficoCompleto: true, rotularAngulos: false, pregunta: pregunta,
                  descripcion: "Gráfico de barras \(titulo). " + cats.map { "\($0.nombre): \($0.absoluta)" }.joined(separator: "; ") + ".")
        let pasos = [Pasos.dato("Lee las barras", cats.map { "\($0.nombre): \($0.absoluta)" }.joined(separator: "; ")), pasoClave,
                     Pasos.solucion("Escribe la respuesta", payload: .frecuencias(p))]
        return Caso(payload: p, enunciado: "Lee el gráfico de barras y responde.", pasos: pasos,
                    explicacion: "Datos del gráfico: \(cats.map { "\($0.nombre) \($0.absoluta)" }.joined(separator: ", ")); total \(n).",
                    clave: "lectura|\(c.titulo)|\(n)|\(f.map(String.init).joined(separator: ","))|\(tipoPregunta)|\(a.id)|\(b.id)",
                    datos: ["nivel": "5", "n": "\(n)", "absolutas": f.map(String.init).joined(separator: ";"), "pregunta": tipoPregunta, "a": a.id, "b": b.id],
                    pista: "Lee la altura de cada barra; el total es la suma de todas.")
    }

    /// Nivel 6: sectores (ángulo = fr · 360°, o al revés).
    func sectores(_ rng: inout GeneradorConSemilla) -> Caso? {
        let c = rng.elemento(Self.contextos)
        let n = rng.elemento([12, 18, 24, 30, 36, 40, 45, 60, 72, 90, 120])
        let k = rng.entero(3...4)
        guard let f = Self.reparto(n, k, rng: &rng, distintas: true, vale: { (360 * $0) % n == 0 }) else { return nil }
        let cats = Self.categorias(c, f, rng: &rng)
        let titulo = Self.titulo(c, n)
        if rng.probabilidad(0.5) {
            // De la tabla al ángulo.
            let ids = ["absoluta", "angulo"]
            var celdas = cats.map { Self.celdaAbsoluta($0, dada: true) }
            celdas += cats.map { cat in
                F.Celda(id: "\(cat.id)_angulo", categoria: cat.id, columna: "angulo", valor: "\(360 * cat.absoluta / n)", dada: false,
                        erroneos: ["por100": Self.t(rac(100 * cat.absoluta, n))].filter { Racional.interpretar($0.value)?.valor != rac(360 * cat.absoluta, n) })
            }
            celdas += Self.filaTotal(n, columnas: ids, porRellenar: ["angulo"])
            let cols = Self.columnas(ids)
            let p = F(titulo: titulo, categorias: cats, fichas: [], columnas: cols, celdas: celdas, total: n, grafico: .sectores,
                      graficoCompleto: false, rotularAngulos: false, pregunta: nil, descripcion: Self.descripcion(titulo, cats, celdas, cols))
            let a = cats[0]
            let pasos = [Pasos.op("Calcula la relativa de \(a.nombre)", "\(a.absoluta) : \(n)", rac(a.absoluta, n)),
                         Pasos.op("Multiplica por 360°", "\(Self.t(rac(a.absoluta, n))) · 360", rac(360 * a.absoluta, n), porque: "porque el círculo entero son 360°"),
                         Pasos.dato("Comprueba la suma", "los ángulos suman 360°"),
                         Pasos.solucion("Completa la tabla", payload: .frecuencias(p))]
            return Caso(payload: p, enunciado: "Completa el ángulo de cada sector del gráfico y la fila del total.", pasos: pasos,
                        explicacion: "Ángulo = frecuencia relativa · 360° = absoluta : \(n) · 360°.",
                        clave: "sectores|tabla|\(c.titulo)|\(n)|\(f.map(String.init).joined(separator: ","))",
                        datos: ["nivel": "6", "n": "\(n)", "absolutas": f.map(String.init).joined(separator: ";"), "sectores": "tabla"],
                        pista: "Ángulo = frecuencia relativa · 360°.")
        }
        // Del ángulo al porcentaje o a la frecuencia.
        let a = cats[rng.entero(0...(k - 1))]
        let angulo = 360 * a.absoluta / n
        let aFrecuencia = rng.probabilidad(0.5)
        let pregunta: F.Pregunta
        let paso: PasoResuelto
        if aFrecuencia {
            pregunta = F.Pregunta(texto: "Si en total son \(n) \(c.unidad), ¿cuántos corresponden a «\(a.nombre)»?", valor: "\(a.absoluta)",
                                  erroneos: ["por100": Self.t(rac(angulo * n, 100))].filter { Racional.interpretar($0.value)?.valor != rac(a.absoluta) }, unidad: c.unidad)
            paso = Pasos.op("Divide el ángulo entre 360° y multiplica por el total", "\(angulo) : 360 · \(n)", rac(a.absoluta), porque: "porque el sector es la parte de 360° que le corresponde")
        } else {
            let pct = rac(angulo * 100, 360)
            guard Self.dec(pct).map({ $0 <= 1 }) == true else { return nil }
            pregunta = F.Pregunta(texto: "¿Qué porcentaje del total corresponde a «\(a.nombre)»?", valor: Self.t(pct),
                                  erroneos: ["por100": "\(angulo)"].filter { Racional.interpretar($0.value)?.valor != pct }, unidad: "%")
            paso = Pasos.op("Divide el ángulo entre 360° y multiplica por 100", "\(angulo) : 360 · 100", pct, porque: "porque el sector es la parte de 360° que le corresponde")
        }
        let p = F(titulo: titulo, categorias: cats, fichas: [], columnas: [], celdas: [], total: n, grafico: .sectores,
                  graficoCompleto: true, rotularAngulos: true, pregunta: pregunta,
                  descripcion: "Gráfico de sectores \(titulo). " + cats.map { "\($0.nombre): \(360 * $0.absoluta / n)°" }.joined(separator: "; ") + ".")
        let pasos = [Pasos.dato("Lee el ángulo de «\(a.nombre)»", "\(angulo)°"), paso, Pasos.solucion("Escribe la respuesta", payload: .frecuencias(p))]
        return Caso(payload: p, enunciado: "Lee el gráfico de sectores y responde.", pasos: pasos,
                    explicacion: "«\(a.nombre)» ocupa \(angulo)° de 360°: \(angulo) : 360 = \(Self.t(rac(angulo, 360))) del total.",
                    clave: "sectores|lectura|\(c.titulo)|\(n)|\(f.map(String.init).joined(separator: ","))|\(a.id)|\(aFrecuencia)",
                    datos: ["nivel": "6", "n": "\(n)", "absolutas": f.map(String.init).joined(separator: ";"), "sectores": aFrecuencia ? "frecuencia" : "porcentaje", "a": a.id],
                    pista: "El círculo entero son 360°: divide el ángulo entre 360.")
    }

    // MARK: Muestra

    static let feedback: [String: String] = [
        "invertida": "Has dividido al revés: la frecuencia relativa es la absoluta entre el total.",
        "recuentoMas": "Revisa el recuento: te sobra un dato o has contado uno dos veces.",
        "recuentoMenos": "Revisa el recuento: te has dejado algún dato.",
        "noSuma": "Las frecuencias relativas suman 1, los porcentajes 100 y los ángulos 360°.",
        "sinPor100": "Eso es el decimal: para el porcentaje, multiplícalo por 100.",
        "desdePorcentaje": "Pasa el porcentaje a decimal (divide entre 100) antes de multiplicar por el total.",
        "otraCategoria": "Calcula sobre el total, no sobre otra categoría.",
        "unaFila": "Usa los totales de todas las filas, no una sola.",
        "por100": "En los sectores el total son 360°, no 100.",
    ]

    func muestra(_ p: Plantilla, recursos: RecursosGeneradores, rng: inout GeneradorConSemilla) throws -> Muestra {
        let nivel = min(max(p.dificultad, 1), 6)
        for _ in 0..<500 {
            let caso: Caso?
            switch nivel {
            case 1, 2: caso = recuento(nivel, rng: &rng)
            case 3: caso = relativas(&rng)
            case 4: caso = rng.probabilidad(0.5) ? perfilTabla(&rng) : estimada(&rng)
            case 5: caso = lectura(&rng)
            default: caso = sectores(&rng)
            }
            guard let c = caso else { continue }
            let codigos = Set(c.payload.celdas.flatMap { Array($0.erroneos.keys) + ($0.siFalla.map { [$0] } ?? []) } + (c.payload.pregunta?.erroneos.keys.map { $0 } ?? []))
            let errores = codigos.sorted().compactMap { k in Self.feedback[k].map { ErrorHabitual(respuesta: k, feedback: $0) } }
            var datos = c.datos
            datos["solucion"] = c.payload.textoSolucion
            return Muestra(clave: c.clave, valores: ["pregunta": c.enunciado], payload: .frecuencias(c.payload), explicacion: c.explicacion,
                           erroresHabituales: errores, pistas: [c.pista],
                           complejidad: Double(nivel) + Double(c.payload.celdasPorRellenar.count) * 0.02 + (c.payload.pregunta == nil ? 0 : 0.1),
                           datos: datos, juego: Self.juego).conPasos(c.pasos)
        }
        throw ErrorGenerador.sinCaso(tipo)
    }

    func enumerar(_ p: Plantilla, recursos: RecursosGeneradores, limite: Int) -> [String] {
        enumerarPorSemillas(self, p, recursos: recursos, limite: limite)
    }
}
