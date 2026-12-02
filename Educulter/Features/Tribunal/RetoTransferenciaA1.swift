import Foundation

/// Práctica original de respuesta abierta. No se mezcla con preguntas ni notas del Tribunal.
struct RetoTransferenciaA1: Identifiable, Equatable, Sendable {
    enum Area: String, Hashable, Sendable {
        case matematicas = "MAT"
        case lengua = "LEN"

        var nombre: String { self == .matematicas ? "Matemáticas" : "Lengua" }
    }

    let id: String
    let area: Area
    let tema: String
    let competencias: [String]
    let enunciado: String
    let solucion: String
    let criterios: [String]

    /// El reto se propone solo si entrena una de las competencias de los ítems jugados.
    /// La rotación es determinista: cambiar de vista no cambia el reto de esa ronda.
    static func paraRonda(competencias: [String], semilla: UInt64, excluidos: Set<String> = []) -> Self? {
        let conjunto = Set(competencias)
        let adecuados = catalogo.filter { reto in
            !excluidos.contains(reto.id) && reto.competencias.contains { conjunto.contains($0) }
        }
        guard !adecuados.isEmpty else { return nil }
        return adecuados[Int(semilla % UInt64(adecuados.count))]
    }

    static let catalogo: [Self] = [
        .init(id: "TR.MAT.FRACCIONES", area: .matematicas, tema: "Fracciones equivalentes",
              competencias: ["MAT.NUM.FRAEQ", "MAT.NUM.FRAREP"],
              enunciado: "Dos recipientes iguales están llenos hasta 5/8 y 15/24 de su capacidad, respectivamente. ¿Contienen la misma cantidad? Justifica tu respuesta con una operación.",
              solucion: "Sí. Si multiplicas el numerador y el denominador de 5/8 por 3, obtienes 15/24. También puedes dividir los dos términos de 15/24 entre 3. Como los recipientes tienen la misma capacidad, contienen la misma cantidad.",
              criterios: ["Concluí que la cantidad era la misma.", "Justifiqué la equivalencia con una operación válida, por ejemplo, multiplicando ambos términos por 3."]),
        .init(id: "TR.MAT.PRECIO", area: .matematicas, tema: "Precio antes del descuento",
              competencias: ["MAT.POR.TOTAL"],
              enunciado: "Después de un descuento del 20 %, un abrigo cuesta 56 €. ¿Cuánto costaba antes del descuento? Escribe el cálculo y explica qué representa el 56.",
              solucion: "56 € es el 80 % del precio inicial. Si llamas P al precio inicial, 0,80 × P = 56, así que P = 56 ÷ 0,80 = 70 €. Comprobación: el descuento es 14 € y 70 − 14 = 56.",
              criterios: ["Identifiqué los 56 € como el 80 % del precio inicial.", "Recuperé el precio inicial: 70 €.", "Expliqué el cálculo sin aplicar el 20 % directamente a 56 €."]),
        .init(id: "TR.MAT.MEDIANA", area: .matematicas, tema: "Mediana con frecuencias",
              competencias: ["MAT.EST.CENTRAL", "MAT.EST.FREC"],
              enunciado: "En un grupo de 8 personas, 3 leyeron 2 libros, 1 leyó 4 libros y 4 leyeron 6 libros. Calcula la mediana e indica qué posiciones ocupan los datos que usas.",
              solucion: "Ordenados, los datos son 2, 2, 2, 4, 6, 6, 6 y 6. Hay ocho personas, así que tomamos la cuarta y la quinta posiciones: 4 y 6. La mediana es (4 + 6) ÷ 2 = 5 libros, aunque nadie haya leído exactamente cinco.",
              criterios: ["Usé las frecuencias: hay ocho datos, no tres.", "Señalé la cuarta y la quinta posiciones: 4 y 6.", "Calculé una mediana de 5 libros."]),
        .init(id: "TR.LEN.AGUDAS", area: .lengua, tema: "Tildes y sílaba tónica",
              competencias: ["LEN.ORT.AGU"],
              enunciado: "Reescribe bien esta frase: «El almacen del barrio tiene un cartel azul». Justifica la escritura de las palabras que nombran el establecimiento y el letrero.",
              solucion: "«El almacén del barrio tiene un cartel azul». Almacén y cartel son agudas. Almacén lleva tilde porque acaba en n; cartel no lleva tilde porque acaba en l.",
              criterios: ["Corregí «almacen» y no cambié «cartel».", "Identifiqué las dos como agudas y justifiqué la tilde de cada una por su terminación."]),
        .init(id: "TR.LEN.PORQUES", area: .lengua, tema: "Por qué y porque",
              competencias: ["LEN.ORT.PQ"],
              enunciado: "Completa «No sé ___ han cerrado la biblioteca. Creo que ha sido ___ están haciendo obras». Justifica el uso de cada forma.",
              solucion: "«No sé por qué han cerrado la biblioteca. Creo que ha sido porque están haciendo obras». «Por qué» introduce una pregunta indirecta. «Porque» presenta la causa y equivale a «ya que».",
              criterios: ["Escribí «por qué» y «porque» en el orden correcto.", "Diferencié la pregunta indirecta de la expresión de causa."]),
        .init(id: "TR.LEN.CONTEXTO", area: .lengua, tema: "Significado por contexto",
              competencias: ["LEN.LEX.CTX"],
              enunciado: "Lee: «Intentó parecer tranquilo, pero el temblor de sus manos delató su nerviosismo». Sustituye «delató» por otra palabra o expresión que mantenga el sentido y señala una pista de la frase.",
              solucion: "Por ejemplo, «el temblor de sus manos reveló su nerviosismo». También encajan «mostró» o «puso de manifiesto». La pista es que le temblaban las manos pese a intentar parecer tranquilo.",
              criterios: ["Propuse una palabra o expresión que significa revelar algo.", "Señalé una pista de la frase y expliqué la relación con lo que se descubre."])
    ]
}

/// Estado local de un reto, sin notas, XP, ni acceso a datos de los simulacros.
struct PracticaTransferenciaA1: Equatable, Sendable {
    var borrador = ""
    var escribirEnApp = false
    private(set) var revelada = false
    private(set) var criteriosMarcados: Set<Int> = []

    mutating func revelar() { revelada = true }

    mutating func alternarCriterio(_ indice: Int, en reto: RetoTransferenciaA1) {
        guard revelada, reto.criterios.indices.contains(indice) else { return }
        if criteriosMarcados.remove(indice) == nil { criteriosMarcados.insert(indice) }
    }
}
