#if DEBUG
import SwiftUI

/// Revisión de contenido (solo Debug). Lista todos los ítems por bloque, permite abrir
/// cualquiera en su mecánica real (sobre un progreso en memoria, sin tocar el real) y
/// muestra los errores del validador. Se abre con una pulsación larga en el título de Hoy.
struct PantallaRevision: View {
    @Environment(EntornoApp.self) private var entorno
    @Environment(\.dismiss) private var cerrar
    @State private var ronda: RondaViewModel?
    @State private var filtro = ""

    var body: some View {
        NavigationStack {
            List {
                if let banco = entorno.banco {
                    seccionValidacion(banco)
                    seccionGeneradores(banco)
                    ForEach(banco.catalogo.todosLosBloques) { bloque in
                        let items = banco.items(bloque: bloque.id).filter { filtro.isEmpty || $0.id.localizedCaseInsensitiveContains(filtro) }
                        if !items.isEmpty {
                            Section("\(bloque.nombre) · \(items.count)") {
                                ForEach(items) { item in fila(item) }
                            }
                        }
                    }
                    let tarjetas = banco.teoria
                    if !tarjetas.isEmpty {
                        Section("Teoría · \(tarjetas.count)") {
                            ForEach(tarjetas) { t in
                                NavigationLink {
                                    ScrollView { VistaTarjetaTeoria(tarjeta: t, acento: Paleta.tinta(competencia: t.competencia)).padding() }
                                        .background(Paleta.fondo)
                                        .navigationTitle(t.id)
                                } label: {
                                    VStack(alignment: .leading) {
                                        Text(t.titulo).font(.body.weight(.medium))
                                        Text(t.id).font(.caption).foregroundStyle(Paleta.textoSecundario)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .searchable(text: $filtro, prompt: "Filtrar por id")
            .navigationTitle("Revisión de contenido")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cerrar") { cerrar() } }
            }
            .fullScreenCover(item: $ronda) { modelo in
                PantallaRonda(modelo: modelo, ayudasDePrueba: true) { ronda = nil }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("pantallaRevision")
    }

    private func seccionValidacion(_ banco: BancoContenido) -> some View {
        let errores = ValidadorContenido().validar(banco)
        return Section("Validador · \(errores.count) errores") {
            if errores.isEmpty {
                Label("Todo el contenido es válido", systemImage: "checkmark.seal.fill").foregroundStyle(Paleta.exito)
            } else {
                ForEach(Array(errores.enumerated()), id: \.offset) { _, e in
                    VStack(alignment: .leading) {
                        Text(e.elemento).font(.caption.weight(.semibold)).foregroundStyle(Paleta.fallo)
                        Text(e.mensaje).font(.footnote)
                    }
                }
            }
        }
    }

    /// Plantillas de generador (con selector de semilla) y recuento del catálogo de preguntas.
    private func seccionGeneradores(_ banco: BancoContenido) -> some View {
        Section("Plantillas · \(banco.plantillas.count)") {
            NavigationLink {
                RevisionRecuentos(banco: banco)
            } label: {
                Label("Recuentos del catálogo de preguntas", systemImage: "number")
            }
            .accessibilityIdentifier("revisionRecuentos")
            ForEach(banco.plantillas) { p in
                NavigationLink {
                    RevisionPlantilla(plantilla: p, banco: banco) { id in
                        if let servicio = entorno.servicioDeRevision() { ronda = RondaViewModel(servicio: servicio, tipo: .items([id])) }
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(p.id) · \(p.tipo)").font(.body.weight(.medium))
                        Text("\(p.mecanica.rawValue) · peldaño \(p.peldano) · dificultad \(p.dificultad) · \(p.validacion.estado.rawValue)")
                            .font(.caption).foregroundStyle(Paleta.textoSecundario)
                    }
                }
                .accessibilityIdentifier("plantilla_\(p.id)")
            }
        }
    }

    private func fila(_ item: Item) -> some View {
        Button {
            if let servicio = entorno.servicioDeRevision() {
                ronda = RondaViewModel(servicio: servicio, tipo: .items([item.id]))
            }
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.enunciado).font(.body).foregroundStyle(Paleta.textoPrincipal).lineLimit(2)
                Text("\(item.id) · \(item.mecanica.rawValue) · peldaño \(item.peldano) · \(item.validacion.estado.rawValue)")
                    .font(.caption).foregroundStyle(Paleta.textoSecundario)
            }
        }
        .accessibilityIdentifier("revision_\(item.id)")
    }
}

/// Una plantilla con selector de semilla: muestra el ítem generado y lo abre en su mecánica real.
struct RevisionPlantilla: View {
    let plantilla: Plantilla
    let banco: BancoContenido
    let abrir: (String) -> Void
    @State private var semilla: Int = 0

    var body: some View {
        let generado = Result { try MotorGeneradores.generar(plantilla, semilla: UInt64(semilla), recursos: banco.recursos) }
        let muestra = try? MotorGeneradores.muestra(plantilla, semilla: UInt64(semilla), recursos: banco.recursos)
        List {
            Section("Semilla") {
                Stepper("Semilla \(semilla)", value: $semilla, in: 0...999_999)
                    .accessibilityIdentifier("selectorSemilla")
                HStack {
                    Button("−100") { semilla = max(0, semilla - 100) }
                    Spacer()
                    Button("Aleatoria") { semilla = Int.random(in: 0...999_999) }
                    Spacer()
                    Button("+100") { semilla = min(999_999, semilla + 100) }
                }
                .buttonStyle(.borderless)
            }
            switch generado {
            case .success(let item):
                Section("Ítem \(item.id)") {
                    Text(item.enunciado).font(.body)
                    if let muestra {
                        LabeledContent("Clave canónica", value: muestra.clave)
                        LabeledContent("Complejidad", value: String(format: "%.2f", muestra.complejidad))
                    }
                    Text(item.explicacion).font(.footnote).foregroundStyle(Paleta.textoSecundario)
                    ForEach(Array(item.erroresHabituales.enumerated()), id: \.offset) { _, e in
                        Text("\(e.respuesta): \(e.feedback)").font(.caption).foregroundStyle(Paleta.textoSecundario)
                    }
                    let errores = ValidadorContenido().validar(item: item, competencias: Set(banco.catalogo.todasLasCompetencias.map(\.id)))
                    Label(errores.isEmpty ? "Pasa el validador" : "\(errores.count) errores", systemImage: errores.isEmpty ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(errores.isEmpty ? Paleta.exito : Paleta.fallo)
                    Button("Abrir en su mecánica") { abrir(item.id) }
                        .accessibilityIdentifier("abrirPlantilla")
                }
            case .failure(let error):
                Section("Error") { Text(String(describing: error)).foregroundStyle(Paleta.fallo) }
            }
        }
        .navigationTitle(plantilla.id)
        .accessibilityIdentifier("revisionPlantilla")
    }
}

/// Tabla de recuentos del catálogo de preguntas (ítems estáticos + variantes únicas).
struct RevisionRecuentos: View {
    let banco: BancoContenido
    @State private var recuento: RecuentoCatalogo?

    var body: some View {
        List {
            if let r = recuento {
                Section("Total") {
                    LabeledContent("Preguntas únicas", value: "\(r.exacto ? "" : "≥ ")\(r.total)")
                    LabeledContent("Estáticas", value: "\(r.estaticos)")
                    LabeledContent("Generadas", value: "\(r.generados)")
                }
                Section("Por área") { filas(r.porArea) }
                Section("Por bloque") { filas(r.porBloque) }
                Section("Por dificultad") { filas(Dictionary(uniqueKeysWithValues: r.porDificultad.map { ("Dificultad \($0.key)", $0.value) })) }
                Section("Por peldaño") { filas(Dictionary(uniqueKeysWithValues: r.porPeldano.map { ("Peldaño \($0.key)", $0.value) })) }
                Section("Por plantilla") {
                    ForEach(r.plantillas, id: \.id) { p in
                        VStack(alignment: .leading, spacing: 2) {
                            LabeledContent("\(p.id) · \(p.tipo)", value: "\(p.exacto ? "" : "≥ ")\(p.variantes)")
                            if let nota = p.nota { Text(nota).font(.caption).foregroundStyle(Paleta.textoSecundario) }
                        }
                    }
                }
            } else {
                ProgressView("Contando…")
            }
        }
        .navigationTitle("Recuentos")
        .accessibilityIdentifier("revisionRecuentosTabla")
        .task {
            let banco = banco
            recuento = await Task.detached { CatalogoPreguntas.recuento(banco) }.value
        }
    }

    private func filas(_ d: [String: Int]) -> some View {
        ForEach(d.sorted { $0.key < $1.key }, id: \.key) { k, v in LabeledContent(k, value: "\(v)") }
    }
}

/// Progreso real generado con el motor (solo Debug, `-progresoDemo`) para capturas de Progreso,
/// Camino y Rescate: responde rondas y una partida con las mismas llamadas que la interfaz.
enum ProgresoDemo {
    @MainActor
    static func jugar(_ servicio: ServicioSesion) {
        for (k, tipo) in [TipoRonda.area("LEN"), .area("MAT"), .area("LEN")].enumerated() {
            let modelo = RondaViewModel(servicio: servicio, tipo: tipo)
            var i = 0
            while modelo.fase == .respondiendo || modelo.fase == .teoria, i < 20 {
                if modelo.fase == .teoria { modelo.empezarTrasTeoria(); continue }
                modelo.rellenarParaPruebas(correcta: (i + k) % 4 != 3)
                modelo.comprobar()
                modelo.continuar()
                i += 1
            }
        }
        let partida = RondaViewModel(servicio: servicio, tipo: .supervivencia(area: nil))
        var i = 0
        while partida.fase == .respondiendo, i < 40 { partida.rellenarParaPruebas(correcta: i < 7); partida.comprobar(); partida.continuar(); i += 1 }
    }
}

extension ProgresoDemo {
    static let errorDemo = "ERR.MAT.POR.TOTAL.4"

    /// Historial de prueba (`-errorDemo`): falla dos ítems de porcentajes con la respuesta que delata
    /// el mismo error típico, con las mismas llamadas que la interfaz. El error queda activo.
    @MainActor
    static func forzarError(_ servicio: ServicioSesion) throws {
        guard try !servicio.estadoErrores().activo(errorDemo),
              let p = servicio.banco.plantilla(id: "MAT.POR.TOTAL.G01") else { return }
        var fallados = 0
        for item in servicio.banco.variantes(de: p) where fallados < 2 {
            guard let h = item.erroresHabituales.first(where: { $0.error == errorDemo }) else { continue }
            let r = Evaluador.evaluar(.numerico(h.respuesta), para: item)
            guard !r.correcto else { continue }
            _ = try servicio.registrar(item: item, resultado: r, usoPista: false, combo: 0, motivo: .repaso, errorRemedio: nil)
            fallados += 1
        }
    }
}

/// Escenas fijas para generar capturas (`-captura <escena>`).
struct VistaCaptura: View {
    @Environment(EntornoApp.self) private var entorno
    let escena: String
    @State private var ronda: RondaViewModel?
    @State private var examen: ModeloExamen?
    @State private var escrito: ModeloEscrito?
    @State private var listo = false

    var body: some View {
        Group {
            if !listo && entorno.opciones.progresoDemo { Paleta.fondo } else { escenaVista }
        }
        .task { preparar() }
    }

    @ViewBuilder
    private var escenaVista: some View {
        Group {
            let partes = escena.split(separator: ":").map(String.init)
            switch partes.first {
            case "tribunal":
                if let servicio = entorno.servicio { PantallaTribunal(servicio: servicio) }
            case "sala", "borrador", "autoevaluacion":
                if let examen { PantallaExamen(modelo: examen, cerrar: {}, hojaInicial: partes.first == "sala" ? "mapa" : (partes.first == "borrador" ? "borrador" : nil)) } else { Paleta.fondo }
            case "resultadoExamen", "informeExamen":
                if let examen { PantallaCorreccionExamen(modelo: examen, cerrar: {}, alInforme: partes.first == "informeExamen") } else { Paleta.fondo }
            case "escrito", "papel":
                if let escrito { PantallaEscrito(modelo: escrito, cerrar: {}, hojaInicial: partes.dropFirst().first) } else { Paleta.fondo }
            case "correccionEscrito", "informeEscrito":
                if let escrito { PantallaCorreccionEscrito(modelo: escrito, cerrar: {}, alInforme: partes.first == "informeEscrito") } else { Paleta.fondo }
            case "pdf":
                if let s = entorno.banco?.tribunal.original("SIM.OR.01") { HojaPDF(simulacro: s, empezarEnPapel: {}, corregirEnPapel: {}) }
            case "item", "resumen", "partida", "finPartida", "diagnostico", "plan", "prueba", "sesion", "sesionInicio", "ejemplo", "fallo", "variante":
                if let ronda { PantallaRonda(modelo: ronda) {} } else { Paleta.fondo }
            case "camino":
                if let servicio = entorno.servicio { PantallaCamino(servicio: servicio) }
            case "nodo":
                if let servicio = entorno.servicio, let n = try? servicio.camino(area: "LEN").flatMap(\.nodos).first(where: { $0.id == (partes.dropFirst().first ?? "") }) {
                    HojaNodo(nodo: n, servicio: servicio, recomendada: "Agudas, llanas y esdrújulas") { _ in }
                }
            case "progreso":
                if let servicio = entorno.servicio { PantallaProgreso(servicio: servicio) }
            case "ajustes":
                if let servicio = entorno.servicio { NavigationStack { PantallaAjustes(servicio: servicio) } }
            case "rescate":
                if let servicio = entorno.servicio { PantallaRescate(servicio: servicio) { _ in } }
            case "supervivencia":
                if let servicio = entorno.servicio { PantallaInicioSupervivencia(servicio: servicio) { _ in } }

            case "teoria":
                ScrollView {
                    if let t = entorno.banco?.teoria.first(where: { $0.id == partes.dropFirst().first }) {
                        VistaTarjetaTeoria(tarjeta: t, acento: Paleta.tinta(competencia: t.competencia)).padding(Espacio.l)
                    }
                }
                .background(Paleta.fondo.ignoresSafeArea())
            case "revision":
                PantallaRevision()
            case "mapa":
                VistaLlegaPronto(titulo: "Camino", icono: "point.topleft.down.to.point.bottomright.curvepath",
                                 texto: "Las rutas de Lengua y Matemáticas, competencia a competencia, con tu dominio y los Retos de bloque.")
            case "bienvenida":
                PantallaBienvenida { _ in }
            case "perfil":
                PantallaPerfil(avatar: 0) { _ in }
            case "personajes":
                CatalogoPersonajes()
            case "avatares":
                CatalogoAvatares()
            case "plantilla":
                if let banco = entorno.banco, let p = banco.plantilla(id: partes.dropFirst().first ?? "") {
                    NavigationStack { RevisionPlantilla(plantilla: p, banco: banco) { _ in } }
                }
            case "recuentos":
                if let banco = entorno.banco { NavigationStack { RevisionRecuentos(banco: banco) } }
            default:
                VistaRaiz()
            }
        }
    }

    private func preparar() {
        guard ronda == nil, let servicio = entorno.servicio, let banco = entorno.banco else { return }
        let partes = escena.split(separator: ":").map(String.init)
        if entorno.opciones.progresoDemo { ProgresoDemo.jugar(servicio) }
        listo = true
        func jugarHastaElFinal(_ modelo: RondaViewModel, aciertaHasta: Int) {
            var i = 0
            while modelo.fase == .respondiendo, i < 60 {
                modelo.rellenarParaPruebas(correcta: i < aciertaHasta)
                modelo.comprobar()
                modelo.continuar()
                i += 1
            }
        }
        switch partes.first {
        case "escrito", "papel", "correccionEscrito", "informeEscrito":
            // Simulacro escrito original (05J): «La plaza a oscuras» empezado hace 37 min.
            guard let original = banco.tribunal.original("SIM.OR.01"),
                  var i = try? servicio.empezarEscrito(original.id, formato: partes.first == "papel" ? .papel : .app) else { return }
            i.inicio = servicio.reloj.ahora.addingTimeInterval(-(37 * 60 + 12))
            let respuestas = ["L01": "En la plaza se va la luz y los vecinos se organizan para iluminarla con lo que tienen en casa.",
                              "L02": "Que la vecina mayor ya había vivido apagones: «sabía dónde estaba cada vela».",
                              "L03": "Es un texto narrativo: cuenta hechos en orden, con personajes y un narrador.",
                              "M01": "3/8 de 40 = 15; quedan 25. 2/5 de 25 = 10. Quedan 15."]
            if partes.first != "papel" { i.respuestas = respuestas }
            i.marcas = ["L04", "M02"]
            i.actual = "L03"
            if partes.first == "correccionEscrito" || partes.first == "informeEscrito" {
                i.entrega = servicio.reloj.ahora
                for (k, p) in original.datos.preguntas.enumerated() where partes.first == "informeEscrito" || k < 3 {
                    i.criterios[p.id] = [true, k % 3 != 2, k % 4 != 3]
                }
                if partes.first == "informeEscrito" { i.faltasTildes = 2 }
            }
            try? servicio.guardar(i)
            escrito = ModeloEscrito(servicio: servicio, simulacro: original, intento: i)
            return
        case "sala", "borrador", "autoevaluacion", "resultadoExamen", "informeExamen":
            // Tribunal (05I): 2026 ordinaria con algunas respuestas; corregido según la escena.
            let area = partes.first == "autoevaluacion" ? "LEN" : nil
            guard var s = try? servicio.empezarExamen(area.map { .medio("OF.2026.O", area: $0) } ?? .oficial("OF.2026.O")) else { return }
            s.restante = 52 * 60 + 17
            for i in 0..<(partes.first == "resultadoExamen" ? s.preguntas.count : min(7, s.preguntas.count)) {
                s.respuestas[i] = CorrectorExamen.area(s.preguntas[i], datos: banco.tribunal) == "MAT" ? .init(valor: "12,5", unidad: "m²") : .init(texto: "El narrador cuenta el encuentro de don Quijote con unos labradores que llevan imágenes de santos.")
            }
            s.marcadas = [2, 5]
            s.actual = partes.first == "borrador" ? 16 : (area == nil ? 12 : 0)
            if partes.first != "sala" && partes.first != "borrador" {
                s.entregar(ahora: servicio.reloj.ahora)
                let pendientes = CorrectorExamen.pendientesDeAutoevaluar(s, banco: banco)
                if partes.first != "autoevaluacion" {
                    for (k, i) in pendientes.enumerated() { s.autoevaluaciones[i] = .init(nivel: k % 4 == 3 ? .mal : .bien, palabras: k == 0 ? 1 : 0, tildes: 0) }
                }
            }
            let modelo = ModeloExamen(servicio: servicio, sesion: s)
            if partes.first == "resultadoExamen" || partes.first == "informeExamen" { modelo.corregir() }
            examen = modelo
            return
        case "partida":
            let modelo = RondaViewModel(servicio: servicio, tipo: .supervivencia(area: nil))
            for _ in 0..<5 { modelo.rellenarParaPruebas(correcta: true); modelo.comprobar(); modelo.continuar() }
            ronda = modelo
            return
        case "finPartida":
            let modelo = RondaViewModel(servicio: servicio, tipo: .supervivencia(area: nil))
            jugarHastaElFinal(modelo, aciertaHasta: 9)
            ronda = modelo
            return
        case "diagnostico":
            ronda = RondaViewModel(servicio: servicio, tipo: .diagnostico)
            return
        case "ejemplo":
            // Ejemplo resuelto de Matemáticas en el peldaño 1, con dos pasos a la vista (o los que diga la escena).
            let c = partes.dropFirst().first ?? banco.catalogo.todasLasCompetencias.map(\.id).first { c in
                Catalogo.area(de: c) == "MAT" && ConstructorRondas(banco: banco).candidatos(competencia: c, peldano: 1).contains { $0.pasos.count >= 3 }
            } ?? "MAT.POR.CALC"
            let modelo = RondaViewModel(servicio: servicio, tipo: .competencia(c))
            if modelo.fase == .teoria { modelo.empezarTrasTeoria() }
            let visibles = partes.count >= 3 ? Int(partes[2]) ?? 2 : 2
            while modelo.pasosVisibles < visibles && !modelo.ejemploListo { modelo.siguientePaso() }
            ronda = modelo
            return
        case "fallo":
            // Ítem de nivel examen fallado: distintivo y «Cómo se resuelve».
            guard let p = banco.plantillas.first(where: { $0.id.hasPrefix(partes.dropFirst().first ?? "MAT.POR.VAR") && $0.mecanica == .numerico }),
                  let item = try? MotorGeneradores.generar(MotorGeneradores.ajustada(p, dificultad: 4, peldano: 3), semilla: 7, recursos: banco.recursos) else { return }
            let modelo = RondaViewModel(servicio: servicio, tipo: .items([item.id]))
            modelo.rellenarParaPruebas(correcta: false)
            modelo.comprobar()
            ronda = modelo
            return
        case "variante":
            // Variante sin ayudas (05G): una actividad de J63 hecha hace 3 días deja pendiente su variante.
            let fuente = partes.dropFirst().first ?? "MAT.GEO.AREA.G02#3"
            let item = banco.item(id: fuente)
            try? servicio.repositorio.registrar(IntentoActividad(
                fecha: servicio.reloj.ahora.addingTimeInterval(-3 * 24 * 3600), fuente: fuente, version: 1,
                competencia: item?.competencia ?? "MAT.GEO.AREA", destreza: item?.destreza ?? "", patron: .modelo,
                primeraRespuesta: "", primerCorrecto: true, resultado: .dominio, duracion: 30))
            let modelo = RondaViewModel(servicio: servicio, tipo: .sesion(duracion: .cinco, foco: .matematicas))
            if modelo.fase == .teoria { modelo.empezarTrasTeoria() }
            ronda = modelo
            return
        case "sesionInicio":
            ronda = RondaViewModel(servicio: servicio, tipo: .sesion(duracion: .cinco, foco: .mixto))
            return
        case "sesion":
            // Sesión de 5 minutos con dos fallos (el resumen muestra el error detectado).
            let modelo = RondaViewModel(servicio: servicio, tipo: .sesion(duracion: .cinco, foco: .mixto))
            var i = 0
            while modelo.fase == .respondiendo || modelo.fase == .teoria, i < 40 {
                if modelo.fase == .teoria { modelo.empezarTrasTeoria(); continue }
                modelo.rellenarParaPruebas(correcta: i != 1 && i != 4)
                modelo.comprobar()
                modelo.continuar()
                i += 1
            }
            ronda = modelo
            return
        case "plan":
            let modelo = RondaViewModel(servicio: servicio, tipo: .diagnostico)
            var i = 0
            while modelo.fase == .respondiendo, i < 40 { modelo.rellenarParaPruebas(correcta: i % 3 != 1); modelo.comprobar(); modelo.continuar(); i += 1 }
            ronda = modelo
            return
        case "prueba":
            let modelo = RondaViewModel(servicio: servicio, tipo: .pruebaNivel(partes.dropFirst().first ?? "LEN.ORT.AGU"))
            jugarHastaElFinal(modelo, aciertaHasta: 4)
            ronda = modelo
            return
        default: break
        }
        if partes.first == "item", partes.count >= 2 {
            let modelo = RondaViewModel(servicio: servicio, tipo: .items([partes[1]]))
            let modo = partes.count >= 3 ? partes[2] : "antes"
            if modo == "estrategia", let item = modelo.itemActual, case .figuraArea(let f) = item.payload {
                // J63: estrategia elegida (paso de los cortes).
                let e = partes.count >= 4 ? Payload.FiguraArea.Estrategia(rawValue: partes[3]) : f.descomposiciones.first?.estrategia
                modelo.respuesta = .figura(Respuesta.RespuestaFigura(estrategia: e))
            } else if modo == "mitad", let item = modelo.itemActual, case .rayosX(let x) = item.payload {
                // Rayos X a mitad (05H): verbo y sujeto confirmados, en la capa de las funciones.
                modelo.respuesta = .rayosX(Respuesta.RespuestaRayosX(verbo: Set(x.verbo), sujeto: Set(x.sujeto), omitido: x.omitido,
                                                                    funciones: x.grupos.first.map { [$0.id: $0.funcion] } ?? [:], capa: x.capas >= 4 ? 4 : 2))
            } else if modo == "mitad", let item = modelo.itemActual, case .frecuencias(let f) = item.payload {
                // Datos vivos a mitad (05L): las fichas de las dos primeras categorías contadas y sus
                // frecuencias absolutas escritas; sus barras ya han crecido.
                let cats = Set(f.categorias.prefix(2).map(\.id))
                var r = Respuesta.RespuestaFrecuencias()
                for ficha in f.fichas where cats.contains(ficha.categoria) { r.asignaciones[ficha.id] = ficha.categoria }
                for c in f.celdasPorRellenar where c.columna == "absoluta" && c.categoria.map(cats.contains) == true { r.valores[c.id] = c.valor }
                modelo.respuesta = .frecuencias(r)
            } else if modo == "relleno" {
                // Respuesta correcta puesta pero sin comprobar.
                modelo.rellenarParaPruebas(correcta: true)
            } else if modo != "antes" {
                modelo.rellenarParaPruebas(correcta: modo == "correcto")
                modelo.comprobar()
            }
            ronda = modelo
        } else if partes.first == "resumen" {
            let modelo = RondaViewModel(servicio: servicio, tipo: .items(EntornoApp.itemsDemostracion(banco)))
            var i = 0
            while modelo.fase == .respondiendo {
                modelo.rellenarParaPruebas(correcta: i != 2)
                modelo.comprobar()
                modelo.continuar()
                i += 1
            }
            ronda = modelo
        }
    }
}

/// Lámina de los dos compañeros en sus 6 estados (capturas y documentación).
struct CatalogoPersonajes: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Espacio.l) {
                ForEach(Companero.allCases, id: \.self) { c in
                    Text(c.nombre).font(.exhibicion(.title3)).foregroundStyle(Paleta.textoPrincipal)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: Espacio.m) {
                        ForEach(EstadoPersonaje.allCases, id: \.self) { e in
                            VStack(spacing: Espacio.xs) {
                                VistaPersonaje(companero: c, estado: e, tamano: 80)
                                Text(e.rawValue).font(.footnote).foregroundStyle(Paleta.textoSecundario)
                            }
                        }
                    }
                }
            }
            .padding(Espacio.l)
        }
        .background(Paleta.fondo.ignoresSafeArea())
    }
}

/// Lámina de los 6 avatares del propietario con su etiqueta de VoiceOver.
struct CatalogoAvatares: View {
    var body: some View {
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: Espacio.l) {
                ForEach(Avatar.todos) { a in
                    VStack(spacing: Espacio.xs) {
                        VistaAvatar(avatar: a, tamano: 96)
                        Text("\(a.id) · \(a.nombre)").font(.caption).foregroundStyle(Paleta.textoSecundario).multilineTextAlignment(.center)
                    }
                }
            }
            .padding(Espacio.l)
        }
        .background(Paleta.fondo.ignoresSafeArea())
    }
}
#endif
