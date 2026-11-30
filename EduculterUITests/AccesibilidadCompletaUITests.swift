import XCTest

/// Auditoría completa de accesibilidad (fase 07 §2): todas las pantallas a las que se llega desde
/// Inicio, los 9 patrones de juego con todas sus mecánicas, el Tribunal, Premium, Ajustes y Progreso,
/// y los flujos principales con el tamaño de texto más grande (AX5). Usa las mismas reglas que
/// `AccesibilidadUITests` (pasada arriba y, si se desplaza, otra abajo).
final class AccesibilidadCompletaUITests: CasoUI {
    override func setUpWithError() throws {
        // Se recogen todos los problemas de cada pantalla, no solo el primero.
        continueAfterFailure = true
    }

    /// Escena fija sin un elemento concreto que esperar: espera a que la pantalla tenga contenido.
    @MainActor
    func escena(_ escena: String, extra: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-enMemoria", "-semilla", "42", "-avatar", "0", "-sinAvisoRecordatorio", "-progresoDemo", "-captura", escena] + extra
        app.launch()
        XCTAssertTrue(app.staticTexts.firstMatch.waitForExistence(timeout: 60), "\(escena): sin contenido")
        // Que terminen la presentación y las animaciones de entrada antes de medir el contraste.
        RunLoop.current.run(until: Date().addingTimeInterval(5))
        return app
    }

    /// Los 9 patrones de juego (marcar, evidencia, modelo, construir, ordenar, clasificar, emparejar,
    /// rasgos y recuerdo), una escena por mecánica.
    static let patrones: [(patron: String, escena: String)] = [
        ("marcar · marcarTexto", "item:LEN.ORT.AGU.0003:antes"),
        ("marcar · elección", "item:LEN.LEX.SIN.0003:antes"),
        ("marcar · Rayos X", "item:LEN.SIN.SUJPRED.G01#1:antes"),
        ("marcar · editor", "item:LEN.ORT.DIA.G02#1:antes"),
        ("marcar · segmentar", "item:LEN.FOR.ESTR.G01#1:antes"),
        ("evidencia", "item:LEN.COM.INFER.0004:antes"),
        ("modelo · numérico", "item:MAT.POR.CALC.G01#1:antes"),
        ("modelo · barras de fracción", "item:MAT.NUM.FRAREP.0001:antes"),
        ("modelo · figura de área", "item:MAT.GEO.AREA.G01#1:antes"),
        ("construir", "item:LEN.LEX.SIN.0007:antes"),
        ("ordenar", "item:LEN.LEX.DICC.0001:antes"),
        ("clasificar", "item:LEN.LEX.SIN.0004:antes"),
        ("clasificar · verdadero o falso", "item:LEN.LEX.POLI.0003:antes"),
        ("emparejar", "item:LEN.LEX.SIN.0001:antes"),
        ("rasgos (ruedas)", "item:MAT.UNI.TIEM.G02#1:antes"),
        ("recuerdo", "item:LEN.COM.TEMA.G03#1:antes"),
        ("corrección: fallo", "item:LEN.LEX.SIN.0003:fallo"),
        ("corrección: acierto", "item:MAT.POR.CALC.G01#1:correcto"),
    ]

    @MainActor
    func testNuevePatronesDeJuego() throws {
        for (patron, escena) in Self.patrones {
            try auditarPantalla(self.escena(escena), patron)
        }
    }

    @MainActor
    func testPantallasSecundarias() throws {
        for escena in ["progreso", "ajustes", "perfil", "rescate", "supervivencia", "teoria:LEN.ORT.AGU.T01", "resumen", "finPartida", "bienvenida"] {
            try auditarPantalla(self.escena(escena), escena)
        }
        // Ajustes > Privacidad y anuncios.
        let app = self.escena("ajustes")
        let privacidad = app.buttons["Privacidad y anuncios"].firstMatch
        var vueltas = 0
        while !privacidad.isHittable && vueltas < 8 { app.swipeUp(velocity: .slow); vueltas += 1 }
        privacidad.tap()
        XCTAssertTrue(app.staticTexts["Privacidad y anuncios"].waitForExistence(timeout: 10))
        RunLoop.current.run(until: Date().addingTimeInterval(1.5))
        try auditarPantalla(app, "Privacidad y anuncios")
    }

    @MainActor
    func testTribunalYSimulacros() throws {
        for escena in ["tribunal", "sala", "resultadoExamen", "informeExamen", "escrito", "correccionEscrito", "informeEscrito"] {
            try auditarPantalla(self.escena(escena), escena)
        }
    }

    /// La vista previa del PDF, aparte: PDFKit expone muchos elementos y el auditor tarda más.
    @MainActor
    func testVistaPreviaPDF() throws {
        try auditarPantalla(escena("pdf"), "pdf")
    }

    /// Texto AX5: los flujos principales sin texto recortado ni solapado.
    @MainActor
    func testTextoAX5() throws {
        let ax5 = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        let app = lanzar(ax5)
        try auditarPantalla(app, "AX5 · Inicio")
        for (pestana, id) in [("Camino", "pantallaCamino"), ("Tribunal", "pantallaTribunal"), ("Progreso", "pantallaProgreso")] {
            app.tabBars.buttons[pestana].firstMatch.tap()
            XCTAssertTrue(app.descendants(matching: .any)[id].waitForExistence(timeout: 15))
            try auditarPantalla(app, "AX5 · \(pestana)")
        }
        for escena in ["item:LEN.LEX.SIN.0003:antes", "item:MAT.POR.CALC.G01#1:antes", "item:LEN.LEX.SIN.0004:antes", "item:MAT.EST.FREC.G01#1:antes",
                       "item:LEN.LEX.SIN.0003:fallo", "teoria:LEN.ORT.AGU.T01", "ajustes"] {
            try auditarPantalla(self.escena(escena, extra: ax5), "AX5 · \(escena)")
        }
    }

    /// Modo oscuro: contraste de las pantallas principales y de varios patrones.
    @MainActor
    func testModoOscuro() throws {
        let app = lanzar(["-modoOscuro"])
        try auditarPantalla(app, "Oscuro · Inicio")
        for (pestana, id) in [("Camino", "pantallaCamino"), ("Tribunal", "pantallaTribunal"), ("Progreso", "pantallaProgreso")] {
            app.tabBars.buttons[pestana].firstMatch.tap()
            XCTAssertTrue(app.descendants(matching: .any)[id].waitForExistence(timeout: 15))
            try auditarPantalla(app, "Oscuro · \(pestana)")
        }
        for escena in ["item:LEN.LEX.SIN.0003:antes", "item:MAT.NUM.FRAREP.0001:antes", "item:MAT.GEO.AREA.G01#1:antes", "item:LEN.SIN.SUJPRED.G01#1:antes",
                       "item:MAT.EST.FREC.G01#1:mitad", "item:LEN.LEX.SIN.0003:fallo", "item:MAT.POR.CALC.G01#1:correcto", "ajustes", "teoria:LEN.ORT.AGU.T01", "informeExamen"] {
            try auditarPantalla(self.escena(escena, extra: ["-modoOscuro"]), "Oscuro · \(escena)")
        }
    }
}
