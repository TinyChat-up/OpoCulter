import XCTest

/// Rendimiento del piloto 05B en el simulador: arranque en frío y fluidez (tirones de fotogramas)
/// al manipular `fraccionBarras` y `colocarTilde`. Los valores se leen del resultado del test
/// (`xcresulttool`) y se documentan en TESTING.md §9.
final class RendimientoUITests: XCTestCase {
    private var opciones: XCTMeasureOptions {
        let o = XCTMeasureOptions()
        o.iterationCount = 5
        return o
    }

    @MainActor
    func testArranqueEnFrio() throws {
        measure(metrics: [XCTApplicationLaunchMetric(waitUntilResponsive: true)], options: opciones) {
            let app = XCUIApplication()
            app.launchArguments = ["-enMemoria", "-avatar", "0", "-politicaRelease"]
            app.launch()
        }
    }

    /// Elementos cuyo identificador empieza por `prefijo`, ordenados de izquierda a derecha por su
    /// posición en pantalla (no por índice fijo: con texto grande en el dispositivo cambia el reparto).
    @MainActor
    private func ordenados(_ app: XCUIApplication, _ prefijo: String) -> [XCUIElement] {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", prefijo)).allElementsBoundByIndex
            .filter { $0.exists && $0.isHittable }
            .sorted { ($0.frame.minY, $0.frame.minX) < ($1.frame.minY, $1.frame.minX) }
    }

    @MainActor
    @available(iOS 26.0, *)
    func testFluidezFraccionBarras() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-enMemoria", "-avatar", "0", "-captura", "item:MAT.NUM.FRAEQ.0003:antes"]
        app.launch()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'celda_'")).firstMatch.waitForExistence(timeout: 30))
        let celdas = ordenados(app, "celda_")
        XCTAssertGreaterThanOrEqual(celdas.count, 2)
        measure(metrics: [XCTHitchMetric(application: app), XCTCPUMetric(application: app), XCTClockMetric()], options: opciones) {
            // Colorear y descolorear todas las celdas (cada toque anima la celda).
            for c in celdas { c.tap() }
            for c in celdas { c.tap() }
        }
    }

    @MainActor
    @available(iOS 26.0, *)
    func testFluidezDividirBarra() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-enMemoria", "-avatar", "0", "-captura", "item:MAT.NUM.FRAREP.0003:antes"]
        app.launch()
        XCTAssertTrue(app.buttons["botonMasPartes"].waitForExistence(timeout: 30))
        measure(metrics: [XCTHitchMetric(application: app), XCTCPUMetric(application: app), XCTClockMetric()], options: opciones) {
            // La barra se redibuja en vivo de 2 a 12 partes y vuelve.
            for _ in 0..<10 { app.buttons["botonMasPartes"].tap() }
            for _ in 0..<10 { app.buttons["botonMenosPartes"].tap() }
        }
    }

    @MainActor
    @available(iOS 26.0, *)
    func testFluidezColocarTilde() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-enMemoria", "-avatar", "0", "-captura", "item:LEN.ORT.AGU.0017:antes"]
        app.launch()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'letra_'")).firstMatch.waitForExistence(timeout: 30))
        let vocales = ordenados(app, "letra_")
        XCTAssertGreaterThanOrEqual(vocales.count, 2)
        measure(metrics: [XCTHitchMetric(application: app), XCTCPUMetric(application: app), XCTClockMetric()], options: opciones) {
            // La tilde cae en cada vocal (de izquierda a derecha) y se quita.
            for v in vocales { v.tap() }
            vocales[min(1, vocales.count - 1)].tap()
            app.buttons["botonSinTilde"].tap()
        }
    }
}

