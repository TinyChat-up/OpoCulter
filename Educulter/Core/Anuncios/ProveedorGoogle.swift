import AppTrackingTransparency
import Foundation
import GoogleMobileAds
import UIKit
import UserMessagingPlatform

/// Google Mobile Ads (solo intersticiales) y User Messaging Platform (fase 06 §2.1). Es el único
/// archivo que importa los SDK de Google.
@MainActor
final class ProveedorGoogle: NSObject, ProveedorAnuncios {
    private var anuncio: InterstitialAd?
    private var anuncioEnPantalla: InterstitialAd?
    private var fechaDeCarga: Date?
    private var revisionPrivacidad = 0
    private var cargando = false
    private var iniciado = false
    private var alCerrar: (@MainActor (Bool) -> Void)?

    var cargado: Bool {
        anuncio != nil && fechaDeCarga.map { Date().timeIntervalSince($0) < 3600 } == true
    }
    var puedePedirAnuncios: Bool { ConsentInformation.shared.canRequestAds }
    var opcionesPrivacidadRequeridas: Bool { ConsentInformation.shared.privacyOptionsRequirementStatus == .required }

    func actualizarConsentimiento(eee: Bool) async -> Bool {
        let parametros = RequestParameters()
        #if DEBUG
        if eee {
            let depuracion = DebugSettings()
            depuracion.geography = .EEA
            parametros.debugSettings = depuracion
        }
        #endif
        do {
            try await ConsentInformation.shared.requestConsentInfoUpdate(with: parametros)
            if ConsentInformation.shared.consentStatus == .required {
                let formulario = try await ConsentForm.load()
                // Hoy cancela la tarea al navegar, incluso mientras se descarga el formulario.
                guard !Task.isCancelled, let controlador = Self.controladorSuperior() else { return false }
                try await formulario.present(from: controlador)
            }
        } catch {
            // Sin respuesta de UMP, `canRequestAds` decide (falso si nunca se ha obtenido).
            return !Task.isCancelled
        }
        return !Task.isCancelled
    }

    func pedirPermisoSeguimiento() async {
        guard !Task.isCancelled, ATTrackingManager.trackingAuthorizationStatus == .notDetermined else { return }
        _ = await ATTrackingManager.requestTrackingAuthorization()
    }

    func iniciar() async {
        guard !iniciado else { return }
        iniciado = true
        _ = await MobileAds.shared.start()
    }

    func cargar(_ bloque: String) async {
        guard !cargado, !cargando, puedePedirAnuncios else { return }
        anuncio = nil
        fechaDeCarga = nil
        let revision = revisionPrivacidad
        cargando = true
        defer { cargando = false }
        do {
            let nuevo = try await InterstitialAd.load(with: bloque, request: Request())
            guard revision == revisionPrivacidad, puedePedirAnuncios else { return }
            nuevo.fullScreenContentDelegate = self
            anuncio = nuevo
            fechaDeCarga = Date()
        } catch {
            // Sin anuncio: la próxima ronda se sigue sin él y se vuelve a intentar.
        }
    }

    func presentar(alCerrar: @escaping @MainActor (Bool) -> Void) -> Bool {
        guard cargado, puedePedirAnuncios, let anuncio, let raiz = Self.controladorSuperior() else { return false }
        self.anuncio = nil
        guard (try? anuncio.canPresent(from: raiz)) != nil else { return false }
        self.alCerrar = alCerrar
        anuncioEnPantalla = anuncio
        anuncio.present(from: raiz)
        return true
    }

    func abrirOpcionesPrivacidad() async {
        revisionPrivacidad += 1
        anuncio = nil
        fechaDeCarga = nil
        try? await ConsentForm.presentPrivacyOptionsForm(from: Self.controladorSuperior())
    }

    private func cerrado(seMostro: Bool) {
        let accion = alCerrar
        alCerrar = nil
        anuncioEnPantalla = nil
        accion?(seMostro)
    }

    /// El controlador que está encima de todo (la hoja o la pantalla completa de la ronda).
    static func controladorSuperior() -> UIViewController? {
        let escenas = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let escena = escenas.first { $0.activationState == .foregroundActive }
        var vc = escena?.windows.first(where: \.isKeyWindow)?.rootViewController ?? escena?.windows.first?.rootViewController
        while let siguiente = vc?.presentedViewController, !siguiente.isBeingDismissed { vc = siguiente }
        return vc
    }
}

extension ProveedorGoogle: FullScreenContentDelegate {
    nonisolated func adDidDismissFullScreenContent(_ ad: any FullScreenPresentingAd) {
        Task { @MainActor in self.cerrado(seMostro: true) }
    }

    nonisolated func ad(_ ad: any FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: any Error) {
        Task { @MainActor in self.cerrado(seMostro: false) }
    }
}
