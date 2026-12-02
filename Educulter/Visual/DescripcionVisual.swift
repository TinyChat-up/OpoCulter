import Foundation

extension DibujoVisual {
    /// Narra el estímulo de la vista. Los totales, equivalencias y calificaciones se calculan fuera.
    func descripcionObservable(cotas: Bool = true, paso: Bool = false) -> String {
        guard esValido else { return "Dibujo no disponible" }
        switch self {
        case let .baseDiez(placas, barras, unidades):
            return "Tres columnas: placas de diez por diez, \(placas); barras de diez, \(barras); unidades sueltas, \(unidades)."
        case let .tira(anchos, tramadas):
            return "Tira. " + descripcionPartes(anchos: anchos, altos: [1], tramadas: tramadas)
        case let .rectangulo(anchos, altos, tramadas):
            return "Rectángulo. " + descripcionPartes(anchos: anchos, altos: altos, tramadas: tramadas)
        case let .centesimas(tramadas):
            return "Cuadrícula. " + descripcionPartes(
                anchos: Array(repeating: 1, count: 10), altos: Array(repeating: 1, count: 10), tramadas: tramadas)
        case let .reparto(grupos, fuera):
            let observaciones = grupos.enumerated().map { "Caja \($0.offset + 1): \($0.element) fichas" }
            return observaciones.joined(separator: ". ") + ". Zona exterior: \(fuera) fichas."
        case let .compuesta(ancho, alto, piezas, medidas):
            let solidas = piezas.filter { !$0.hueco }.enumerated().map { i, pieza in
                "Pieza \(i + 1), \(pieza.trama.nombre). " + posicionVertices(pieza, paso: paso)
            }
            let huecos = piezas.filter(\.hueco).map { hueco in
                let soporte = piezas.first { !$0.hueco && contieneHueco(hueco, en: $0) }
                if let radio = hueco.radio, let centro = hueco.vertices.first {
                    let t = paso ? soporte?.traslado : nil
                    let posicion = posicionMalla(centro, traslado: t)
                    let cota = cotas && !paso ? " Radio: \(radio) divisiones." : ""
                    return "Hueco circular, con centro en \(posicion)." + cota
                }
                return "Hueco con borde discontinuo. " + posicionVertices(hueco, paso: paso, soporte: soporte)
            }
            let etiquetas = cotas && !paso ? medidas.map { "Cota: \(textoCota($0))." } : []
            return (["Malla con \(ancho) columnas y \(alto) filas."] + solidas + huecos + etiquetas
                    + (paso ? ["Se muestran las piezas desplazadas."] : [])).joined(separator: " ")
        case let .capas(columnas, filas, alturas):
            let niveles = (1...(alturas.max() ?? 1)).map { nivel in
                let ocupacion = (0..<filas).map { f in
                    let celdas = (0..<columnas).map { alturas[f * columnas + $0] >= nivel ? "cubo" : "hueco" }
                    return "fila \(f + 1): " + celdas.joined(separator: ", ")
                }.joined(separator: "; ")
                return "Capa \(nivel), \(ocupacion)."
            }
            return "Cubos apilados. Base de \(filas) filas y \(columnas) columnas. " + niveles.joined(separator: " ")
        case let .prisma(ancho, fondo, alto, unidad):
            return "Prisma rectangular, con una cara lateral rayada."
                + (cotas ? " Cotas: ancho \(medida(ancho, unidad)), fondo \(medida(fondo, unidad)), altura \(medida(alto, unidad))." : "")
        case let .cilindro(radio, altura, unidad):
            return "Cilindro con la base superior a la vista."
                + (cotas ? " Cotas: radio \(medida(radio, unidad)), altura \(medida(altura, unidad))." : "")
        case let .red(red):
            let grupos = Dictionary(grouping: red.celdas, by: \.y)
            let filas = grupos.keys.sorted().map { y in
                let columnas = grupos[y, default: []].map { String($0.x + 1) }.joined(separator: ", ")
                return "Fila \(y + 1): cuadrados en las columnas \(columnas)."
            }
            return "Seis cuadrados unidos por lados. " + filas.joined(separator: " ")
        case let .barras(datos):
            return descripcionSerie("Gráfico de barras", datos, nivel: cotas ? "valor rotulado" : "altura en el eje vertical")
        case let .sectores(datos):
            return descripcionSerie("Gráfico de sectores numerados", datos, nivel: cotas ? "valor rotulado" : nil)
                + (cotas ? "" : descripcionSectores(datos))
        case let .lineas(datos):
            return descripcionSerie("Gráfico de líneas", datos, nivel: cotas ? "valor rotulado" : "posición en el eje vertical")
        case let .pictograma(datos, escala):
            let filas = datos.map { "\($0.etiqueta): \($0.valor / escala) diamantes." }
            return "Pictograma. Cada diamante representa \(escala). " + filas.joined(separator: " ")
        case let .recuento(datos):
            let filas = datos.map { dato in
                let resto = dato.valor % 5
                let grupos = dato.valor / 5
                return "\(dato.etiqueta): \(grupos) grupos de cuatro marcas cruzadas por una diagonal y \(resto) trazos sueltos."
            }
            return "Tabla de recuento. " + filas.joined(separator: " ")
        case let .urna(fichas):
            return "Urna transparente. " + fichas.map { "Ficha \($0.rotulo), \($0.trama.nombre)." }.joined(separator: " ")
        case let .dado(cara):
            let posiciones = [
                "centro",
                "arriba a la izquierda y abajo a la derecha",
                "arriba a la izquierda, centro y abajo a la derecha",
                "las cuatro esquinas",
                "las cuatro esquinas y el centro",
                "tres filas con un punto a cada lado"
            ]
            return "Cara de un dado con puntos en \(posiciones[cara - 1])."
        case let .ruleta(sectores, destacadas):
            let partes = (0..<sectores).map { "\($0 + 1), \(destacadas.contains($0) ? "con rayas" : "liso")" }
            return "Ruleta de sectores iguales. En sentido horario desde arriba: " + partes.joined(separator: "; ") + "."
        case let .carta(palo, rango):
            return "Carta. Inscripciones visibles: \(nombreCarta(rango)) y \(palo.rawValue)."
        case let .recta(minimo, maximo, marcas):
            let extremos = cotas ? " La escala va de \(minimo) a \(maximo)." : ""
            let posiciones = marcas.map { "Punto a \($0 - minimo) divisiones del extremo izquierdo." }
            return "Recta horizontal de \(maximo - minimo) divisiones." + extremos + " " + posiciones.joined(separator: " ")
        case let .termometro(minimo, maximo, lectura):
            let extremos = cotas ? " Extremos de la escala: \(minimo) y \(maximo) grados." : ""
            return "Termómetro de \(maximo - minimo) divisiones." + extremos
                + " El relleno llega a \(lectura - minimo) divisiones desde abajo."
        case let .cartesiano(limite, puntos):
            let extremos = cotas ? " Los ejes están marcados desde \(-limite) hasta \(limite)." : ""
            let marcas = puntos.enumerated().map { i, punto in
                "\(letra(i)): desde el cruce, \(abs(punto.x)) pasos \(punto.x < 0 ? "a la izquierda" : "a la derecha") y \(abs(punto.y)) \(punto.y < 0 ? "hacia abajo" : "hacia arriba")."
            }
            return "Dos ejes perpendiculares sobre una cuadrícula." + extremos + " " + marcas.joined(separator: " ")
        case let .reloj(hora, minuto):
            let principal = hora.isMultiple(of: 12) ? 12 : hora % 12
            let siguiente = principal == 12 ? 1 : principal + 1
            let marcaLarga = minuto < 5 ? 12 : minuto / 5
            let tramoCorto = minuto == 0 ? "en la marca principal \(principal)" : "entre las marcas principales \(principal) y \(siguiente)"
            return "Reloj con doce marcas principales. Aguja corta \(tramoCorto). Aguja larga a \(minuto % 5) rayas de la marca principal \(marcaLarga), en sentido horario."
        case let .cronologia(inicio, fin, hitos):
            let extremos = cotas ? " Los extremos están rotulados \(inicio) y \(fin)." : ""
            let marcas = hitos.enumerated().map { i, hito in
                let posicion = cotas ? ", rótulo \(hito.valor)" : ""
                return "\(letra(i)), \(hito.etiqueta)\(posicion)."
            }
            return "Línea de tiempo." + extremos + " " + marcas.joined(separator: " ")
        case let .angulo(grados, transportador):
            if transportador {
                let completas = grados / 5
                let posicion = grados.isMultiple(of: 5)
                    ? "en la raya número \(completas) a partir de la base"
                    : "entre las rayas número \(completas) y \(completas + 1) a partir de la base"
                return "Dos rayos y un arco sobre un transportador. Un rayo sigue la base y el otro queda \(posicion)."
            }
            return "Dos rayos con el mismo origen y un arco entre ambos."
                + (cotas ? " La cota dice \(grados) grados." : "")
        case let .circunferencia(radio, conRadio, diametro, cuerda):
            let segmentos = [
                conRadio ? "Segmento del centro al borde" + (cotas ? ", rotulado \(radio)." : ".") : nil,
                diametro ? "Segmento discontinuo de borde a borde que pasa por el centro"
                    + (cotas ? ", rotulado \(radio * 2)." : ".") : nil,
                cuerda ? "Segmento continuo entre dos puntos del borde, por debajo del centro." : nil
            ].compactMap { $0 }
            return (["Circunferencia con el centro marcado."] + segmentos).joined(separator: " ")
        case let .pitagoras(base, altura, unidad):
            return "Triángulo con una esquina marcada. Hay un cuadrado adosado a cada lado; cada cuadrado tiene una trama distinta."
                + (cotas ? " Cotas de los lados de la esquina: \(medida(base, unidad)) y \(medida(altura, unidad))." : "")
        case let .dinero(centimos):
            return "Fichas con estos valores: " + centimos.map(formatoEuros).joined(separator: ", ") + "."
        case let .silabas(palabras), let .vocales(palabras), let .rayosX(palabras):
            return palabras.map { palabra in
                let capas = palabra.capas.map(\.nombre).joined(separator: ", ")
                return capas.isEmpty ? palabra.texto : "\(palabra.texto), \(capas)"
            }.joined(separator: ". ")
        case let .escena(objeto, numero):
            return descripcionEscena(objeto) + (numero.map { " Lleva el número \($0)." } ?? "")
        case let .recuerdo(anverso, reverso):
            return paso ? reverso : anverso
        case let .pareja(texto, puerto):
            return "\(texto), puerto \(puerto)."
        }
    }
}

