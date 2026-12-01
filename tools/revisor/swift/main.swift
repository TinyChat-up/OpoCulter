// Exportador del volcado de ítems para el revisor de preguntas (tools/revisor).
//
// Se compila junto con los archivos de Educulter/Core que solo usan Foundation (lo hace
// tools/revisor/exportar.sh, en Linux o en el Mac) y escribe una pregunta por línea (JSONL):
//   exportar <carpeta Content> <salida.jsonl> [semillas=200] [sesiones.jsonl]
// Para cada plantilla (aprobada o en borrador; el estado va en cada línea) genera
// `semillas` × 6 niveles con MotorGeneradores.ajustada, y añade los ítems estáticos.
// No cambia nada del contenido: solo lee.
import Foundation

let args = CommandLine.arguments
guard args.count >= 3 else {
    FileHandle.standardError.write(Data("uso: exportar <Content> <salida.jsonl> [semillas]\n".utf8))
    exit(2)
}
let raiz = URL(fileURLWithPath: args[1])
let salida = args[2]
let semillas = args.count > 3 ? (UInt64(args[3]) ?? 200) : 200

let banco = try CargadorContenido(raiz: raiz).cargar(politica: .todos)
FileManager.default.createFile(atPath: salida, contents: nil)
guard let fh = FileHandle(forWritingAtPath: salida) else { fatalError("no se puede escribir \(salida)") }

let enc = JSONEncoder()
enc.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]

/// Línea del volcado: metadatos + el ítem tal cual lo ve la app (Codable de Item).
func linea(_ item: Item, plantilla: Plantilla?, tipo: String, nivel: Int, semilla: UInt64?, complejidad: Double?, estado: String) throws -> Data {
    let itemJSON = try JSONSerialization.jsonObject(with: try enc.encode(item))
    var o: [String: Any] = [
        "plantilla": plantilla?.id ?? "", "tipo": tipo, "competencia": item.competencia,
        "nivel": nivel, "peldano": item.peldano, "mecanica": item.mecanica.rawValue,
        "estado": estado, "item": itemJSON, "estatico": plantilla == nil,
    ]
    if let semilla { o["semilla"] = semilla }
    if let complejidad { o["complejidad"] = complejidad }
    if let j = item.juego { o["juego"] = j }
    var d = try JSONSerialization.data(withJSONObject: o, options: [.sortedKeys, .withoutEscapingSlashes])
    d.append(0x0A)
    return d
}

var total = 0, fallidos = 0
for base in banco.plantillas {
    for d in 1...6 {
        let p = MotorGeneradores.ajustada(base, dificultad: d)
        var bloque = Data()
        for s in UInt64(0)..<semillas {
            do {
                let m = try MotorGeneradores.muestra(p, semilla: s, recursos: banco.recursos)
                let item = MotorGeneradores.item(p, semilla: s, muestra: m)
                bloque.append(try linea(item, plantilla: base, tipo: base.tipo, nivel: d, semilla: s,
                                        complejidad: m.complejidad, estado: base.validacion.estado.rawValue))
                total += 1
            } catch {
                fallidos += 1
            }
        }
        fh.write(bloque)
    }
}
// Tamaño del espacio de cada plantilla de banco fijo y nivel (claves únicas que enumera el generador,
// hasta 20 000): su cobertura se mide contra él. La lista es la de BANCOS_FIJOS en revisar.py.
let bancosFijos: Set<String> = ["fraseHueco", "tildeContexto", "literatura", "glosario", "recursos", "formacion",
                                "evidenciaResumen", "editor", "lema", "palabrasVariables", "formasNoPersonales"]
