import StoreKit
import StoreKitTest
import XCTest

/// Fase 07: sin conexión (§1.4) y capturas del cierre (§8).
final class Fase07UITests: CasoUI {
    static let raiz = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()

    /// Guarda una captura en el resultado del test (se exporta con `xcresulttool export attachments`).
    @MainActor
    func capturar(_ app: XCUIApplication, _ nombre: String) {
        let a = XCTAttachment(screenshot: app.screenshot())
        a.name = nombre
        a.lifetime = .keepAlways
        add(a)
    }

    /// Premium sin conexión: StoreKit no carga los productos (error de red simulado). La pantalla no se
    /// queda en blanco: cabecera, qué incluye, el aviso de que no se han podido cargar los precios y
    /// Restaurar con los enlaces legales.
    @MainActor
    func testPremiumSinConexion() async throws {
        let sesion = try SKTestSession(contentsOf: Self.raiz.appending(path: "Educulter.storekit"))
        sesion.resetToDefaultState()
        sesion.clearTransactions()
        sesion.disableDialogs = true
        try await sesion.setSimulatedError(.generic(.networkError(URLError(.notConnectedToInternet))), forAPI: .loadProducts)
        defer { Task { try? await sesion.setSimulatedError(nil, forAPI: .loadProducts) } }
        let app = lanzar(["-gratis"])
        app.tabBars.buttons["Progreso"].firstMatch.tap()
        XCTAssertTrue(app.buttons["botonAjustes"].waitForExistence(timeout: 15))
        app.buttons["botonAjustes"].tap()
        let premium = app.buttons["Premium"].firstMatch
        XCTAssertTrue(premium.waitForExistence(timeout: 10))
        premium.tap()
        XCTAssertTrue(app.descendants(matching: .any)["pantallaPremium"].waitForExistence(timeout: 15))
        // El precio no está disponible; no se presenta un precio estático ni un botón de compra.
        XCTAssertTrue(app.descendants(matching: .any)["avisoSinTienda"].waitForExistence(timeout: 20), "Sin conexión, la pantalla Premium avisa con claridad")
        XCTAssertTrue(app.staticTexts["Ahora no se puede conectar con el App Store"].exists)
        XCTAssertTrue(app.buttons["botonReintentarTienda"].exists)
        XCTAssertFalse(app.buttons["botonComprarPremium"].exists)
        XCTAssertFalse(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "SKInternalErrorDomain")).firstMatch.exists, "Sin códigos de error técnicos")
        XCTAssertTrue(app.staticTexts["Educulter Premium"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["botonRestaurarCompras"].exists && app.descendants(matching: .any)["enlacePrivacidad"].exists)
        try await Task.sleep(for: .seconds(2))
        capturar(app, "premium-sin-conexion")
    }

    /// Recorre el botón de compra real contra StoreKitTest; no usa `-premium` ni `-gratis`.
    @MainActor
    func testCompraUnicaDesdePremiumDesbloqueaTribunal() async throws {
        let sesion = try SKTestSession(contentsOf: Self.raiz.appending(path: "Educulter.storekit"))
        sesion.resetToDefaultState()
        sesion.clearTransactions()
        sesion.disableDialogs = true
        defer { sesion.clearTransactions() }
        let app = lanzar()
        let tribunal = app.tabBars.buttons["Tribunal"].firstMatch
        tribunal.tap()
        let simulacro = app.buttons["simulacro_SIM.OR.01"]
        XCTAssertTrue(simulacro.waitForExistence(timeout: 10))
        for _ in 0..<6 where !simulacro.isHittable { app.scrollViews.firstMatch.swipeUp(velocity: .slow) }
        XCTAssertTrue(simulacro.label.contains("Premium"))
        simulacro.tap()
        let verPremium = app.buttons["botonVerPremium"]
        XCTAssertTrue(verPremium.waitForExistence(timeout: 10))
        verPremium.tap()
        let comprar = app.buttons["botonComprarPremium"]
        XCTAssertTrue(comprar.waitForExistence(timeout: 15))
        XCTAssertTrue(comprar.label.hasPrefix("Desbloquear por "))
        XCTAssertTrue(app.descendants(matching: .any)["condicionesPremium"].label.contains("Un solo pago"))
        for _ in 0..<4 where !comprar.isHittable { app.scrollViews.firstMatch.swipeUp(velocity: .slow) }
        comprar.tap()
        XCTAssertTrue(app.descendants(matching: .any)["textoYaPremium"].waitForExistence(timeout: 20))
        XCTAssertFalse(comprar.exists)
        let ids = sesion.allTransactions().map(\.productIdentifier)
        XCTAssertEqual(ids, ["com.educulter.app.premium.permanente"])
        let volver = app.buttons["botonVolverAlTribunal"]
        for _ in 0..<4 where !volver.isHittable { app.scrollViews.firstMatch.swipeUp(velocity: .slow) }
        volver.tap()
        XCTAssertTrue(simulacro.waitForExistence(timeout: 10))
        XCTAssertFalse(simulacro.label.contains("Premium"))
        for _ in 0..<6 where !simulacro.isHittable { app.scrollViews.firstMatch.swipeUp(velocity: .slow) }
        simulacro.tap()
        XCTAssertTrue(app.buttons["botonHacerApp"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.descendants(matching: .any)["hojaBloqueoPremium"].exists)
    }

    /// Capturas del cierre de la fase (§8) con texto AX5 en Inicio.
    @MainActor
    func testCapturaInicioAX5() throws {
        let app = lanzar(["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL", "-progresoDemo"])
        RunLoop.current.run(until: Date().addingTimeInterval(2))
        capturar(app, "inicio-ax5")
    }
}
