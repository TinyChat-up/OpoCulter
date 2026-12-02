import SwiftUI

/// Compra única de Tribunal completo y uso sin anuncios. Solo se abre a petición del usuario.
struct PantallaPremium: View {
    var volverAlTribunal: (() -> Void)? = nil
    @Environment(EntornoApp.self) private var entorno
    @State private var carga = Carga.cargando
    @State private var restaurando = false
    @State private var esperandoConfirmacion = false
    @State private var mensajeCompra: String?
    @State private var mensajeRestaurar: String?

    private enum Carga {
        case cargando, oferta(OfertaPremium), sinTienda
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Espacio.l) {
                cabecera
                if !entorno.acceso.premium { compra }
                if let mensajeCompra {
                    Text(mensajeCompra)
                        .font(.subheadline)
                        .foregroundStyle(Paleta.textoPrincipal)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("mensajeCompraPremium")
                }
                if entorno.acceso.premium, let volverAlTribunal {
                    BotonPrincipal(titulo: "Volver al Tribunal", icono: "arrow.left", acento: Paleta.matematicas,
                                   accion: volverAlTribunal)
                        .accessibilityIdentifier("botonVolverAlTribunal")
                }
                pie
            }
            .padding(Espacio.l)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Paleta.fondo.ignoresSafeArea())
        .tint(Paleta.matematicas)
        .navigationTitle("Premium")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if !entorno.acceso.premium { await cargarOferta() }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("pantallaPremium")
    }

    private func cargarOferta() async {
        carga = .cargando
        let oferta = await entorno.acceso.oferta()
        guard !Task.isCancelled else { return }
        carga = oferta.map(Carga.oferta) ?? .sinTienda
    }

    @ViewBuilder private var compra: some View {
        switch carga {
        case .cargando:
            ProgressView("Consultando el precio…")
                .foregroundStyle(Paleta.textoPrincipal)
        case .oferta(let oferta):
            let titulo = esperandoConfirmacion ? "Compra pendiente"
                : (entorno.acceso.comprando ? "Comprando…" : "Desbloquear por \(oferta.precio)")
            BotonPrincipal(titulo: titulo,
                           icono: "lock.open", acento: Paleta.matematicas) {
                Task { await comprar() }
            }
            .disabled(entorno.acceso.comprando || restaurando || esperandoConfirmacion)
            .accessibilityIdentifier("botonComprarPremium")
        case .sinTienda:
            VStack(alignment: .leading, spacing: Espacio.m) {
                Label("Ahora no se puede conectar con el App Store", systemImage: "wifi.exclamationmark")
                    .font(.headline).foregroundStyle(Paleta.textoPrincipal)
                Text("Vuelve a intentarlo más tarde. Puedes seguir practicando sin comprar.")
                    .font(.subheadline).foregroundStyle(Paleta.textoPrincipal).fixedSize(horizontal: false, vertical: true)
                BotonPrincipal(titulo: "Reintentar", icono: "arrow.clockwise", acento: Paleta.matematicas) {
                    Task { await cargarOferta() }
                }
                .accessibilityIdentifier("botonReintentarTienda")
            }
            .padding(Espacio.l)
            .background(Paleta.superficie, in: RoundedRectangle(cornerRadius: Radio.tarjeta, style: .continuous))
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("avisoSinTienda")
        }
    }

    private var cabecera: some View {
        VStack(alignment: .leading, spacing: Espacio.m) {
            HStack(alignment: .center, spacing: Espacio.m) {
                MarcaView(tamano: 44)
                Text("Educulter Premium")
                    .font(.exhibicion(.title2))
                    .foregroundStyle(Paleta.textoPrincipal)
                    .accessibilityAddTraits(.isHeader)
            }
            VStack(alignment: .leading, spacing: Espacio.s) {
                ForEach(TextosPremium.incluye, id: \.self) { linea in
                    Label { Text(linea).fixedSize(horizontal: false, vertical: true) } icon: {
                        Image(systemName: "checkmark").foregroundStyle(Paleta.matematicas)
                    }
                    .font(.subheadline).foregroundStyle(Paleta.textoPrincipal)
                }
            }
            if entorno.acceso.premium {
                Label("Ya tienes Premium. ¡Gracias!", systemImage: "checkmark.seal")
                    .font(.subheadline.weight(.semibold)).foregroundStyle(Paleta.textoPrincipal)
                    .accessibilityIdentifier("textoYaPremium")
            }
            VStack(alignment: .leading, spacing: Espacio.xs) {
                if !entorno.acceso.premium {
                    Text(TextosPremium.pagoUnico).font(.footnote.weight(.semibold))
                        .foregroundStyle(Paleta.textoPrincipal).fixedSize(horizontal: false, vertical: true)
                }
                Text(TextosPremium.gratis).font(.footnote)
                    .foregroundStyle(Paleta.textoSecundario).fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("condicionesPremium")
        }
    }

    private var pie: some View {
        VStack(alignment: .leading, spacing: Espacio.xs) {
            if let mensajeRestaurar {
                Text(mensajeRestaurar).font(.footnote).foregroundStyle(Paleta.textoPrincipal)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("mensajeRestaurar")
            }
            DisposicionFlujo(espacioH: Espacio.l, espacioV: Espacio.xs) {
                Button { Task { await restaurar() } } label: { enlace(restaurando ? "Restaurando…" : "Restaurar compras") }
                    .disabled(restaurando || entorno.acceso.comprando)
                    .accessibilityIdentifier("botonRestaurarCompras")
                Link(destination: EnlacesLegales.terminos) { enlace("Términos de uso") }
                    .accessibilityIdentifier("enlaceTerminos")
                Link(destination: EnlacesLegales.privacidad) { enlace("Política de privacidad") }
                    .accessibilityIdentifier("enlacePrivacidad")
            }
            .buttonStyle(.plain)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Paleta.textoPrincipal)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func enlace(_ texto: String) -> some View {
        Text(texto).underline()
            .fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: Medidas.tactilMinimo)
            .contentShape(Rectangle())
    }

    private func comprar() async {
        mensajeCompra = nil
        mensajeRestaurar = nil
        do {
            switch try await entorno.acceso.comprar() {
            case .comprada:
                mensajeCompra = "Tribunal completo desbloqueado. Ya puedes usar Educulter sin anuncios."
            case .pendiente:
                esperandoConfirmacion = true
                mensajeCompra = "La compra está pendiente. Premium se activará cuando el App Store la confirme."
            case .cancelada:
                break
            }
        } catch FalloCompraPremium.noVerificada {
            mensajeCompra = "No se ha podido verificar la compra. Si figura en el App Store, prueba «Restaurar compras» antes de volver a pagar."
        } catch {
            mensajeCompra = "No se ha podido confirmar la compra. Si figura en el App Store, prueba «Restaurar compras»."
        }
    }

    private func restaurar() async {
        guard !restaurando else { return }
        restaurando = true
        mensajeCompra = nil
        mensajeRestaurar = nil
        defer { restaurando = false }
        do {
            try await entorno.acceso.restaurar()
            mensajeRestaurar = entorno.acceso.premium ? "Compras restauradas: tienes Premium." : "No se encontró una compra de Premium activa con esta cuenta."
        } catch {
            mensajeRestaurar = "No se ha podido conectar con el App Store. Inténtalo más tarde."
        }
    }
}

