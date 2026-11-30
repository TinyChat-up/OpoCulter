import Foundation
import SwiftData

// Versiones del esquema del progreso y su plan de migración (fase 07 §1.2, D-172).
//
// REGLA: todo cambio de los modelos de `ModelosSwiftData.swift` (añadir, quitar o renombrar un
// modelo o una propiedad, o cambiar su tipo) exige:
// 1. una versión nueva (`EsquemaProgresoV2`) con copias congeladas de los modelos de la V1 dentro
//    de `EsquemaProgresoV1` (la V1 debe seguir describiendo el archivo tal como era);
// 2. una etapa en `PlanMigracionProgreso.stages` (`.lightweight` si basta; si no, `.custom`);
// 3. un test que cree un almacén con datos de la versión anterior y compruebe que, al abrirlo con el
//    plan, el progreso, la racha, los errores y los ajustes siguen ahí (`MigracionProgresoTests`).

/// V1: el esquema con el que salen la beta y la versión 1.0 (12 modelos, sin relaciones, todo con
/// valor por defecto u opcional, compatible con CloudKit).
enum EsquemaProgresoV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] {
        [IntentoRegistro.self, EstadoCompetenciaRegistro.self, RescateRegistro.self,
         PerfilRegistro.self, LogroRegistro.self, DiagnosticoRegistro.self, PartidaRegistro.self, AjustesRegistro.self,
         EventoErrorRegistro.self, IntentoActividadRegistro.self, ExamenTribunalRegistro.self, IntentoEscritoRegistro.self]
    }
}

/// Plan de migración: de momento solo la V1 (sin etapas).
enum PlanMigracionProgreso: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [EsquemaProgresoV1.self] }
    static var stages: [MigrationStage] { [] }
}

/// Apertura del almacén sin perder nunca el progreso: si el archivo no se puede abrir (dañado o de
/// una versión desconocida), se copia entero a `Copias/`, se anota y se empieza con uno limpio. Nunca
/// se borra sin copia, y la app no se cierra.
enum AperturaAlmacen {
    struct Recuperacion: Codable, Equatable, Sendable {
        var fecha: Date
        var copia: String
        var error: String
    }

    /// Carpeta de las copias de los almacenes que no se pudieron abrir.
    static func carpetaCopias(junto url: URL) -> URL { url.deletingLastPathComponent().appending(path: "Copias", directoryHint: .isDirectory) }
    /// Registro de recuperaciones (JSON, una entrada por copia).
    static func registro(junto url: URL) -> URL { carpetaCopias(junto: url).appending(path: "recuperaciones.json") }

    static func archivos(_ url: URL) -> [URL] {
        ["", "-shm", "-wal"].map { URL(filePath: url.path(percentEncoded: false) + $0) }
    }

    /// Abre el contenedor en `url`; si falla, copia, anota y abre uno limpio. Devuelve el contenedor y,
    /// si hubo recuperación, su anotación.
    static func abrir(url: URL, fecha: Date = Date(), abrir: (URL) throws -> ModelContainer = EsquemaProgreso.contenedor(url:)) throws
        -> (contenedor: ModelContainer, recuperacion: Recuperacion?) {
        let fm = FileManager.default
        try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        do {
            return (try abrir(url), nil)
        } catch let errorOriginal {
            // Copia de todos los archivos del almacén (el principal y los de registro de SQLite).
            let marca = ISO8601DateFormatter().string(from: fecha).replacingOccurrences(of: ":", with: "-")
            let destino = carpetaCopias(junto: url).appending(path: "\(url.deletingPathExtension().lastPathComponent)-\(marca)", directoryHint: .isDirectory)
            try fm.createDirectory(at: destino, withIntermediateDirectories: true)
            for origen in archivos(url) where fm.fileExists(atPath: origen.path(percentEncoded: false)) {
                try fm.copyItem(at: origen, to: destino.appending(path: origen.lastPathComponent))
            }
            // Solo con la copia hecha se quita el original.
            for origen in archivos(url) where fm.fileExists(atPath: origen.path(percentEncoded: false)) {
                try fm.removeItem(at: origen)
            }
            let r = Recuperacion(fecha: fecha, copia: destino.lastPathComponent, error: String(describing: errorOriginal))
            var anotadas = (try? JSONDecoder().decode([Recuperacion].self, from: Data(contentsOf: registro(junto: url)))) ?? []
            anotadas.append(r)
            try? JSONEncoder().encode(anotadas).write(to: registro(junto: url))
            return (try abrir(url), r)
        }
    }

    /// Recuperaciones anotadas junto al almacén (para Ajustes y los tests).
    static func recuperaciones(junto url: URL) -> [Recuperacion] {
        (try? JSONDecoder().decode([Recuperacion].self, from: Data(contentsOf: registro(junto: url)))) ?? []
    }
}
