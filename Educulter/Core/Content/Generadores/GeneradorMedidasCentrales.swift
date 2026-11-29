import Foundation

/// Media, moda, mediana y rango (MAT.EST.CENTRAL, fase 05L §3). La competencia ya existía con la
/// plantilla G01 (`estadisticaBasica`); este generador añade la media desde una tabla de
/// frecuencias, la moda como elección (con dos modas: «las dos») y la mediana con N par.
///
/// | Nivel | Lista | Tabla de frecuencias |
/// |---|---|---|
/// | 1 | 5 enteros (1–10), media entera | 3 valores, N ≤ 10, media entera |
/// | 2 | 6–7 enteros (1–20) | 3–4 valores, N 10–20 |
/// | 3 | 7–9 enteros (1–30), media con 1 decimal | 4 valores, N 15–25 |
/// | 4 | 6–8 decimales (una cifra) | notas 4–9 en 5 filas, N 20–30 |
/// | 5 | 8–9 enteros (10–100) | 5 valores, N 25–40 |
/// | 6 | 8–10 decimales | valores decimales, N 30–40 |
///
/// La mediana usa N impar en los niveles 1–2 y N par desde el 3 (media de los dos centrales).
/// Los distractores son errores reales calculados: media sin ponderar, mediana sin ordenar, el
/// valor mayor como moda, uno solo de los dos centrales, dividir entre los valores distintos.
struct GeneradorMedidasCentrales: GeneradorItems {
    let tipo = "medidasCentrales"
    let mecanicas: Set<Mecanica> = [.numerico, .eleccion]
    let marcadores: Set<String> = ["pregunta", "contexto"]

    enum Pregunta: String { case media, mediaTabla, moda, mediana, rango, medianaTabla, rangoTabla }

    static func f(_ v: Racional) -> String { FormatoNumero.numero(v) }
    /// División de racionales con divisor distinto de cero (aquí, siempre).
    static func div(_ a: Racional, _ b: Racional) -> Racional { (a / b) ?? rac(0) }
    static func decimales(_ v: Racional) -> Int? {
        guard let t = FormatoNumero.decimal(v) else { return nil }
        return t.split(separator: ",").dropFirst().first?.count ?? 0
    }

    /// Contextos de listas: (frase con «n», unidad opcional del dato, admite decimales).
    static let contextosLista: [(String, Bool)] = [
        ("Estos son los puntos de un equipo en {n} partidos", false),
        ("Estos son los libros que ha leído cada alumno de un grupo de {n}", false),
        ("Estos son los minutos que tardó el autobús escolar en llegar durante {n} días", false),
        ("Estas son las notas de un alumno en {n} exámenes", true),
        ("Estas son las temperaturas a mediodía (en °C) durante {n} días", true),
        ("Estos son los kilos de fruta que se gastaron en el comedor durante {n} días", true),
    ]
    /// Contexto de una tabla de frecuencias: cómo se lee cada fila («2 hermanos → 9 alumnos»,
    /// «nota 7 → 4 alumnos»), si admite valores decimales y el valor máximo con sentido.
    struct ContextoTabla {
        var titulo: String
        var valor: (uno: String, varios: String)
        /// El nombre va delante del número («nota 7»).
        var nombreDelante = false
        var frecuencia: (uno: String, varios: String)
        var decimales: Bool
        var maximo: Double

        func fila(_ v: Racional, _ f: Int) -> String {
            let n = FormatoNumero.numero(v)
            let valorTexto = nombreDelante ? "\(valor.uno) \(n)" : "\(n) \(v == rac(1) ? valor.uno : valor.varios)"
            return "\(valorTexto) → \(f) \(f == 1 ? frecuencia.uno : frecuencia.varios)"
        }
    }