var espacios: [String: [String: Int]] = [:]
for base in banco.plantillas where bancosFijos.contains(base.tipo) {
    guard let g = MotorGeneradores.generador(base.tipo) else { continue }
    var porNivel: [String: Int] = [:]
    for d in 1...6 {
        let p = MotorGeneradores.ajustada(base, dificultad: d)
        porNivel[String(d)] = g.enumerar(p, recursos: banco.recursos, limite: CatalogoPreguntas.limitePorPlantilla).count
    }
    espacios[base.id] = porNivel
}
let rutaEspacios = (salida as NSString).deletingLastPathComponent + "/espacios.json"
try JSONSerialization.data(withJSONObject: espacios, options: [.sortedKeys, .prettyPrinted]).write(to: URL(fileURLWithPath: rutaEspacios))

var estaticos = 0
for item in banco.itemsEstaticos {
    fh.write(try linea(item, plantilla: nil, tipo: "estatico", nivel: item.dificultad, semilla: nil,
                       complejidad: nil, estado: item.validacion.estado.rawValue))
    estaticos += 1
}
fh.closeFile()
print("plantillas=\(banco.plantillas.count) generados=\(total) sin_caso=\(fallidos) estaticos=\(estaticos)")

// Sesiones diarias simuladas con el constructor real (ConstructorSesion + PlanEstudio), para un
// usuario nuevo (sin estados, remedios ni repasos): solo lo nuevo según el plan. Para variar la
// competencia en curso, el plan se rota. Política de carga de Release (solo aprobados).
if args.count > 4 {
    let rutaSesiones = args[4]
    FileManager.default.createFile(atPath: rutaSesiones, contents: nil)
    guard let fs = FileHandle(forWritingAtPath: rutaSesiones) else { fatalError("no se puede escribir \(rutaSesiones)") }
    var calendario = Calendar(identifier: .gregorian)
    calendario.timeZone = TimeZone(identifier: "Europe/Madrid")!
    let ahora = Date(timeIntervalSince1970: 1_796_000_000)
    var sesiones = 0
    for semilla in UInt64(1)...12 {
        let b = try CargadorContenido(raiz: raiz).cargar(politica: .soloAprobados, semillaBase: semilla)
        let plan = PlanEstudio(banco: b, diagnostico: nil)
        for foco in FocoSesion.allCases {
            var ordenadas = plan.ordenadas(area: foco.area).filter { b.tieneItems(competencia: $0, peldanoMaximo: 4) }
            if foco == .mixto { ordenadas = plan.mixto(ordenadas) }
            guard !ordenadas.isEmpty else { continue }
            for duracion in DuracionSesion.allCases {
                let k = Int(semilla &* 7 &+ UInt64(duracion.rawValue)) % ordenadas.count
                let rotado = Array(ordenadas[k...] + ordenadas[..<k])
                let s = ConstructorSesion(banco: b).construir(
                    n: duracion.itemsPorDefecto, foco: foco, estados: [:], remedios: [], plan: rotado, vistos: [:],
                    ahora: ahora, calendario: calendario, semilla: semilla &* 1_000_003 &+ UInt64(duracion.rawValue))
                let items: [[String: Any]] = s.items.map { r in
                    let it = b.item(id: r.itemId)
                    return ["id": r.itemId, "motivo": r.motivo.rawValue, "competencia": it?.competencia ?? "",
                            "mecanica": it?.mecanica.rawValue ?? "", "clave": it?.claveGenerada ?? "",
                            "enunciado": it?.enunciado ?? "", "juego": it?.juego ?? "",
                            "plantilla": MotorGeneradores.partes(de: r.itemId)?.plantilla ?? ""]
                }
                let o: [String: Any] = ["foco": foco.rawValue, "n": duracion.itemsPorDefecto, "semilla": semilla,
                                        "enCurso": rotado.first ?? "", "items": items]
                var d = try JSONSerialization.data(withJSONObject: o, options: [.sortedKeys, .withoutEscapingSlashes])
                d.append(0x0A)
                fs.write(d)
                sesiones += 1
            }
        }
    }
    fs.closeFile()
    print("sesiones=\(sesiones)")
}
