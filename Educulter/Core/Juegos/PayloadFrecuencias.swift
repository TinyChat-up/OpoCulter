import Foundation

// «Datos vivos» (MAT.EST.FREC, fase 05L §2): patrón `modelo` con gráfico. Los datos llegan como
// fichas (peldaños 1–2) o en una tabla; se completan las casillas de la tabla (frecuencia absoluta,
// relativa, porcentaje o ángulo) y, en algunos niveles, una pregunta final. Las barras del gráfico
// crecen en directo con cada frecuencia absoluta correcta.

extension Payload {
    struct Frecuencias: Codable, Sendable, Equatable {
        enum Grafico: String, Codable, Sendable { case barras, sectores }

        /// Categoría de los datos (una fila de la tabla y una barra o un sector del gráfico).
        struct Categoria: Codable, Sendable, Equatable, Identifiable {
            var id: String
            var nombre: String
            /// Símbolo SF de sus fichas.
            var simbolo: String
            /// Frecuencia absoluta (para el gráfico).
            var absoluta: Int
        }

        /// Un dato suelto para el recuento (peldaños 1–2).
        struct Ficha: Codable, Sendable, Equatable, Identifiable {
            var id: String
            var categoria: String
        }

        /// Columna de la tabla.
        struct Columna: Codable, Sendable, Equatable, Identifiable {
            var id: String
            var titulo: String
        }

        /// Casilla de la tabla. `categoria == nil` es la fila del total.
        struct Celda: Codable, Sendable, Equatable, Identifiable {
            var id: String
            var categoria: String?
            var columna: String
            /// Valor correcto (texto con coma o fracción).
            var valor: String
            /// La casilla viene rellena (es un dato, no se teclea).
            var dada: Bool
            /// Valores que delatan un error típico (código → valor).
            var erroneos: [String: String] = [:]
            /// Código del error si la casilla falla con un valor que no es típico (la fila de la suma).
            var siFalla: String?
        }

        /// Pregunta final con una sola respuesta (niveles de lectura, sectores y perfil del examen).
        struct Pregunta: Codable, Sendable, Equatable {
            var texto: String
            var valor: String
            var erroneos: [String: String] = [:]
            /// Texto tras el valor («%», «°», «alumnos»…).
            var unidad: String?
        }

        var titulo: String
        var categorias: [Categoria]
        var fichas: [Ficha]
        var columnas: [Columna]
        var celdas: [Celda]
        var total: Int
        var grafico: Grafico?
        /// El gráfico se ve entero desde el principio (lectura y sectores); si no, crece con cada
        /// frecuencia absoluta correcta.
        var graficoCompleto: Bool
        /// En los sectores: se rotulan los ángulos (lectura) o no (se calculan).
        var rotularAngulos: Bool
        var pregunta: Pregunta?
        /// Descripción para VoiceOver: la tabla de datos, sin las respuestas.
        var descripcion: String

        static let idPregunta = "pregunta"

        var celdasPorRellenar: [Celda] { celdas.filter { !$0.dada } }
        func celda(_ categoria: String?, _ columna: String) -> Celda? { celdas.first { $0.categoria == categoria && $0.columna == columna } }
    }
}

extension Respuesta {
    /// Respuesta de «Datos vivos»: el recuento (ficha → categoría) y los valores tecleados.
    struct RespuestaFrecuencias: Codable, Sendable, Equatable {
        var asignaciones: [String: String] = [:]
        var valores: [String: String] = [:]
    }
}

extension Payload.Frecuencias {
    var respuestaCorrecta: Respuesta.RespuestaFrecuencias {
        var v = Dictionary(celdasPorRellenar.map { ($0.id, $0.valor) }, uniquingKeysWith: { a, _ in a })
        if let pregunta { v[Self.idPregunta] = pregunta.valor }
        return Respuesta.RespuestaFrecuencias(asignaciones: Dictionary(fichas.map { ($0.id, $0.categoria) }, uniquingKeysWith: { a, _ in a }), valores: v)
    }

    static func valor(_ t: String?) -> Racional? { t.flatMap { Racional.interpretar($0)?.valor } }

    /// Una casilla tecleada es correcta si su valor coincide (fracciones equivalentes y decimales valen).
    func correcta(_ c: Celda, _ r: Respuesta.RespuestaFrecuencias) -> Bool {
        c.dada || (Self.valor(r.valores[c.id]) != nil && Self.valor(r.valores[c.id]) == Self.valor(c.valor))
    }

    /// Frecuencia absoluta de una categoría ya conocida (dada o tecleada bien): la barra que se ve.
    func absolutaVisible(_ categoria: String, _ r: Respuesta.RespuestaFrecuencias) -> Int? {
        if graficoCompleto { return categorias.first { $0.id == categoria }?.absoluta }
        guard let c = celda(categoria, "absoluta") else { return nil }
        return correcta(c, r) ? categorias.first { $0.id == categoria }?.absoluta : nil
    }

    /// Mandan las casillas por rellenar y la pregunta: correcto si están todas bien. Cada fallo lleva
    /// el código de su error típico (si el valor lo delata) o `celda_<id>` / `pregunta`. El recuento
    /// con fichas ayuda a contar y no se evalúa.
    func evaluar(_ r: Respuesta.RespuestaFrecuencias) -> Resultado {
        var errores: [String] = []
        var bien = 0
        let total = celdasPorRellenar.count + (pregunta == nil ? 0 : 1)
        for c in celdasPorRellenar {
            if correcta(c, r) { bien += 1; continue }
            let dado = Self.valor(r.valores[c.id])
            let tipicos = c.erroneos.sorted { $0.key < $1.key }.filter { dado != nil && Self.valor($0.value) == dado }.map(\.key)
            errores += tipicos.isEmpty ? [c.siFalla ?? "celda_\(c.id)"] : tipicos
        }
        if let pregunta {
            let dado = Self.valor(r.valores[Self.idPregunta])
            if dado != nil && dado == Self.valor(pregunta.valor) {
                bien += 1
            } else {
                let tipicos = pregunta.erroneos.sorted { $0.key < $1.key }.filter { dado != nil && Self.valor($0.value) == dado }.map(\.key)
                errores += tipicos.isEmpty ? [Self.idPregunta] : tipicos
            }
        }
        var vistos = Set<String>()
        errores = errores.filter { vistos.insert($0).inserted }
        let correcto = bien == total
        return Resultado(correcto: correcto, fraccionCorrecta: total == 0 ? 1 : Double(bien) / Double(total), errores: correcto ? [] : errores)
    }

    /// Completa si todas las casillas por rellenar y la pregunta tienen un número.
    func completa(_ r: Respuesta.RespuestaFrecuencias) -> Bool {
        celdasPorRellenar.allSatisfy { Self.valor(r.valores[$0.id]) != nil } && (pregunta == nil || Self.valor(r.valores[Self.idPregunta]) != nil)
    }

    /// Solución en texto: las casillas por rellenar y la respuesta de la pregunta.
    var textoSolucion: String {
        let nombres = Dictionary(categorias.map { ($0.id, $0.nombre) }, uniquingKeysWith: { a, _ in a })
        let titulos = Dictionary(columnas.map { ($0.id, $0.titulo) }, uniquingKeysWith: { a, _ in a })
        var partes = celdasPorRellenar.map { c in "\(c.categoria.flatMap { nombres[$0] } ?? "Total"), \(titulos[c.columna]?.lowercased() ?? c.columna): \(c.valor)" }
        if let pregunta { partes.append(pregunta.valor + (pregunta.unidad.map { " \($0)" } ?? "")) }
        return partes.joined(separator: "; ")
    }
}