/// Hoja que aparece al tocar algo bloqueado (fase 06 §1.4): qué incluye Premium y «Ver Premium».
/// Solo se abre al tocar; nunca salta sola.
struct HojaBloqueoPremium: View {
    let motivo: MotivoBloqueo
    @Environment(\.dismiss) private var cerrar
    @State private var verPremium = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Espacio.l) {
                    HStack(spacing: Espacio.m) {
                        Image(systemName: "lock").font(.title2).foregroundStyle(Paleta.textoPrincipal).accessibilityHidden(true)
                        Text("Incluido en Premium").font(.exhibicion(.title2)).foregroundStyle(Paleta.textoPrincipal)
                            .accessibilityAddTraits(.isHeader)
                    }
                    Text(motivo.texto).font(.body).foregroundStyle(Paleta.textoPrincipal).fixedSize(horizontal: false, vertical: true)
                    VStack(alignment: .leading, spacing: Espacio.s) {
                        ForEach(TextosPremium.incluye, id: \.self) { linea in
                            Label { Text(linea).fixedSize(horizontal: false, vertical: true) } icon: {
                                Image(systemName: "checkmark").foregroundStyle(Paleta.matematicas)
                            }
                            .font(.subheadline)
                            .foregroundStyle(Paleta.textoPrincipal)
                        }
                    }
                    Text("La muestra del Tribunal y todo el aprendizaje diario son gratis.")
                        .font(.footnote).foregroundStyle(Paleta.textoSecundario).fixedSize(horizontal: false, vertical: true)
                    BotonPrincipal(titulo: "Ver Premium", icono: "arrow.right", acento: Paleta.matematicas) { verPremium = true }
                        .accessibilityIdentifier("botonVerPremium")
                    Button("Ahora no") { cerrar() }
                        .buttonStyle(EstiloBotonSecundario())
                        .accessibilityIdentifier("botonAhoraNo")
                }
                .padding(Espacio.l)
            }
            .background(Paleta.fondo.ignoresSafeArea())
            .navigationDestination(isPresented: $verPremium) {
                PantallaPremium(volverAlTribunal: { cerrar() })
                    .toolbar(.visible, for: .navigationBar)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        // A toda altura y con el papel opaco: a media altura el texto quedaba recortado y el material
        // translúcido de la hoja no daba el contraste (auditoría de la fase 06).
        .presentationDetents([.large])
        .presentationBackground(Paleta.fondo)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("hojaBloqueoPremium")
    }
}

/// Qué se ha tocado (texto de la hoja de bloqueo).
struct MotivoBloqueo: Identifiable, Equatable {
    var texto: String
    var id: String { texto }

    static let simulacro = MotivoBloqueo(texto: "Los simulacros originales, con su corrección y su informe, son de Premium.")
    static let convocatorias = MotivoBloqueo(texto: "Las convocatorias anteriores (los 7 exámenes oficiales, con sus enunciados y el modo examen) son de Premium.")
    static let bloques = MotivoBloqueo(texto: "La práctica «Por bloques» según el plano del examen es de Premium.")
    static let resultado = MotivoBloqueo(texto: "La corrección y el informe de este simulacro son de Premium.")
}