    static let contextosTabla: [ContextoTabla] = [
        ContextoTabla(titulo: "Hermanos que tiene cada alumno de una clase", valor: ("hermano", "hermanos"), frecuencia: ("alumno", "alumnos"), decimales: false, maximo: 6),
        ContextoTabla(titulo: "Goles que marcó un equipo en cada partido de la liga escolar", valor: ("gol", "goles"), frecuencia: ("partido", "partidos"), decimales: false, maximo: 8),
        ContextoTabla(titulo: "Libros prestados cada día en la biblioteca del colegio", valor: ("libro", "libros"), frecuencia: ("día", "días"), decimales: false, maximo: 12),
        ContextoTabla(titulo: "Notas de un examen de Matemáticas", valor: ("nota", "nota"), nombreDelante: true, frecuencia: ("alumno", "alumnos"), decimales: true, maximo: 10),
        ContextoTabla(titulo: "Horas que dedican a leer cada semana los alumnos de un curso", valor: ("hora", "horas"), frecuencia: ("alumno", "alumnos"), decimales: true, maximo: 8),
        ContextoTabla(titulo: "Temperatura a mediodía durante varios días de invierno (en °C)", valor: ("°C", "°C"), frecuencia: ("día", "días"), decimales: true, maximo: 15),
    ]

    // MARK: Datos por nivel

    static func valoresLista(_ nivel: Int, rng: inout GeneradorConSemilla) -> [Racional] {
        switch nivel {
        case 1: return (0..<5).map { _ in rac(rng.entero(1...10)) }
        case 2: return (0..<rng.entero(6...7)).map { _ in rac(rng.entero(1...20)) }
        case 3: return (0..<rng.entero(7...9)).map { _ in rac(rng.entero(1...30)) }
        case 4: return (0..<rng.entero(6...8)).map { _ in rac(rng.entero(10...100), 10) }
        case 5: return (0..<rng.entero(8...9)).map { _ in rac(rng.entero(10...100)) }
        default: return (0..<rng.entero(8...10)).map { _ in rac(rng.entero(5...200), 10) }
        }
    }

    /// Filas (valor, frecuencia) de la tabla del nivel.
    static func tabla(_ nivel: Int, rng: inout GeneradorConSemilla) -> [(Racional, Int)] {
        let (filas, valores, nMin, nMax): (Int, [Racional], Int, Int)
        switch nivel {
        case 1: (filas, valores, nMin, nMax) = (3, (0...5).map { rac($0) }, 6, 10)
        case 2: (filas, valores, nMin, nMax) = (rng.entero(3...4), (0...6).map { rac($0) }, 10, 20)
        case 3: (filas, valores, nMin, nMax) = (4, (0...8).map { rac($0) }, 15, 25)
        case 4: (filas, valores, nMin, nMax) = (5, (4...9).map { rac($0) }, 20, 30)
        case 5: (filas, valores, nMin, nMax) = (5, (0...10).map { rac($0) }, 25, 40)
        default: (filas, valores, nMin, nMax) = (rng.entero(4...5), (1...12).map { rac($0 * 5, 10) }, 30, 40)
        }
        let elegidos = Array(rng.barajar(valores).prefix(filas)).sorted { $0.valorDouble < $1.valorDouble }
        let n = rng.entero(nMin...nMax)
        // Reparto de n en `filas` frecuencias, todas ≥ 1.
        var fr = Array(repeating: 1, count: filas)
        for _ in 0..<(n - filas) { fr[rng.entero(0...(filas - 1))] += 1 }
        return Array(zip(elegidos, fr))
    }

    static func maxDecimales(_ nivel: Int) -> Int { nivel <= 2 ? 0 : (nivel == 3 ? 1 : 2) }

    // MARK: Medidas (las del generador; el oráculo de los tests las calcula aparte)

    static func media(_ datos: [Racional]) -> Racional { Self.div(datos.reduce(rac(0), +), rac(datos.count)) }
    static func ordenados(_ datos: [Racional]) -> [Racional] { datos.sorted { $0.valorDouble < $1.valorDouble } }
    static func mediana(_ datos: [Racional]) -> Racional {
        let o = ordenados(datos)
        return o.count % 2 == 1 ? o[o.count / 2] : Self.div(o[o.count / 2 - 1] + o[o.count / 2], rac(2))
    }
    /// Valores más repetidos (los empatados, ordenados) y cuántas veces salen.
    static func modas(_ filas: [(Racional, Int)]) -> (valores: [Racional], veces: Int) {
        let maximo = filas.map(\.1).max() ?? 0
        return (filas.filter { $0.1 == maximo }.map(\.0).sorted { $0.valorDouble < $1.valorDouble }, maximo)
    }
    static func frecuencias(_ datos: [Racional]) -> [(Racional, Int)] {
        var veces: [Racional: Int] = [:]
        for v in datos { veces[v, default: 0] += 1 }
        return veces.map { ($0.key, $0.value) }.sorted { $0.0.valorDouble < $1.0.valorDouble }
    }

