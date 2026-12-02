import XCTest

final class TransferenciaA1UITests: CasoUI {
    @MainActor
    func testTribunalGratisPuedeResolverEnPapelYAutocorregir() {
        let app = lanzar(["-gratis"])
        app.tabBars.buttons["Tribunal"].firstMatch.tap()
        let abrir = app.buttons["abrirTransferenciaDesdeTribunal"]
        hacerVisible(abrir, en: app)
        abrir.tap()

        let reto = app.buttons["transferencia_TR.MAT.FRACCIONES"]
        hacerVisible(reto, en: app)
        reto.tap()
        XCTAssertTrue(app.staticTexts["transferenciaEnunciado"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.staticTexts["transferenciaSolucion"].exists)
        XCTAssertFalse(app.buttons["transferenciaCriterio_0"].exists)
        XCTAssertFalse(app.textViews["transferenciaBorrador"].exists)

        let revelar = app.buttons["transferenciaRevelar"]
        hacerVisible(revelar, en: app)
        revelar.tap()
        XCTAssertTrue(app.staticTexts["transferenciaSolucion"].waitForExistence(timeout: 10))
        let criterio = app.buttons["transferenciaCriterio_0"]
        hacerVisible(criterio, en: app)
        criterio.tap()
        XCTAssertEqual(criterio.value as? String, "Marcado")
        criterio.tap()
        XCTAssertEqual(criterio.value as? String, "Sin marcar")
        let regresar = app.buttons["transferenciaTerminar"]
        hacerVisible(regresar, en: app)
        regresar.tap()
        XCTAssertTrue(reto.waitForExistence(timeout: 10))
    }

    @MainActor
    func testResumenAbreDirectamenteLaCompetenciaPracticada() {
        let app = lanzar(["-rondaItems", "LEN.ORT.AGU.0010"])
        app.buttons["botonEmpezarRonda"].tap()
        jugarHastaElFinal(app)
        let abrir = app.buttons["abrirTransferenciaDesdeRonda"]
        hacerVisible(abrir, en: app)
        abrir.tap()
        let pregunta = app.staticTexts["transferenciaEnunciado"]
        XCTAssertTrue(pregunta.waitForExistence(timeout: 10))
        XCTAssertTrue(pregunta.label.contains("almacen"))
        XCTAssertFalse(app.staticTexts["transferenciaSolucion"].exists)
        let escribir = app.buttons["transferenciaEscribir"]
        hacerVisible(escribir, en: app)
        escribir.tap()
        XCTAssertTrue(app.textViews["transferenciaBorrador"].waitForExistence(timeout: 5))
    }

    @MainActor
    private func hacerVisible(_ elemento: XCUIElement, en app: XCUIApplication) {
        XCTAssertTrue(elemento.waitForExistence(timeout: 10))
        for _ in 0..<6 where !elemento.isHittable { app.scrollViews.firstMatch.swipeUp(velocity: .slow) }
        XCTAssertTrue(elemento.isHittable)
    }
}
