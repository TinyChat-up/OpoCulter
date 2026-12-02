import Testing
@testable import Educulter

struct TransferenciaA1Tests {
    @Test("Retos originales con IDs únicos, soluciones y criterios, vinculados a un área")
    func catalogo() {
        let retos = RetoTransferenciaA1.catalogo
        #expect(retos.count == 6)
        #expect(Set(retos.map(\.id)).count == retos.count)
        for reto in retos {
            #expect(!reto.enunciado.isEmpty && !reto.solucion.isEmpty)
            #expect(reto.criterios.count >= 2 && Set(reto.criterios).count == reto.criterios.count)
            #expect(!reto.competencias.isEmpty && reto.competencias.allSatisfy { $0.hasPrefix(reto.area.rawValue + ".") })
        }
    }

    @Test("El resumen solo recomienda competencias jugadas y no repite un reto abierto")
    func recomendacion() throws {
        #expect(RetoTransferenciaA1.paraRonda(competencias: [], semilla: 0) == nil)
        #expect(RetoTransferenciaA1.paraRonda(competencias: ["MAT.GEO.SIM"], semilla: 0) == nil)
        let competencias = ["LEN.ORT.PQ", "MAT.POR.TOTAL"]
        let primero = try #require(RetoTransferenciaA1.paraRonda(competencias: competencias, semilla: .max))
        #expect(primero == RetoTransferenciaA1.paraRonda(competencias: Array(competencias.reversed()), semilla: .max))
        let siguiente = try #require(RetoTransferenciaA1.paraRonda(competencias: competencias, semilla: .max, excluidos: [primero.id]))
        #expect(primero.id != siguiente.id)
        #expect(RetoTransferenciaA1.paraRonda(competencias: competencias, semilla: .max, excluidos: [primero.id, siguiente.id]) == nil)
    }

    @Test("Se puede responder en papel; no hay criterios antes de revelar")
    func autoevaluacion() throws {
        let reto = try #require(RetoTransferenciaA1.catalogo.first)
        var practica = PracticaTransferenciaA1()
        #expect(!practica.revelada && !practica.escribirEnApp && practica.borrador.isEmpty)
        practica.alternarCriterio(0, en: reto)
        #expect(practica.criteriosMarcados.isEmpty)
        practica.revelar()
        #expect(practica.revelada && practica.borrador.isEmpty)
        practica.alternarCriterio(0, en: reto)
        practica.alternarCriterio(-1, en: reto)
        practica.alternarCriterio(reto.criterios.count, en: reto)
        #expect(practica.criteriosMarcados == [0])
        practica.alternarCriterio(0, en: reto)
        #expect(practica.criteriosMarcados.isEmpty)
    }
}