    static func textoLista(_ datos: [Racional]) -> String { datos.map(f).joined(separator: "; ") }
    static func textoTabla(_ filas: [(Racional, Int)], _ c: ContextoTabla) -> String {
        filas.map { c.fila($0.0, $0.1) }.joined(separator: " · ")
    }

    // MARK: Muestra

    func muestra(_ p: Plantilla, recursos: RecursosGeneradores, rng: inout GeneradorConSemilla) throws -> Muestra {
        let nivel = min(max(p.dificultad, 1), 6)
        let pregunta = Pregunta(rawValue: p.textos("pregunta", porDefecto: ["media"]).first ?? "media") ?? .media
        for _ in 0..<4000 {
            let m: Muestra?
            switch pregunta {
            case .media: m = mediaLista(nivel, rng: &rng)
            case .mediaTabla: m = mediaTabla(nivel, rng: &rng)
            case .moda: m = moda(nivel, rng: &rng)
            case .mediana: m = mediana(nivel, rng: &rng)
            case .rango: m = rango(nivel, rng: &rng)
            case .medianaTabla: m = medianaTabla(nivel, rng: &rng)
            case .rangoTabla: m = rangoTabla(nivel, rng: &rng)
            }
            if let m { return m }
        }
        throw ErrorGenerador.sinCaso(tipo)
    }

    private func numerico(_ v: Racional) -> Payload {
        let t = Self.f(v)
        return .numerico(Payload.Numerico(respuesta: t, formato: t.contains(",") ? .decimal : .entero, tolerancia: nil, unidad: nil, exigeIrreducible: nil))
    }

    /// Errores habituales numéricos: sin duplicados, distintos de la correcta y con decimales finitos.
    private func errores(_ sol: Racional, _ reglas: [(Racional, String)]) -> [ErrorHabitual] {
        var vistos: Set<String> = [Self.f(sol)]
        return reglas.compactMap { v, fb in
            guard FormatoNumero.decimal(v) != nil, v.valorDouble > 0, vistos.insert(Self.f(v)).inserted else { return nil }
            return ErrorHabitual(respuesta: Self.f(v), feedback: fb)
        }
    }

    private func enunciadoLista(_ datos: [Racional], decimales: Bool, rng: inout GeneradorConSemilla) -> String {
        let opciones = Self.contextosLista.filter { decimales ? $0.1 : true }
        let c = rng.elemento(opciones.isEmpty ? Self.contextosLista : opciones)
        return c.0.replacingOccurrences(of: "{n}", with: "\(datos.count)") + ": " + Self.textoLista(datos) + "."
    }

    /// Un contexto que encaja con los valores de la tabla (decimales y máximo).
    private func contextoTabla(_ filas: [(Racional, Int)], rng: inout GeneradorConSemilla) -> ContextoTabla {
        let decimales = filas.contains { !$0.0.esEntero }
        let maximo = filas.map(\.0.valorDouble).max() ?? 0
        let opciones = Self.contextosTabla.filter { (!decimales || $0.decimales) && $0.maximo >= maximo }
        return rng.elemento(opciones.isEmpty ? [Self.contextosTabla[3]] : opciones)
    }

    // MARK: Media de una lista

