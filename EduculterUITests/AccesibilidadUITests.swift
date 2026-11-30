import StoreKitTest
import XCTest

/// Pasada corta de accesibilidad (D-141, anexo a la 05K): `performAccessibilityAudit()` en Inicio,
/// Camino, la sesión diaria (su primera ronda), una ronda suelta, Tribunal y las pantallas nuevas de
/// la 05K. La auditoría completa es de la fase 07.
final class AccesibilidadUITests: CasoUI {
    override func setUpWithError() throws {
        // Se recogen todos los problemas de cada pantalla, no solo el primero.
        continueAfterFailure = true
    }

    @MainActor
    func testInicioCaminoYTribunal() throws {
        let app = lanzar()
        try auditarPantalla(app, "Inicio")
        app.tabBars.buttons["Camino"].firstMatch.tap()
        XCTAssertTrue(app.descendants(matching: .any)["pantallaCamino"].waitForExistence(timeout: 15))
        try auditarPantalla(app, "Camino")
        app.tabBars.buttons["Tribunal"].firstMatch.tap()
        XCTAssertTrue(app.descendants(matching: .any)["tarjetaPrincipal"].waitForExistence(timeout: 15))
        try auditarPantalla(app, "Tribunal")
    }

    @MainActor
    func testSesionDiaria() throws {
        let app = lanzar()
        app.buttons["botonEmpezarRonda"].tap()
        if app.buttons["botonEmpezarTrasTeoria"].waitForExistence(timeout: 5) { app.buttons["botonEmpezarTrasTeoria"].tap() }
        XCTAssertTrue(app.buttons["botonRellenarDebug"].waitForExistence(timeout: 15))
        try auditarPantalla(app, "Sesión diaria")
    }

    @MainActor
    func testRonda() throws {
        try auditarPantalla(escena("item:LEN.ORT.AGU.0010:antes", espera: "mecanica_colocarTilde"), "Ronda")
    }

    @MainActor
    func testPantallasFase05K() throws {
        for (escena, id) in [("item:MAT.GEO.VOL.G01#3:relleno", "figuraVolumen"), ("item:MAT.GEO.VOL.G04#2:antes", "figuraVolumen"),
                             ("item:MAT.PRO.SUCESOS.G01@d4#1:antes", "mecanica_marcarTexto"),
                             ("item:LEN.CLA.VAR.G01#1:antes", "mecanica_clasificar"),
                             ("item:LEN.LEX.DICC.G01@d5#2:antes", "mecanica_ordenar")] {
            try auditarPantalla(self.escena(escena, espera: id), escena)
        }
    }

    /// Fase 05L: «Datos vivos» (recuento con fichas, tabla del perfil del examen y sectores) y las
    /// medidas centrales (media desde una tabla y moda).
    @MainActor
    func testPantallasFase05L() throws {
        for (escena, id) in [("item:MAT.EST.FREC.G01#1:antes", "graficoFrecuencias"), ("item:MAT.EST.FREC.G03#2:relleno", "tablaFrecuencias"),
                             ("item:MAT.EST.FREC.G06#4:antes", "graficoFrecuencias"),
                             ("item:MAT.EST.CENTRAL.G05#1:antes", "mecanica_numerico"), ("item:MAT.EST.CENTRAL.G03#2:antes", "mecanica_eleccion")] {
            try auditarPantalla(self.escena(escena, espera: id), escena)
        }
    }

    /// Fase 06: la hoja de bloqueo del Tribunal y la pantalla Premium (usuario gratis), con la tienda
    /// de pruebas `Educulter.storekit` (sin ella, StoreKit muestra su propio aviso de «no disponible»).
    @MainActor
    func testHojaBloqueoYPantallaPremium() throws {
        let sesion = try SKTestSession(contentsOf: URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appending(path: "Educulter.storekit"))
        sesion.resetToDefaultState()
        sesion.clearTransactions()
        sesion.disableDialogs = true
        let app = lanzar(["-gratis"])
        app.tabBars.buttons["Tribunal"].firstMatch.tap()
        let simulacro = app.buttons["simulacro_SIM.OR.01"]
        XCTAssertTrue(simulacro.waitForExistence(timeout: 15))
        var vueltas = 0
        while !simulacro.isHittable && vueltas < 6 { app.scrollViews.firstMatch.swipeUp(velocity: .slow); vueltas += 1 }
        simulacro.tap()
        XCTAssertTrue(app.descendants(matching: .any)["hojaBloqueoPremium"].waitForExistence(timeout: 10))
        RunLoop.current.run(until: Date().addingTimeInterval(1.5))
        try auditarVistaCompleta(app, "Hoja de bloqueo")
        app.buttons["botonVerPremium"].tap()
        XCTAssertTrue(app.buttons["botonRestaurarCompras"].waitForExistence(timeout: 15))
        // Que termine de cargar la tienda (o su aviso) antes de auditar.
        RunLoop.current.run(until: Date().addingTimeInterval(4))
        try auditarVistaCompleta(app, "Pantalla Premium")
    }
}

/// Ayudas de la auditoría de accesibilidad (compartidas con `AccesibilidadCompletaUITests`).
extension CasoUI {
    /// Lanza una escena fija (`-captura`) y espera a que aparezca el elemento.
    @MainActor
    func escena(_ escena: String, espera id: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-enMemoria", "-semilla", "42", "-avatar", "0", "-sinAvisoRecordatorio", "-captura", escena]
        app.launch()
        XCTAssertTrue(app.descendants(matching: .any)[id].waitForExistence(timeout: 60), "\(escena): falta \(id)")
        return app
    }

