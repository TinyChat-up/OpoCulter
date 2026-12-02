import Foundation
import Observation
import StoreKit

/// Servicio único de acceso. Solo un derecho StoreKit verificado y no revocado concede Premium
/// en Release. El último derecho conocido se guarda para el arranque y el acceso sin conexión.
@MainActor
@Observable
final class ServicioAcceso {
    private static let claveEstado = "acceso.estado"
    #if DEBUG
    private static let claveSimulacion = "acceso.simulacion"
    #endif

    private(set) var estado: EstadoPremium
    private(set) var comprando = false
    @ObservationIgnored private let almacen: any AlmacenClaves
    @ObservationIgnored private let reloj: any Reloj
    @ObservationIgnored private let productos: [String]
    @ObservationIgnored private var productoEnTienda: Product?
    @ObservationIgnored private var escucha: Task<Void, Never>?
    @ObservationIgnored private var revision = 0

    #if DEBUG
    /// `true`/`false` fuerza el Premium; `nil` usa StoreKit.
    var simulacion: Bool? {
        didSet { almacen.guardar(valor: simulacion, Self.claveSimulacion) }
    }
    #endif

    init(almacen: any AlmacenClaves, reloj: any Reloj = RelojSistema(), productos: [String] = ProductosPremium.conDerecho) {
        self.almacen = almacen
        self.reloj = reloj
        self.productos = productos
        if let previo = almacen.valor(EstadoPremium.self, Self.claveEstado),
           let producto = previo.producto, productos.contains(producto),
           (producto == ProductosPremium.permanente ? previo.caducidad == nil : previo.caducidad != nil) {
            estado = previo
        } else {
            estado = .gratis
        }
        #if DEBUG
        simulacion = almacen.valor(Bool.self, Self.claveSimulacion)
        #endif
    }

    var premium: Bool {
        #if DEBUG
        if let simulacion { return simulacion }
        #endif
        return estado.activo(reloj.ahora)
    }

    // MARK: Preguntas de las vistas

    func acceso(_ funcion: FuncionApp, partidasSupervivenciaHoy: Int = 0) -> Acceso {
        TablaAcceso.acceso(funcion, premium: premium, partidasSupervivenciaHoy: partidasSupervivenciaHoy)
    }

    func acceso(_ entrada: CatalogoTribunal.Entrada) -> Acceso { TablaAcceso.acceso(entrada, premium: premium) }
    func acceso(_ modo: SesionExamen.Modo) -> Acceso { TablaAcceso.acceso(modo, premium: premium) }
    func permitido(_ funcion: FuncionApp) -> Bool { acceso(funcion) == .permitido }

    // MARK: StoreKit

    func empezar() {
        guard escucha == nil else { return }
        escucha = Task { [weak self] in
            for await resultado in Transaction.updates {
                guard !Task.isCancelled, let self else { return }
                if case .verified(let transaccion) = resultado {
                    await self.procesar(transaccion)
                }
            }
        }
        Task { await actualizar() }
    }

    func detener() {
        escucha?.cancel()
        escucha = nil
    }

    /// Recalcula con los derechos vigentes. Una lectura vieja no puede pisar una compra o una
    /// revocación verificada que llegó cuando StoreKit estaba enviando el estado anterior.
    func actualizar() async {
        revision += 1
        let lectura = revision
        var nuevo = EstadoPremium.gratis
        for await resultado in Transaction.currentEntitlements {
            guard case .verified(let transaccion) = resultado else { continue }
            aplicar(transaccion, a: &nuevo)
        }
        guard !Task.isCancelled, lectura == revision else { return }
        guardar(nuevo)
    }

    /// El único SKU ofertado se lee del App Store. Rechaza una configuración de otro tipo para
    /// que una suscripción mal configurada nunca aparezca bajo la promesa de pago único.
    func oferta() async -> OfertaPremium? {
        productoEnTienda = nil
        let id = ProductosPremium.permanente
        guard productos.contains(id), let tienda = try? await Product.products(for: [id]),
              let producto = tienda.first(where: { $0.id == id && $0.type == .nonConsumable }),
              !Task.isCancelled else { return nil }
        productoEnTienda = producto
        return OfertaPremium(id: id, precio: producto.displayPrice)
    }

    /// Solo se llama por un toque explícito. StoreKit confirma el precio y resuelve pago/compra.
    func comprar() async throws -> ResultadoCompraPremium {
        guard !comprando, !premium, let producto = productoEnTienda else {
            throw FalloCompraPremium.noDisponible
        }
        comprando = true
        defer { comprando = false }
        switch try await producto.purchase() {
        case .success(let resultado):
            guard case .verified(let transaccion) = resultado,
                  transaccion.productID == producto.id, esVigente(transaccion) else {
                throw FalloCompraPremium.noVerificada
            }
            await procesar(transaccion)
            return .comprada
        case .pending:
            return .pendiente
        case .userCancelled:
            return .cancelada
        @unknown default:
            throw FalloCompraPremium.noDisponible
        }
    }

    /// «Restaurar compras»: sincroniza a petición del usuario, después vuelve a leer los derechos.
    func restaurar() async throws {
        try await AppStore.sync()
        await actualizar()
    }

    private func reconoce(_ transaccion: Transaction) -> Bool {
        let id = transaccion.productID
        guard productos.contains(id) else { return false }
        if id == ProductosPremium.permanente { return transaccion.productType == .nonConsumable }
        return ProductosPremium.historicos.contains(id) && transaccion.productType == .autoRenewable
    }

    private func esVigente(_ transaccion: Transaction) -> Bool {
        guard reconoce(transaccion), transaccion.revocationDate == nil, !transaccion.isUpgraded else { return false }
        if transaccion.productID == ProductosPremium.permanente { return transaccion.expirationDate == nil }
        return transaccion.expirationDate.map { $0 > reloj.ahora } ?? false
    }

    private func aplicar(_ transaccion: Transaction, a estado: inout EstadoPremium) {
        guard esVigente(transaccion) else { return }
        let fin = transaccion.expirationDate ?? .distantFuture
        if !estado.activo(reloj.ahora) || fin > (estado.caducidad ?? .distantFuture) {
            estado.producto = transaccion.productID
            estado.caducidad = transaccion.expirationDate
            // No se venden ni se anuncian pruebas de suscripción.
            estado.enPrueba = false
        }
    }

    private func procesar(_ transaccion: Transaction) async {
        guard reconoce(transaccion) else { return }
        if esVigente(transaccion) {
            var nuevo = estado
            aplicar(transaccion, a: &nuevo)
            revision += 1
            guardar(nuevo)
            // Activar el derecho antes de confirmar que se ha entregado el contenido.
            await transaccion.finish()
        } else {
            // Evita mostrar el derecho revocado mientras se buscan posibles derechos históricos.
            // Una actualización de una compra anterior del mismo SKU puede corresponder a otro id;
            // currentEntitlements vuelve a conceder acceso si hay una transacción vigente.
            revision += 1
            if estado.producto == transaccion.productID { guardar(.gratis) }
            await actualizar()
            await transaccion.finish()
        }
    }

    private func guardar(_ estado: EstadoPremium) {
        var nuevo = estado
        nuevo.actualizado = reloj.ahora
        self.estado = nuevo
        almacen.guardar(valor: nuevo, Self.claveEstado)
    }
}