/// Interacción sobre una app ya lanzada (sin relanzarla), para medir con Instruments
/// («Animation Hitches» adjunto al proceso). Solo se ejecuta con `TEST_RUNNER_INSTRUMENTS=1`.
final class InteraccionInstrumentsUITests: XCTestCase {
    @MainActor
    func testInteraccionParaInstruments() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["INSTRUMENTS"] == "1", "Solo para medir con xctrace")
        let app = XCUIApplication()
        app.activate()
        if app.buttons["botonMasPartes"].waitForExistence(timeout: 10) {
            for _ in 0..<3 {
                for _ in 0..<10 { app.buttons["botonMasPartes"].tap() }
                for _ in 0..<10 { app.buttons["botonMenosPartes"].tap() }
            }
        } else if app.buttons["celda_0"].waitForExistence(timeout: 5) {
            for _ in 0..<3 {
                for i in 0..<12 { app.buttons["celda_\(i)"].tap() }
                for i in 0..<12 { app.buttons["celda_\(i)"].tap() }
            }
        } else {
            XCTAssertTrue(app.buttons["letra_3"].waitForExistence(timeout: 5))
            for _ in 0..<4 {
                for i in [1, 3, 5, 7, 3, 3] { app.buttons["letra_\(i)"].tap() }
            }
        }
    }

    // MARK: Fase 07 §3: ronda completa, Tribunal y reposo (memoria, CPU y tiempo)

    /// Una ronda entera de la sesión diaria, con el botón de pruebas (Debug).
    @MainActor
    func testRondaCompleta() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-enMemoria", "-semilla", "42", "-avatar", "0", "-sinAvisoRecordatorio", "-ayudasDePrueba"]
        app.launch()
        XCTAssertTrue(app.buttons["botonEmpezarRonda"].waitForExistence(timeout: 60))
        let o = XCTMeasureOptions()
        o.iterationCount = 1
        measure(metrics: [XCTMemoryMetric(application: app), XCTCPUMetric(application: app), XCTClockMetric()], options: o) {
            app.buttons["botonEmpezarRonda"].tap()
            if app.buttons["botonEmpezarTrasTeoria"].waitForExistence(timeout: 5) { app.buttons["botonEmpezarTrasTeoria"].tap() }
            var vueltas = 0
            while !app.descendants(matching: .any)["resumenRonda"].exists && !app.descendants(matching: .any)["pantallaPlan"].exists && vueltas < 40 {
                guard app.buttons["botonRellenarDebug"].waitForExistence(timeout: 10) else { break }
                app.buttons["botonRellenarDebug"].tap()
                if app.buttons["botonComprobar"].exists && app.buttons["botonComprobar"].isEnabled { app.buttons["botonComprobar"].tap() }
                if app.buttons["botonContinuar"].waitForExistence(timeout: 5) { app.buttons["botonContinuar"].tap() }
                vueltas += 1
            }
        }
    }

    /// Tribunal: abrir la pestaña y la sala de un examen oficial.
    @MainActor
    func testTribunal() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-enMemoria", "-semilla", "42", "-avatar", "0", "-sinAvisoRecordatorio"]
        app.launch()
        XCTAssertTrue(app.buttons["botonEmpezarRonda"].waitForExistence(timeout: 60))
        let o = XCTMeasureOptions()
        o.iterationCount = 1
        measure(metrics: [XCTMemoryMetric(application: app), XCTCPUMetric(application: app), XCTClockMetric()], options: o) {
            app.tabBars.buttons["Tribunal"].firstMatch.tap()
            XCTAssertTrue(app.descendants(matching: .any)["pantallaTribunal"].waitForExistence(timeout: 15))
            let tarjeta = app.descendants(matching: .any)["tarjetaPrincipal"]
            if tarjeta.waitForExistence(timeout: 10) { tarjeta.tap() }
            RunLoop.current.run(until: Date().addingTimeInterval(3))
        }
    }

    /// En reposo (Inicio a la vista, sin tocar nada) la app no gasta CPU de forma sostenida.
    @MainActor
    func testReposo() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-enMemoria", "-semilla", "42", "-avatar", "0", "-sinAvisoRecordatorio"]
        app.launch()
        XCTAssertTrue(app.buttons["botonEmpezarRonda"].waitForExistence(timeout: 60))
        RunLoop.current.run(until: Date().addingTimeInterval(5))
        let o = XCTMeasureOptions()
        o.iterationCount = 3
        measure(metrics: [XCTCPUMetric(application: app), XCTMemoryMetric(application: app)], options: o) {
            RunLoop.current.run(until: Date().addingTimeInterval(10))
        }
    }
}