private func posicionMalla(_ punto: PuntoVisual, traslado: PuntoVisual?) -> String {
    "\(punto.x + (traslado?.x ?? 0)) divisiones a la derecha y \(punto.y + (traslado?.y ?? 0)) hacia abajo"
}

private func posicionVertices(_ pieza: PiezaVisual, paso: Bool, soporte: PiezaVisual? = nil) -> String {
    let traslado = paso ? (soporte ?? pieza).traslado : nil
    let vertices = pieza.vertices.map { posicionMalla($0, traslado: traslado) }
    return "Vértices desde la esquina superior izquierda de la malla: " + vertices.joined(separator: "; ") + "."
}

private func descripcionEscena(_ objeto: ObjetoVisual) -> String {
    switch objeto {
    case .tubo: "Forma cilíndrica horizontal, con un extremo abierto y la pared visible."
    case .fuente: "Varios chorros de agua salen de un punto central hacia una pila elevada."
    case .persiana: "Láminas horizontales enmarcadas, con un cordón lateral."
    case .puerta: "Panel rectangular vertical con pomo a un lado."
    case .altavoz: "Silueta en forma de bocina, con arcos que se abren hacia un lado."
    case .atril: "Superficie inclinada sobre un pie vertical."
    case .escenario: "Plataforma elevada entre dos cortinas, delante de un fondo vacío."
    case .sobre: "Rectángulo apaisado con solapa triangular y pliegues diagonales."
    case .hojaArbol: "Silueta ovalada y puntiaguda, con un tallo corto y nervios."
    case .papel: "Rectángulo fino con una esquina doblada y cuatro líneas escritas."
    case .banco: "Asiento largo con dos patas y un respaldo de dos listones."
    }
}