    private func mediaLista(_ nivel: Int, rng: inout GeneradorConSemilla) -> Muestra? {
        let datos = Self.valoresLista(nivel, rng: &rng)
        let n = datos.count
        let sol = Self.media(datos)
        guard let d = Self.decimales(sol), d <= Self.maxDecimales(nivel) else { return nil }
        let suma = datos.reduce(rac(0), +)
        let distintos = Set(datos).count
        var reglas: [(Racional, String)] = [(Self.div(suma, rac(n - 1)), "La media se divide entre el número de datos (\(n)), no entre \(n - 1)."),
                                            (suma, "Falta dividir la suma entre el número de datos.")]
        if distintos < n { reglas.append((Self.div(suma, rac(distintos)), "Divides entre el número de valores distintos: la media se divide entre todos los datos (\(n)).")) }
        let enunciado = enunciadoLista(datos, decimales: nivel == 4 || nivel == 6, rng: &rng) + " Calcula la media."
        let pasos = [Pasos.op("Suma todos los datos", datos.map(Self.f).joined(separator: " + "), suma, porque: "porque la media reparte el total a partes iguales entre los datos"),
                     Pasos.op("Divide entre el número de datos", "\(Self.f(suma)) : \(n)", sol)]
        return Muestra(clave: "media|\(Self.textoLista(datos))", valores: ["pregunta": enunciado], payload: numerico(sol),
                       explicacion: "Media = suma : número de datos = \(Self.f(suma)) : \(n) = \(Self.f(sol)).",
                       erroresHabituales: errores(sol, reglas), pistas: ["Suma todos los datos y divide entre cuántos hay."],
                       complejidad: Double(nivel) + Double(n) * 0.05 + Double(d) * 0.1,
                       datos: ["pregunta": "media", "datos": datos.map(Self.f).joined(separator: ";"), "respuesta": Self.f(sol)])
            .conPasos(pasos)
    }

    // MARK: Media desde una tabla de frecuencias

    private func mediaTabla(_ nivel: Int, rng: inout GeneradorConSemilla) -> Muestra? {
        let filas = Self.tabla(nivel, rng: &rng)
        let n = filas.map(\.1).reduce(0, +)
        let productos = filas.map { $0.0 * rac($0.1) }
        let suma = productos.reduce(rac(0), +)
        let sol = Self.div(suma, rac(n))
        guard let d = Self.decimales(sol), d <= Self.maxDecimales(nivel) else { return nil }
        let sinPonderar = Self.media(filas.map(\.0))
        guard sinPonderar != sol else { return nil }
        let reglas: [(Racional, String)] = [
            (sinPonderar, "Has hecho la media de los valores sin tener en cuenta sus frecuencias: multiplica cada valor por las veces que sale."),
            (Self.div(suma, rac(filas.count)), "Divides entre el número de valores distintos (\(filas.count)): divide entre el total de datos (\(n))."),
            (suma, "Falta dividir la suma entre el número de datos (\(n))."),
        ]
        let c = contextoTabla(filas, rng: &rng)
        let enunciado = "\(c.titulo): \(Self.textoTabla(filas, c)). Calcula la media."
        let pasos = [
            Pasos.op("Multiplica cada valor por su frecuencia y suma", zip(filas, productos).map { "\(Self.f($0.0.0)) · \($0.0.1)" }.joined(separator: " + "), suma,
                     porque: "porque cada valor cuenta tantas veces como se repite"),
            Pasos.op("Cuenta el total de datos", filas.map { "\($0.1)" }.joined(separator: " + "), rac(n)),
            Pasos.op("Divide la suma entre el total", "\(Self.f(suma)) : \(n)", sol),
        ]
        return Muestra(clave: "mediaTabla|" + filas.map { "\(Self.f($0.0))x\($0.1)" }.joined(separator: ";"), valores: ["pregunta": enunciado], payload: numerico(sol),
                       explicacion: "Media = (suma de valor · frecuencia) : total = \(Self.f(suma)) : \(n) = \(Self.f(sol)).",
                       erroresHabituales: errores(sol, reglas), pistas: ["Multiplica cada valor por su frecuencia antes de sumar."],
                       complejidad: Double(nivel) + Double(filas.count) * 0.1 + Double(d) * 0.1,
                       datos: ["pregunta": "mediaTabla", "tabla": filas.map { "\(Self.f($0.0))x\($0.1)" }.joined(separator: ";"), "respuesta": Self.f(sol)])
            .conPasos(pasos)
    }

    // MARK: Moda (elección)

