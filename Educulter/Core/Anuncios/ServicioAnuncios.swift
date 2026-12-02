import Foundation
import Network
import Observation

/// Lo que el servicio necesita del SDK de anuncios y de UMP. En la app, `ProveedorGoogle`; en los
/// tests, uno falso.
@MainActor
protocol ProveedorAnuncios: AnyObject {
    /// Hay un intersticial cargado.
    var cargado: Bool { get }
    /// UMP permite pedir anuncios (`canRequestAds`).
    var puedePedirAnuncios: Bool { get }
    /// UMP exige ofrecer el botón de opciones de privacidad.
    var opcionesPrivacidadRequeridas: Bool { get }
    /// Actualiza el consentimiento y, si hace falta, muestra el formulario de UMP. `eee` (solo Debug)
    /// fuerza la geografía de depuración del EEE.
    func actualizarConsentimiento(eee: Bool) async -> Bool
    /// Pide el permiso de seguimiento (ATT) si aún no se ha pedido.
    func pedirPermisoSeguimiento() async
    /// Inicializa el SDK (una vez).
    func iniciar() async
    /// Carga un intersticial (si no hay ya uno).
    func cargar(_ bloque: String) async
    /// Presenta el intersticial cargado. Devuelve false si no inicia; alCerrar indica si se mostró.
    func presentar(alCerrar: @escaping @MainActor (Bool) -> Void) -> Bool
    func abrirOpcionesPrivacidad() async
}

/// ¿Hay conexión a internet?
protocol MonitorConexion: AnyObject, Sendable {
    var conectado: Bool { get }
}

/// Conexión real con `NWPathMonitor`.
final class ConexionSistema: MonitorConexion, @unchecked Sendable {
    private let monitor = NWPathMonitor()
    private let cerrojo = NSLock()
    private var estado = true

    init() {
        monitor.pathUpdateHandler = { [weak self] ruta in
            guard let self else { return }
            cerrojo.withLock { estado = ruta.status == .satisfied }
        }
        monitor.start(queue: DispatchQueue(label: "educulter.conexion", qos: .utility))
    }

    deinit { monitor.cancel() }

    var conectado: Bool { cerrojo.withLock { estado } }
}

/// Anuncios de la versión gratuita (fase 06 §2): aplica `PoliticaAnuncios`, guarda su registro y
/// coordina UMP → ATT → SDK → intersticial. Solo intersticiales, nunca para Premium.
@MainActor
@Observable
final class ServicioAnuncios {
    private static let claveRegistro = "anuncios.registro"

    private(set) var registro: RegistroAnuncios
    /// El consentimiento ya se ha actualizado en este arranque.
    private(set) var consentimientoActualizado = false
    let politica: PoliticaAnuncios
    let identificadores: IdentificadoresAnuncios
    @ObservationIgnored private let acceso: ServicioAcceso
    @ObservationIgnored private let proveedor: any ProveedorAnuncios
    @ObservationIgnored private let almacen: any AlmacenClaves
    @ObservationIgnored private let reloj: any Reloj
    @ObservationIgnored private let conexion: any MonitorConexion
    @ObservationIgnored private var preparando = false
    @ObservationIgnored private var sdkListo = false
    @ObservationIgnored private var presentando = false
    @ObservationIgnored private var editandoPrivacidad = false
    /// Solo Debug: geografía de depuración EEE para ver el formulario de UMP.
    @ObservationIgnored var depuracionEEE = false

    init(acceso: ServicioAcceso, proveedor: any ProveedorAnuncios, almacen: any AlmacenClaves, reloj: any Reloj = RelojSistema(),
         conexion: any MonitorConexion, identificadores: IdentificadoresAnuncios = .actuales(), politica: PoliticaAnuncios = PoliticaAnuncios()) {
        self.acceso = acceso
        self.proveedor = proveedor
        self.almacen = almacen
        self.reloj = reloj
        self.conexion = conexion
        self.identificadores = identificadores
        self.politica = politica
        if let r = almacen.valor(RegistroAnuncios.self, Self.claveRegistro) {
            registro = r
        } else {
            // Primera apertura: hoy es el día 1.
            registro = RegistroAnuncios(primeraApertura: DiaCivil(reloj.ahora, calendario: politica.calendario))
            almacen.guardar(valor: registro, Self.claveRegistro)
        }
    }