    /// Borde superior de lo que tapa el contenido por abajo: la barra de pestañas flotante o la barra
    /// de acciones de la ronda (Pista, Comprobar).
    @MainActor
    func bordeInferior(_ app: XCUIApplication) -> CGFloat {
        var y = app.frame.maxY
        if app.tabBars.firstMatch.exists { y = min(y, app.tabBars.firstMatch.frame.minY) }
        for id in ["botonComprobar", "botonContinuar"] where app.buttons[id].exists { y = min(y, app.buttons[id].frame.minY - 16) }
        // La hoja de corrección tapa lo de debajo (con texto AX5 llega a media pantalla): ese texto se
        // mide contra la hoja, no contra su fondo (fase 07).
        let hoja = app.descendants(matching: .any)["hojaFeedback"]
        if hoja.exists { y = min(y, hoja.frame.minY) }
        // Difuminado del borde inferior del desplazamiento (iOS 26) sobre el indicador de inicio: unos 90 pt.
        y = min(y, app.frame.maxY - 90)
        return y
    }

    /// Audita la pantalla arriba del todo y, si se desplaza, otra vez abajo: lo que en una pasada queda
    /// bajo la barra inferior (material translúcido, D-141) se audita en la otra.
    @MainActor
    func auditarPantalla(_ app: XCUIApplication, _ pantalla: String) throws {
        try auditarVistaCompleta(app, pantalla)
        let scroll = app.scrollViews.firstMatch
        if scroll.exists {
            scroll.swipeUp(velocity: .slow)
            // Que termine la inercia del desplazamiento antes de auditar (si no, mide texto en movimiento).
            RunLoop.current.run(until: Date().addingTimeInterval(4))
            try auditarVistaCompleta(app, pantalla + " (desplazada)", desplazada: true)
        }
    }

    @MainActor
    func auditarVistaCompleta(_ app: XCUIApplication, _ pantalla: String, desplazada: Bool = false) throws {
        let borde = bordeInferior(app)
        // Desplazada, lo de arriba queda bajo la barra de estado y su difuminado (unos 110 pt): se
        // auditó entero en la primera pasada. En la ronda, la barra superior (Salir, progreso y
        // marcadores) es más alta: su borde inferior y el difuminado del borde del desplazamiento
        // (unos 44 pt, 05L) mandan.
        let salir = app.buttons["botonSalir"]
        // Barra de navegación del sistema (fase 07): lo que queda debajo de ella (también en pantallas que
        // se abren ya desplazadas, como el informe) se mide contra su cristal; desplazada, también su
        // difuminado (44 pt).
        let barra = app.navigationBars.firstMatch
        let marcoBarra = barra.exists ? barra.frame : .zero
        let techo: CGFloat = desplazada
            ? max(110, salir.exists ? salir.frame.maxY + 44 : 0, marcoBarra.maxY + 44)
            : marcoBarra.maxY
        // Si el auditor se queda sin tiempo (error -56 de XCTest, no un hallazgo), se repite una vez.
        let filtro: (XCUIAccessibilityAuditIssue) throws -> Bool = { problema in
            // Los avisos sobre elementos del sistema sin identificador propio (barra de estado) no son de la app.
            if let e = problema.element, e.elementType == .statusBar || e.identifier.hasPrefix("StatusBar") { return true }
            // Contraste de un texto tapado a medias por la barra inferior: se mide contra el material, no
            // contra el fondo; ese texto se audita entero en la otra pasada.
            if problema.auditType == .contrast, let e = problema.element, e.frame.maxY > borde || e.frame.minY < techo { return true }
            // Controles de la barra de navegación del sistema («Cerrar», el título): los dibuja UIKit con su
            // cristal; su texto no crece con Dynamic Type a propósito (el sistema ofrece el visor de
            // contenido grande al mantener pulsado) y su contraste se mide contra el cristal (fase 07).
            if [.dynamicType, .textClipped, .contrast].contains(problema.auditType), let e = problema.element,
               marcoBarra.contains(CGPoint(x: e.frame.midX, y: e.frame.midY)) { return true }
            // Desplazada, el auditor no identifica algunos nodos de arriba (los 7 días de la semana de Inicio).
            if problema.auditType == .contrast, desplazada, problema.element == nil { return true }
            // Sin elemento al que atribuirlo (fase 07): texto que el auditor ve en la imagen y que no es de
            // ningún elemento de la app (la hora de la barra de estado, lo que queda detrás de una hoja).
            // No se puede corregir desde el código: se anota aparte («SIN ELEMENTO») para el informe.
            if [.contrast, .elementDetection].contains(problema.auditType), problema.element == nil {
                XCTContext.runActivity(named: "SIN ELEMENTO \(pantalla): \(problema.compactDescription)") { _ in }
                return true
            }
            // Fase 06: los botones de los planes (nombre y subtítulo con el precio) los dibuja
            // `SubscriptionStoreView` (StoreKit) con su propia tipografía y su tamaño; la app no puede cambiarlos.
            if [.dynamicType, .textClipped].contains(problema.auditType), let e = problema.element,
               ["Premium mensual", "Premium anual"].contains(e.label) || e.label.range(of: #"^\d+\s\w+ gratis y luego .+ al (mes|año)$"#, options: .regularExpression) != nil {
                return true
            }
            let e = problema.element
            XCTContext.runActivity(named: "PROBLEMA \(pantalla): \(problema.compactDescription) · tipo \(e?.elementType.rawValue ?? 0) · id «\(e?.identifier ?? "")» · etiqueta «\(e?.label ?? "")» · \(e?.frame ?? .zero)") { _ in }
            return false
        }
        do {
            try app.performAccessibilityAudit(for: .all, filtro)
        } catch let e as NSError where e.code == -56 {
            RunLoop.current.run(until: Date().addingTimeInterval(2))
            try app.performAccessibilityAudit(for: .all, filtro)
        }
    }
}