private func descripcionPartes(anchos: [Int], altos: [Int], tramadas: Set<Int>) -> String {
    let anchosIguales = Set(anchos).count == 1
    let altosIguales = Set(altos).count == 1
    let disposicion = "Filas: \(altos.count). Columnas: \(anchos.count)."
        + (anchosIguales ? " Columnas de igual anchura." : " Anchuras relativas: \(anchos.map(String.init).joined(separator: ", ")).")
        + (altosIguales ? " Filas de igual altura." : " Alturas relativas: \(altos.map(String.init).joined(separator: ", ")).")
    let marcas = (0..<altos.count).map { f in
        let columnas = anchos.indices.filter { tramadas.contains(f * anchos.count + $0) }
        let marcadas = columnas.isEmpty ? "ninguna" : columnas.map { String($0 + 1) }.joined(separator: ", ")
        return "Fila \(f + 1), columnas con rayas: \(marcadas)."
    }
    return disposicion + " " + marcas.joined(separator: " ")
}

private func descripcionSerie(_ tipo: String, _ datos: [DatoVisual], nivel: String?) -> String {
    let filas = datos.enumerated().map { i, dato in
        let valor = nivel.map { ", \($0): \(dato.valor)" } ?? ""
        return "\(i + 1), \(dato.etiqueta)\(valor)"
    }
    return tipo + ". " + filas.joined(separator: "; ") + "."
}

private func descripcionSectores(_ datos: [DatoVisual]) -> String {
    // Barrido equivalente al de la figura. Da posiciones de bordes, sin calcular porcentajes.
    let suma = Double(datos.map(\.valor).reduce(0, +))
    var acumulado = 0
    let bordes = datos.dropLast().enumerated().map { i, dato in
        acumulado += dato.valor
        let paso = Double(acumulado) / suma * 12
        if paso.rounded() == paso {
            return "fin del sector \(i + 1) a las \(Int(paso))"
        }
        let marca = Int(paso.rounded(.down))
        return "fin del sector \(i + 1) entre las \(marca == 0 ? 12 : marca) y las \(marca + 1)"
    }
    guard !bordes.isEmpty else { return " Un solo sector ocupa toda la esfera." }
    return " Posiciones aproximadas en una esfera de reloj: " + bordes.joined(separator: "; ") + "."
}