    #if DEBUG
    /// Solo Debug (capturas y tests de interfaz): simula el día de uso y las rondas ya terminadas.
    func simular(diaDeUso: Int?, rondas: Int?) {
        if let diaDeUso {
            registro.primeraApertura = DiaCivil(reloj.ahora, calendario: politica.calendario).sumando(dias: -(max(diaDeUso, 1) - 1)).clave
        }
        if let rondas { registro.rondasDesdeUltimo = rondas }
        guardarRegistro()
    }
    #endif

    var entorno: EntornoAnuncio {
        EntornoAnuncio(premium: acceso.premium, conectado: conexion.conectado, consentimiento: !editandoPrivacidad && consentimientoActualizado && proveedor.puedePedirAnuncios,
                       identificadores: identificadores.validos, cargado: proveedor.cargado)
    }

    /// Ya pueden salir anuncios (gratis y desde el día 3).
    var activos: Bool { politica.prepararConsentimiento(registro, premium: acceso.premium, ahora: reloj.ahora) && identificadores.validos }

    var opcionesPrivacidadRequeridas: Bool { consentimientoActualizado && proveedor.opcionesPrivacidadRequeridas }

    /// En la pantalla de inicio, ya visible: desde el día 3 y sin Premium, actualiza el
    /// consentimiento (UMP, con su formulario si hace falta), pide ATT si UMP permite anuncios,
    /// inicializa el SDK y precarga el primer intersticial. Nunca dentro de una ronda.
    func prepararEnInicio() async {
        guard activos, conexion.conectado, !preparando, !consentimientoActualizado else { return }
        preparando = true
        defer { preparando = false }
        guard await proveedor.actualizarConsentimiento(eee: depuracionEEE), !Task.isCancelled else { return }
        consentimientoActualizado = true
        guard activos, proveedor.puedePedirAnuncios else { return }
        await proveedor.pedirPermisoSeguimiento()
        await inicializarSiProcede()
        await precargar()
    }

    private func inicializarSiProcede() async {
        guard activos, !sdkListo, proveedor.puedePedirAnuncios else { return }
        await proveedor.iniciar()
        sdkListo = true
    }

    /// Carga el siguiente intersticial si puede haber anuncios.
    func precargar() async {
        guard activos, sdkListo, !editandoPrivacidad, consentimientoActualizado, proveedor.puedePedirAnuncios, conexion.conectado, !proveedor.cargado else { return }
        await proveedor.cargar(identificadores.intersticial)
    }

    /// Solo cuenta rondas de práctica terminadas. «Terminar» sale inmediatamente.
    /// Si el proveedor no está listo o falla la presentación, nunca se espera a la red.
    func continuar(_ momento: MomentoAnuncio, seguir: @escaping @MainActor () -> Void) {
        guard !presentando else { return }
        let ahora = reloj.ahora
        if momento == .continuarTrasRonda || momento == .terminarTrasRonda {
            registro = politica.rondaTerminada(registro, premium: acceso.premium, ahora: ahora)
        }
        let decision = politica.decidir(momento, registro: registro, entorno: entorno, ahora: ahora)
        guardarRegistro()
        if decision == .mostrar {
            presentando = true
            if proveedor.presentar(alCerrar: { [weak self] seMostro in
                guard let self, self.presentando else { return }
                self.presentando = false
                if seMostro {
                    self.registro = self.politica.anuncioMostrado(self.registro, ahora: ahora)
                    self.guardarRegistro()
                }
                seguir()
                Task { await self.precargar() }
            }) { return }
            presentando = false
            Task { await precargar() }
        } else if decision == .no(.noCargado) {
            Task { await precargar() }
        }
        seguir()
    }

    func abrirOpcionesPrivacidad() async {
        guard opcionesPrivacidadRequeridas, !editandoPrivacidad else { return }
        editandoPrivacidad = true
        await proveedor.abrirOpcionesPrivacidad()
        editandoPrivacidad = false
        await inicializarSiProcede()
        await precargar()
    }

    private func guardarRegistro() {
        almacen.guardar(valor: registro, Self.claveRegistro)
    }
}
