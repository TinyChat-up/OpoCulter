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
        // Sin productos, la tienda de StoreKit mostraría un error técnico: la pantalla pone su propio aviso.
        XCTAssertTrue(app.descendants(matching: .any)["avisoSinTienda"].waitForExistence(timeout: 20), "Sin conexión, la pantalla Premium avisa con claridad")
        XCTAssertTrue(app.staticTexts["Ahora no se puede conectar con el App Store"].exists)
        XCTAssertTrue(app.buttons["botonReintentarTienda"].exists)
        XCTAssertFalse(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "SKInternalErrorDomain")).firstMatch.exists, "Sin códigos de error técnicos")
        XCTAssertTrue(app.staticTexts["Educulter Premium"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["botonRestaurarCompras"].exists && app.descendants(matching: .any)["enlacePrivacidad"].exists)
        try await Task.sleep(for: .seconds(2))
        capturar(app, "premium-sin-conexion")
    }

    /// Capturas del cierre de la fase (§8) con texto AX5 en Inicio.
    @MainActor
    func testCapturaInicioAX5() throws {
        let app = lanzar(["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL", "-progresoDemo"])
        RunLoop.current.run(until: Date().addingTimeInterval(2))
        capturar(app, "inicio-ax5")
    }
}