    private func moda(_ nivel: Int, rng: inout GeneradorConSemilla) -> Muestra? {
        let enTabla = nivel >= 4
        let filas: [(Racional, Int)]
        let enunciado: String
        let datosOraculo: String
        if enTabla {
            filas = Self.tabla(nivel, rng: &rng)
            let c = contextoTabla(filas, rng: &rng)
            enunciado = "\(c.titulo): \(Self.textoTabla(filas, c)). ¿Cuál es la moda?"
            datosOraculo = "tabla=" + filas.map { "\(Self.f($0.0))x\($0.1)" }.joined(separator: ";")
        } else {
            let (n, maximo) = [1: (7, 9), 2: (8, 12), 3: (10, 20)][nivel] ?? (8, 12)
            let datos = (0..<n).map { _ in rac(rng.entero(1...maximo)) }
            filas = Self.frecuencias(datos)
            let c = rng.elemento(Self.contextosLista.filter { !$0.1 })
            enunciado = c.0.replacingOccurrences(of: "{n}", with: "\(n)") + ": " + Self.textoLista(datos) + ". ¿Cuál es la moda?"
            datosOraculo = "lista=" + datos.map(Self.f).joined(separator: ";")
        }
        let (modas, veces) = Self.modas(filas)
        guard veces >= 2, modas.count <= 2, !(modas.count == 2 && nivel == 1) else { return nil }
        let mayor = filas.map(\.0).max { $0.valorDouble < $1.valorDouble }!
        guard !modas.contains(mayor) else { return nil }
        let vecesMayor = filas.first { $0.0 == mayor }!.1
        var distractores: [(texto: String, feedback: String)] = [
            (Self.f(mayor), "La moda es el dato que más se repite, no el mayor: \(Self.f(mayor)) sale \(vecesMayor == 1 ? "1 vez" : "\(vecesMayor) veces")."),
        ]
        let correcta: String
        if modas.count == 2 {
            let (a, b) = (Self.f(modas[0]), Self.f(modas[1]))
            correcta = Self.textoDos(modas[0], modas[1])
            distractores += [(a, "Hay dos modas: \(a) y \(b) se repiten las mismas veces (\(veces))."),
                             (b, "Hay dos modas: \(a) y \(b) se repiten las mismas veces (\(veces)).")]
        } else {
            let m = Self.f(modas[0])
            correcta = m
            let otros = filas.filter { $0.0 != modas[0] }.sorted { ($0.1, $0.0.valorDouble) > ($1.1, $1.0.valorDouble) }
            if let segundo = otros.first {
                distractores.append((Self.textoDos(modas[0], segundo.0),
                                     "Hay una sola moda: \(m) sale \(veces) veces y \(Self.f(segundo.0)), \(segundo.1 == 1 ? "1 vez" : "\(segundo.1) veces")."))
            }
            // En las tablas, dar la frecuencia en vez del dato (si ese número no es también un dato).
            if enTabla, filas.allSatisfy({ Self.f($0.0) != "\(veces)" }) {
                distractores.append(("\(veces)", "Das cuántas veces se repite: la moda es el dato, \(m), que sale \(veces) veces."))
            }
        }
        let (eleccion, errs) = Opciones.eleccion(correcta: correcta, distractores: distractores, maximo: 4, rng: &rng)
        guard eleccion.opciones.count >= 3 else { return nil }
        let payload = Payload.eleccion(eleccion)
        let cuenta = filas.map { "\(Self.f($0.0)): \($0.1 == 1 ? "1 vez" : "\($0.1) veces")" }.joined(separator: "; ")
        let pasos = [Pasos.dato("Cuenta cuántas veces sale cada dato", cuenta, porque: "porque la moda es el dato que más se repite, no el mayor"),
                     Pasos.solucion(modas.count == 2 ? "Dos datos empatan: hay dos modas" : "Elige el que más veces sale", payload: payload)]
        return Muestra(clave: "moda|" + datosOraculo, valores: ["pregunta": enunciado], payload: payload,
                       explicacion: modas.count == 2 ? "\(Self.f(modas[0])) y \(Self.f(modas[1])) salen \(veces) veces cada uno: hay dos modas."
                                                    : "El dato que más se repite es \(Self.f(modas[0])) (\(veces) veces).",
                       erroresHabituales: errs, pistas: ["Cuenta cuántas veces sale cada dato; si dos empatan, hay dos modas."],
                       complejidad: Double(nivel) + (modas.count == 2 ? 0.3 : 0) + Double(filas.count) * 0.05,
                       datos: ["pregunta": "moda", "datos": datosOraculo, "respuesta": correcta])
            .conPasos(pasos)
    }

    /// «Las dos: a y b», con los dos valores de menor a mayor.
    static func textoDos(_ a: Racional, _ b: Racional) -> String {
        let (x, y) = a.valorDouble < b.valorDouble ? (a, b) : (b, a)
        return "Las dos: \(f(x)) y \(f(y))"
    }

