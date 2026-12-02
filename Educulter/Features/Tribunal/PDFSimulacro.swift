import CryptoKit
import Foundation

/// Cuadernillos A4 maquetados por pregunta. El generador de papel no reescribe los ejercicios.
/// Los exámenes oficiales se imprimen desde sus propios PDF, no desde este código.
enum PDFSimulacro {
    enum ErrorPapel: Error, Equatable { case ausente, desfasado, integridad }

    private struct EntradaPapel: Decodable {
        let revision: Int
        let sha256Datos: String
        let sha256PDF: String
    }

    /// Solo sirve cuadernillos que correspondan a la revisión aprobada del simulacro.
    /// No hay fallback a una plantilla que cambie el modo de responder.
    static func generar(_ s: SimulacroOriginal, en bundle: Bundle = .main) throws -> Data {
        guard let contenido = bundle.url(forResource: CargadorContenido.carpetaEnBundle, withExtension: nil) else {
            throw ErrorPapel.ausente
        }
        let carpeta = contenido.appendingPathComponent("tribunal/originales/papel", isDirectory: true)
        return try cargar(s, desde: carpeta)
    }

    static func cargar(_ s: SimulacroOriginal, desde carpeta: URL) throws -> Data {
        let rutaManifiesto = carpeta.appendingPathComponent("manifiesto.json")
        guard let manifiesto = try? Data(contentsOf: rutaManifiesto),
              let entradas = try? JSONDecoder().decode([String: EntradaPapel].self, from: manifiesto),
              let entrada = entradas[s.id] else { throw ErrorPapel.ausente }
        guard entrada.revision == s.entrada.revision, entrada.sha256Datos == s.entrada.sha256Datos else {
            throw ErrorPapel.desfasado
        }
        let rutaPDF = carpeta.appendingPathComponent(s.id).appendingPathExtension("pdf")
        guard let datos = try? Data(contentsOf: rutaPDF) else { throw ErrorPapel.ausente }
        let huella = SHA256.hash(data: datos).map { String(format: "%02x", $0) }.joined()
        guard datos.starts(with: Data("%PDF-".utf8)), huella == entrada.sha256PDF else {
            throw ErrorPapel.integridad
        }
        return datos
    }

    /// Archivo temporal con título legible para compartir/imprimir sin arrancar el reloj.
    static func archivo(_ s: SimulacroOriginal) throws -> URL {
        let nombre = s.entrada.titulo.replacingOccurrences(of: "/", with: " ")
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(nombre).appendingPathExtension("pdf")
        try generar(s).write(to: url, options: .atomic)
        return url
    }
}
