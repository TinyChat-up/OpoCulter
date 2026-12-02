import Foundation

// Qué incluye cada versión (fase 06 §1.2, con la corrección de la dirección): una tabla pura que no
// sabe de StoreKit. El servicio de acceso le pasa si hay Premium; las vistas preguntan al servicio.

/// Funciones de la app sujetas a la tabla de acceso.
enum FuncionApp: String, CaseIterable, Sendable {
    // Aprendizaje: todo gratis.
    case camino, sesionDiaria, rescate, juegos, teoria, glosario
    /// Usar la app sin anuncios.
    case sinAnuncios
    // Tribunal.
    /// La muestra SIM.DEMO.01 (hacerla, imprimirla y corregirla): lo único gratis del Tribunal.
    case tribunalMuestra
    /// «Convocatorias anteriores»: los 7 exámenes oficiales, también para consultar los enunciados.
    case convocatoriasAnteriores
    case simulacros, modoExamen, correccion, informe, porBloques
    /// Supervivencia: gratis, sin cupo asociado a la compra.
    case supervivencia
}

enum Acceso: Sendable, Equatable {
    case permitido, soloPremium
}

enum TablaAcceso {
    /// Acceso a una función. La compra solo cambia los anuncios y el acceso al Tribunal completo.
    /// El contador anterior se conserva como argumento compatible; ya no limita el acceso.
    static func acceso(_ funcion: FuncionApp, premium: Bool, partidasSupervivenciaHoy: Int = 0) -> Acceso {
        if premium { return .permitido }
        switch funcion {
        case .camino, .sesionDiaria, .rescate, .juegos, .teoria, .glosario, .tribunalMuestra, .supervivencia:
            return .permitido
        case .sinAnuncios, .convocatoriasAnteriores, .simulacros, .modoExamen, .correccion, .informe, .porBloques:
            return .soloPremium
        }
    }

    /// Un simulacro del catálogo: la muestra es gratis en los dos formatos (hacerla, imprimirla y
    /// corregirla); el resto, con Premium. Sin derecho, un simulacro de pago no se hace, ni se
    /// imprime ni se comparte.
    static func acceso(_ entrada: CatalogoTribunal.Entrada, premium: Bool) -> Acceso {
        acceso(entrada.esMuestra ? .tribunalMuestra : .simulacros, premium: premium)
    }

    /// Exámenes oficiales (completos o medios) y simulacros generados: con Premium.
    static func acceso(_ modo: SesionExamen.Modo, premium: Bool) -> Acceso {
        switch modo {
        case .oficial, .medio: acceso(.convocatoriasAnteriores, premium: premium)
        case .simulacro: acceso(.simulacros, premium: premium)
        }
    }
}

/// Premium se vende como una sola compra no consumible. Los identificadores anteriores se
/// reconocen al verificar un derecho vigente, pero ya no se consultan ni ofrecen en la tienda.
enum ProductosPremium {
    static let prefijoPorDefecto = "com.educulter.app"

    static func prefijo(_ bundle: Bundle = .main) -> String {
        // En los tests, el paquete principal es la app anfitriona (com.educulter.app).
        bundle.bundleIdentifier ?? prefijoPorDefecto
    }

    static var permanente: String { prefijo() + ".premium.permanente" }
    static var todos: [String] { [permanente] }

    // Compatibilidad de lectura para derechos previamente verificados.
    static var mensual: String { prefijo() + ".premium.mensual" }
    static var anual: String { prefijo() + ".premium.anual" }
    static var historicos: [String] { [mensual, anual] }
    static var conDerecho: [String] { todos + historicos }
}

/// Último estado conocido del Premium, guardado para funcionar sin conexión.
struct EstadoPremium: Codable, Sendable, Equatable {
    /// Producto con derecho vigente (nil = sin Premium).
    var producto: String?
    /// Fin de un derecho histórico. La compra no consumible no caduca.
    var caducidad: Date?
    /// Campo de un derecho histórico, conservado para leer el estado guardado.
    var enPrueba = false
    /// Cuándo se leyó de StoreKit.
    var actualizado: Date?

    static let gratis = EstadoPremium()

    /// Hay Premium en `ahora`: un producto con derecho y sin caducar.
    func activo(_ ahora: Date) -> Bool {
        guard producto != nil else { return false }
        return caducidad.map { $0 > ahora } ?? true
    }
}

/// Almacén de claves pequeñas (estado de acceso y de anuncios). En la app, `UserDefaults`; con
/// `-enMemoria` y en los tests, un diccionario que no sobrevive al proceso.
protocol AlmacenClaves: AnyObject, Sendable {
    func datos(_ clave: String) -> Data?
    func guardar(_ datos: Data?, _ clave: String)
}

extension AlmacenClaves {
    func valor<V: Decodable>(_ tipo: V.Type, _ clave: String) -> V? {
        datos(clave).flatMap { try? JSONDecoder().decode(V.self, from: $0) }
    }

    func guardar<V: Encodable>(valor: V?, _ clave: String) {
        guardar(valor.flatMap { try? JSONEncoder().encode($0) }, clave)
    }
}

final class AlmacenUserDefaults: AlmacenClaves, @unchecked Sendable {
    private let defaults: UserDefaults
    private let prefijo: String

    init(_ defaults: UserDefaults = .standard, prefijo: String = "educulter.") {
        self.defaults = defaults
        self.prefijo = prefijo
    }

    func datos(_ clave: String) -> Data? { defaults.data(forKey: prefijo + clave) }
    func guardar(_ datos: Data?, _ clave: String) { defaults.set(datos, forKey: prefijo + clave) }
}

final class AlmacenEnMemoria: AlmacenClaves, @unchecked Sendable {
    private let cerrojo = NSLock()
    private var valores: [String: Data] = [:]

    init() {}

    func datos(_ clave: String) -> Data? { cerrojo.withLock { valores[clave] } }
    func guardar(_ datos: Data?, _ clave: String) { cerrojo.withLock { valores[clave] = datos } }
}

/// La oferta que devuelve StoreKit para la única compra disponible.
struct OfertaPremium: Sendable, Equatable {
    var id: String
    /// Precio con su moneda, de StoreKit (`displayPrice`).
    var precio: String
}

enum ResultadoCompraPremium: Sendable, Equatable {
    case comprada, pendiente, cancelada
}

enum FalloCompraPremium: Error {
    case noDisponible, noVerificada
}

/// Textos de venta: precio de StoreKit, sin urgencia ni renovación.
enum TextosPremium {
    static let incluye = [
        "Tribunal completo: simulacros y los 7 exámenes oficiales.",
        "Corrección con criterios, informe y práctica por bloques.",
        "Sin anuncios.",
    ]
    static let pagoUnico = "Un solo pago. Sin suscripción ni renovación."
    static let gratis = "El aprendizaje diario, Supervivencia y la muestra del Tribunal siguen siendo gratis."
}

/// Enlaces legales de la pantalla Premium. Los `!` son invariantes: URL literales válidas (un test
/// las comprueba), no dependen de datos.
enum EnlacesLegales {
    /// Términos de uso: el EULA estándar de Apple.
    static let terminos = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    /// Política de privacidad (fase 07 §6): GitHub Pages del repositorio público `educulter-web`
    /// (las páginas están en `docs/web/`).
    static let privacidad = URL(string: "https://tinychat-up.github.io/educulter-web/privacidad.html")!
    /// Soporte (para la ficha de App Store Connect y la guía de los probadores).
    static let soporte = URL(string: "https://tinychat-up.github.io/educulter-web/soporte.html")!
}