    // MARK: Mediana

    private func mediana(_ nivel: Int, rng: inout GeneradorConSemilla) -> Muestra? {
        var datos = Self.valoresLista(nivel, rng: &rng)
        let par = nivel >= 3
        if par && datos.count % 2 == 1 { datos.removeLast() }
        if !par && datos.count % 2 == 0 { datos.append(rac(rng.entero(1...20))) }
        let n = datos.count
        let sol = Self.mediana(datos)
        guard let d = Self.decimales(sol), d <= max(Self.maxDecimales(nivel), par ? 1 : 0) else { return nil }
        let sinOrdenar = n % 2 == 1 ? datos[n / 2] : Self.div(datos[n / 2 - 1] + datos[n / 2], rac(2))
        guard sinOrdenar != sol else { return nil }
        let o = Self.ordenados(datos)
        var reglas: [(Racional, String)] = [(sinOrdenar, "Antes de buscar el valor central hay que ordenar los datos.")]
        if par {
            let (a, b) = (o[n / 2 - 1], o[n / 2])
            guard a != b else { return nil }
            reglas += [(a, "Con un número par de datos, la mediana es la media de los dos centrales (\(Self.f(a)) y \(Self.f(b)))."),
                       (b, "Con un número par de datos, la mediana es la media de los dos centrales (\(Self.f(a)) y \(Self.f(b))).")]
        }
        let enunciado = enunciadoLista(datos, decimales: nivel == 4 || nivel == 6, rng: &rng) + " Calcula la mediana."
        let ordenar = Pasos.dato("Ordena los datos de menor a mayor", o.map(Self.f).joined(separator: ", "),
                                 porque: "porque el valor central solo se ve con los datos ordenados")
        let pasos = par
            ? [ordenar, Pasos.op("Son \(n) datos (par): haz la media de los dos centrales", "(\(Self.f(o[n / 2 - 1])) + \(Self.f(o[n / 2]))) : 2", sol)]
            : [ordenar, Pasos.op("Son \(n) datos (impar): toma el del centro, el \(n / 2 + 1).º", "Centro", sol)]
        return Muestra(clave: "mediana|\(Self.textoLista(datos))", valores: ["pregunta": enunciado], payload: numerico(sol),
                       explicacion: "Ordenados: \(o.map(Self.f).joined(separator: ", ")). Mediana = \(Self.f(sol)).",
                       erroresHabituales: errores(sol, reglas), pistas: ["Ordena los datos antes de buscar el del centro."],
                       complejidad: Double(nivel) + Double(n) * 0.05 + (par ? 0.2 : 0),
                       datos: ["pregunta": "mediana", "datos": datos.map(Self.f).joined(separator: ";"), "respuesta": Self.f(sol)])
            .conPasos(pasos)
    }

    // MARK: Rango

    private func rango(_ nivel: Int, rng: inout GeneradorConSemilla) -> Muestra? {
        let datos = Self.valoresLista(nivel, rng: &rng)
        let o = Self.ordenados(datos)
        let (menor, mayor) = (o.first!, o.last!)
        let sol = mayor - menor
        guard sol.valorDouble > 0 else { return nil }
        let reglas: [(Racional, String)] = [(mayor, "El rango es el mayor menos el menor, no solo el mayor."),
                                            (mayor + menor, "El rango es una resta: mayor − menor."),
                                            (datos.last! - datos.first!, "El rango es el mayor menos el menor, no el último menos el primero.")]
        let enunciado = enunciadoLista(datos, decimales: nivel == 4 || nivel == 6, rng: &rng) + " Calcula el rango."
        let pasos = [Pasos.dato("Busca el dato mayor y el menor", "mayor: \(Self.f(mayor)); menor: \(Self.f(menor))"),
                     Pasos.op("Resta el menor al mayor", "\(Self.f(mayor)) − \(Self.f(menor))", sol, porque: "porque el rango mide lo separados que están los datos")]
        return Muestra(clave: "rango|\(Self.textoLista(datos))", valores: ["pregunta": enunciado], payload: numerico(sol),
                       explicacion: "Rango = \(Self.f(mayor)) − \(Self.f(menor)) = \(Self.f(sol)).",
                       erroresHabituales: errores(sol, reglas), pistas: ["Busca el dato mayor y el menor y réstalos."],
                       complejidad: Double(nivel) + Double(datos.count) * 0.05,
                       datos: ["pregunta": "rango", "datos": datos.map(Self.f).joined(separator: ";"), "respuesta": Self.f(sol)])
            .conPasos(pasos)
    }

    // MARK: Mediana desde una tabla de frecuencias (fase 07 §0.2, 2022 O 17)

    /// Texto de la tabla para el oráculo («4x3;5x0;…»).
    static func claveTabla(_ filas: [(Racional, Int)]) -> String { filas.map { "\(f($0.0))x\($0.1)" }.joined(separator: ";") }

    /// Frecuencias acumuladas de las filas (en su orden, de menor a mayor valor).
    static func acumuladas(_ filas: [(Racional, Int)]) -> [Int] {
        var total = 0
        return filas.map { total += $0.1; return total }
    }

    /// Valor que ocupa la posición `k` (desde 1) contando con las frecuencias acumuladas.
    static func valor(enPosicion k: Int, _ filas: [(Racional, Int)]) -> Racional {
        let acum = acumuladas(filas)
        return filas[acum.firstIndex { $0 >= k } ?? filas.count - 1].0
    }

    private func medianaTabla(_ nivel: Int, rng: inout GeneradorConSemilla) -> Muestra? {
        var filas = Self.tabla(nivel, rng: &rng)
        // N impar en los niveles 1–2; desde el 3, par o impar.
        let quiereImpar = nivel <= 2 || rng.entero(0...1) == 0
        let n0 = filas.map(\.1).reduce(0, +)
        if (n0 % 2 == 1) != quiereImpar { filas[rng.entero(0...(filas.count - 1))].1 += 1 }
        let n = filas.map(\.1).reduce(0, +)
        let par = n % 2 == 0
        let (k1, k2) = par ? (n / 2, n / 2 + 1) : ((n + 1) / 2, (n + 1) / 2)
        let (a, b) = (Self.valor(enPosicion: k1, filas), Self.valor(enPosicion: k2, filas))
        let sol = Self.div(a + b, rac(2))
        guard let d = Self.decimales(sol), d <= max(Self.maxDecimales(nivel), 1) else { return nil }
        // Error real: el valor central de la tabla sin contar las frecuencias.
        let valores = filas.map(\.0)
        let sinFrecuencias = valores.count % 2 == 1 ? valores[valores.count / 2] : Self.div(valores[valores.count / 2 - 1] + valores[valores.count / 2], rac(2))
        guard sinFrecuencias != sol else { return nil }
        let acum = Self.acumuladas(filas)
        var reglas: [(Racional, String)] = [
            (sinFrecuencias, "Has buscado el centro de la tabla sin contar las frecuencias: cada valor cuenta tantas veces como sale."),
            (rac(k1), "Das la posición del dato central (el \(k1).º), no el dato que ocupa esa posición."),
        ]
        if par && a != b {
            reglas += [(a, "Con un número par de datos, la mediana es la media de los dos centrales (\(Self.f(a)) y \(Self.f(b)))."),
                       (b, "Con un número par de datos, la mediana es la media de los dos centrales (\(Self.f(a)) y \(Self.f(b))).")]
        }
        // Al menos dos errores distintos (en los niveles bajos, con valores pequeños, coinciden).
        let habituales = errores(sol, reglas)
        guard habituales.count >= 2 else { return nil }
        let c = contextoTabla(filas, rng: &rng)
        let enunciado = "\(c.titulo): \(Self.textoTabla(filas, c)). Calcula la mediana."
        let textoAcum = zip(filas, acum).map { "\(Self.f($0.0.0)): \($0.1)" }.joined(separator: "; ")
        var pasos = [Pasos.dato("Acumula las frecuencias", textoAcum, porque: "porque la acumulada dice hasta qué puesto llega cada valor")]
        if par {
            pasos.append(Pasos.dato("N = \(n) es par: los centrales son el \(k1).º y el \(k2).º", "\(k1).º: \(Self.f(a)); \(k2).º: \(Self.f(b))"))
            pasos.append(Pasos.op("Haz la media de los dos centrales", "(\(Self.f(a)) + \(Self.f(b))) : 2", sol))
        } else {
            pasos.append(Pasos.op("N = \(n) es impar: el central es el \(k1).º", "Puesto \(k1).º", sol))
        }
        return Muestra(clave: "medianaTabla|" + Self.claveTabla(filas), valores: ["pregunta": enunciado], payload: numerico(sol),
                       explicacion: "Acumuladas: \(textoAcum). " + (par ? "Centrales: \(k1).º y \(k2).º (\(Self.f(a)) y \(Self.f(b))); mediana = \(Self.f(sol))."
                                                                         : "Central: el \(k1).º; mediana = \(Self.f(sol))."),
                       erroresHabituales: habituales, pistas: ["Acumula las frecuencias y busca qué valor ocupa el puesto central."],
                       complejidad: Double(nivel) + Double(filas.count) * 0.1 + (par ? 0.2 : 0),
                       datos: ["pregunta": "medianaTabla", "tabla": Self.claveTabla(filas), "respuesta": Self.f(sol)])
            .conPasos(pasos)
    }

    // MARK: Rango desde una tabla de frecuencias (fase 07 §0.2)

    private func rangoTabla(_ nivel: Int, rng: inout GeneradorConSemilla) -> Muestra? {
        var filas = Self.tabla(nivel, rng: &rng)
        // Desde el nivel 4, un valor de un extremo puede no aparecer (frecuencia 0): no es un dato.
        if nivel >= 4, filas.count >= 4, rng.entero(0...1) == 0 {
            let i = rng.entero(0...1) == 0 ? 0 : filas.count - 1
            let quitadas = filas[i].1
            filas[i].1 = 0
            filas[i == 0 ? 1 : filas.count - 2].1 += quitadas
        }
        let presentes = filas.filter { $0.1 > 0 }
        guard let menor = presentes.first?.0, let mayor = presentes.last?.0 else { return nil }
        let sol = mayor - menor
        guard sol.valorDouble > 0 else { return nil }
        let frecuencias = filas.map(\.1).filter { $0 > 0 }
        let (fMax, fMin) = (frecuencias.max() ?? 0, frecuencias.min() ?? 0)
        var reglas: [(Racional, String)] = [
            (rac(fMax - fMin), "El rango es la diferencia entre el valor mayor y el menor, no entre las frecuencias."),
            (mayor, "El rango es el mayor menos el menor, no solo el mayor."),
            (mayor + menor, "El rango es una resta: mayor − menor."),
        ]
        if let primero = filas.first?.0, let ultimo = filas.last?.0, ultimo - primero != sol {
            reglas.insert((ultimo - primero, "El rango es entre los datos que aparecen: un valor con frecuencia 0 no es un dato."), at: 0)
        }
        let habituales = errores(sol, reglas)
        guard habituales.count >= 2 else { return nil }
        let c = contextoTabla(filas, rng: &rng)
        let enunciado = "\(c.titulo): \(Self.textoTabla(filas, c)). Calcula el rango."
        let pasos = [Pasos.dato("Busca el valor mayor y el menor que aparecen", "mayor: \(Self.f(mayor)); menor: \(Self.f(menor))",
                                porque: "porque un valor con frecuencia 0 no está entre los datos"),
                     Pasos.op("Resta el menor al mayor", "\(Self.f(mayor)) − \(Self.f(menor))", sol)]
        return Muestra(clave: "rangoTabla|" + Self.claveTabla(filas), valores: ["pregunta": enunciado], payload: numerico(sol),
                       explicacion: "Rango = mayor − menor (de los valores que aparecen) = \(Self.f(mayor)) − \(Self.f(menor)) = \(Self.f(sol)).",
                       erroresHabituales: habituales, pistas: ["Mira los valores, no las frecuencias: el mayor menos el menor que aparecen."],
                       complejidad: Double(nivel) + Double(filas.count) * 0.05 + (filas.contains { $0.1 == 0 } ? 0.3 : 0),
                       datos: ["pregunta": "rangoTabla", "tabla": Self.claveTabla(filas), "respuesta": Self.f(sol)])
            .conPasos(pasos)
    }

    func enumerar(_ p: Plantilla, recursos: RecursosGeneradores, limite: Int) -> [String] {
        enumerarPorSemillas(self, p, recursos: recursos, limite: limite)
    }
}
