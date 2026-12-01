"""Tests del revisor con casos pequeños inventados (encargo SINMAC §1.4).

    python3 -m unittest discover -s tools/revisor/tests -v
"""
import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent))
import comprobar  # noqa: E402
import criterios as C  # noqa: E402

UMBRALES = {"ambar_mayor_que": 0.40, "rojo_mayor_que": 0.60, "margen_sobre_azar": 0.15}
ERRORES = {"ERR.X.1": {}, "ERR.X.2": {}}


def eleccion(enunciado, opciones, correcta, semilla=0, nivel=1, errores=None, pistas=None, plantilla="P.TEST", clave=None, origen=None):
    """Línea de volcado mínima de un ítem de elección (como la escribe el exportador Swift)."""
    ops = [{"id": chr(97 + k), "texto": t} for k, t in enumerate(opciones)]
    hab = errores if errores is not None else [{"respuesta": o["id"], "feedback": "Revisa.", "error": "ERR.X.1"} for o in ops if o["id"] != correcta]
    return C.normalizar({
        "plantilla": plantilla, "tipo": "prueba", "competencia": "MAT.TEST", "nivel": nivel, "peldano": 2, "mecanica": "eleccion",
        "estado": "aprobado", "estatico": False, "semilla": semilla, "complejidad": 1.0,
        "item": {"id": f"{plantilla}#{semilla}", "competencia": "MAT.TEST", "enunciado": enunciado, "mecanica": "eleccion",
                 "payload": {"opciones": ops, "correcta": correcta}, "pistas": pistas or [], "explicacion": "Porque sí.",
                 "erroresHabituales": hab, "claveGenerada": clave or f"prueba|{enunciado}|{correcta}", "origen": origen},
    })


class Duplicados(unittest.TestCase):
    def test_detecta_duplicado_exacto(self):
        a = eleccion("¿Cuánto es 2 + 3?", ["5", "6", "4"], "a", semilla=1)
        b = eleccion("¿Cuánto es 2 + 3?", ["5", "6", "4"], "a", semilla=2)
        c = eleccion("¿Cuánto es 7 + 1?", ["8", "9", "6"], "a", semilla=3)
        self.assertEqual(C.huella_visible(a), C.huella_visible(b))
        self.assertNotEqual(C.huella_visible(a), C.huella_visible(c))

    def test_detecta_casi_duplicado_por_esqueleto(self):
        a = eleccion("Ana compra 3 peras a 2 € cada una. ¿Cuánto paga?", ["6 €", "5 €", "8 €"], "a")
        b = eleccion("Luis compra 7 peras a 4 € cada una. ¿Cuánto paga?", ["28 €", "11 €", "24 €"], "a")
        distinto = eleccion("¿Qué número es mayor?", ["0,5", "0,45", "0,405"], "a")
        nombres = frozenset({"Ana", "Luis"})
        self.assertEqual(C.esqueleto(a, nombres=nombres), C.esqueleto(b, nombres=nombres))
        self.assertNotEqual(C.esqueleto(a, nombres=nombres), C.esqueleto(distinto, nombres=nombres))
        self.assertAlmostEqual(C.diversidad([a, b, distinto], nombres=nombres), 2 / 3)

    def test_palabras_de_banco_y_citas(self):
        a = eleccion("¿Qué clase de palabra es «casa»?", ["sustantivo", "verbo", "adjetivo"], "a")
        b = eleccion("¿Qué clase de palabra es «correr»?", ["verbo", "sustantivo", "adjetivo"], "a")
        self.assertEqual(C.esqueleto(a), C.esqueleto(b))


class Validez(unittest.TestCase):
    def test_detecta_dos_respuestas_correctas_por_texto(self):
        i = eleccion("¿Cuánto es 1 + 1?", ["2", "2", "3"], "a")
        tipos = [t for t, _, _ in C.problemas_validez(i, ERRORES)]
        self.assertIn("A1 dos respuestas correctas", tipos)

    def test_detecta_dos_respuestas_correctas_por_valor(self):
        i = eleccion("¿Cuánto es la mitad de 1?", ["0,5", "1/2", "2"], "a")
        tipos = [t for t, _, _ in C.problemas_validez(i, ERRORES)]
        self.assertIn("A1 dos respuestas correctas", tipos)

    def test_una_sola_correcta_no_salta(self):
        i = eleccion("¿Cuánto es la mitad de 1?", ["0,5", "1/3", "2"], "a")
        self.assertEqual([t for t, c, _ in C.problemas_validez(i, ERRORES) if t.startswith("A1")], [])

    def test_marcador_sin_rellenar_y_corte(self):
        i = eleccion("Calcula {{x}} más", ["1", "2", "3"], "a")
        tipos = [t for t, _, _ in C.problemas_validez(i, ERRORES)]
        self.assertIn("A2 marcador sin rellenar", tipos)
        self.assertIn("A2 enunciado sin signo de cierre", tipos)

    def test_enunciado_cortado(self):
        self.assertIn(("enunciado cortado", C.ROJO), C.fallos_texto("Calcula el valor de", es_enunciado=True))
        self.assertEqual(C.fallos_texto("Calcula: 6 + 9 × 9", es_enunciado=True), [])
        self.assertEqual(C.fallos_texto("Calcula b: 2232 : a = 18 y b − 109 = a", es_enunciado=True), [])

    def test_signos_y_coma_decimal(self):
        self.assertIn(("falta «¿»", C.AMBAR), C.fallos_texto("Cuánto mide el lado?"))
        self.assertIn(("punto decimal", C.AMBAR), C.fallos_texto("Mide 3.5 cm."))
        self.assertEqual(C.fallos_texto("¿Cuánto es 3,5 + 1.000? El 1.º lado mide 8 cm³."), [])

    def test_distractor_sin_error_y_error_inexistente(self):
        i = eleccion("¿Cuánto es 2 × 2?", ["4", "5", "8"], "a",
                     errores=[{"respuesta": "b", "feedback": "No.", "error": "ERR.NO.EXISTE"}])
        tipos = [t for t, _, _ in C.problemas_validez(i, ERRORES)]
        self.assertIn("A3 distractor sin error típico", tipos)
        self.assertIn("A3 error inexistente en errores.json", tipos)


class Pistas(unittest.TestCase):
    def test_detecta_pista_que_regala_la_respuesta(self):
        i = eleccion("¿Cuánto es 12 + 30?", ["42", "32", "52"], "a", pistas=["Suma las decenas.", "Te tiene que salir 42."])
        self.assertTrue(C.pista_regala(i))

    def test_pista_que_guia_no_salta(self):
        i = eleccion("¿Cuánto es 12 + 30?", ["42", "32", "52"], "a", pistas=["Suma las decenas.", "12 + 30: primero 10 + 30."])
        self.assertFalse(C.pista_regala(i))

    def test_no_confunde_parte_de_un_numero(self):
        i = eleccion("¿Cuánto es 40 + 2?", ["42", "32", "52"], "a", pistas=["Prueba con 420 : 10."])
        self.assertFalse(C.pista_regala(i))


class Posicion(unittest.TestCase):
    def test_detecta_correcta_siempre_en_la_misma_posicion(self):
        items = [eleccion(f"¿Cuánto es {k} + 1?", [str(k + 1), str(k + 2), str(k)], "a", semilla=k) for k in range(40)]
        frac, limite, pos = C.reparto_posiciones(items, UMBRALES)
        self.assertEqual(pos, 0)
        self.assertEqual(frac, 1.0)
        self.assertGreater(frac, limite)

    def test_posiciones_repartidas_no_saltan(self):
        items = []
        for k in range(42):
            ops = [str(k + 2), str(k), str(k + 1)]
            ops.insert(k % 3, ops.pop(ops.index(str(k + 1))))
            items.append(eleccion(f"¿Cuánto es {k} + 1?", ops, chr(97 + k % 3), semilla=k))
        frac, limite, _ = C.reparto_posiciones(items, UMBRALES)
        self.assertLessEqual(frac, limite)


class Dificultad(unittest.TestCase):
    def test_detecta_dificultad_que_baja(self):
        ok, sube, baja = C.progresion({1: 1.0, 2: 2.0, 3: 1.5, 4: 3.0, 5: 3.0, 6: 4.0}, 0.03, 0.05)
        self.assertFalse(ok)
        self.assertEqual(baja[:2], (2, 3))

    def test_detecta_dificultad_sin_subida_real(self):
        ok, sube, _ = C.progresion({1: 2.0, 2: 2.0, 3: 2.0, 4: 2.0, 5: 2.0, 6: 2.0}, 0.03, 0.05)
        self.assertTrue(ok)
        self.assertFalse(sube)

    def test_progresion_correcta(self):
        ok, sube, baja = C.progresion({1: 1.0, 2: 1.2, 3: 1.2, 4: 2.0, 5: 2.5, 6: 3.0}, 0.03, 0.05)
        self.assertTrue(ok and sube)
        self.assertIsNone(baja)

    def test_medida_crece_con_los_numeros(self):
        facil = eleccion("¿Cuánto es 2 + 3?", ["5", "6", "4"], "a")
        dificil = eleccion("¿Cuánto es (2,75 + 13,5) × 125?", ["2031,25", "2030", "2031"], "a")
        self.assertGreater(C.medida_dificultad(dificil), C.medida_dificultad(facil))


class Repeticiones(unittest.TestCase):
    def test_misma_respuesta(self):
        items = [eleccion(f"¿Cuál es par? {k}", ["2", str(2 * k + 1), str(2 * k + 3)], "a", semilla=k) for k in range(20)]
        frac, limite, resp = C.reparto_respuestas(items, {"ambar_mayor_que": 0.15, "margen_conjunto_cerrado": 1.5})
        self.assertEqual(resp, "2")
        self.assertGreater(frac, limite)

    def test_banco_repetido_en_una_ronda(self):
        items = [eleccion(f"¿Qué es «{'casa' if k % 3 == 0 else 'mesa' + str(k)}»?", ["a", "b", "c"], "a", semilla=k, clave=f"k{k}") for k in range(10)]
        rondas, malas, ejemplo = C.rondas_con_repeticion(items, 10)
        self.assertEqual((rondas, malas), (1, 1))
        self.assertIn("casa", ejemplo[0])


class Comprobador(unittest.TestCase):
    def test_falla_si_una_aprobada_esta_en_rojo(self):
        informe = {"plantillas": [{"plantilla": "P1", "semaforo": "rojo", "criterios": [{"id": "A1", "nombre": "Una sola correcta", "color": "rojo"}]},
                                  {"plantilla": "P2", "semaforo": "rojo", "criterios": []},
                                  {"plantilla": "P3", "semaforo": "ámbar", "criterios": []}]}
        fallos = comprobar.comprobar(informe, {"P1": "aprobado", "P2": "borrador", "P3": "aprobado"})
        self.assertEqual(len(fallos), 1)
        self.assertIn("P1", fallos[0])

    def test_falla_si_falta_una_plantilla(self):
        fallos = comprobar.comprobar({"plantillas": []}, {"P9": "aprobado"})
        self.assertEqual(len(fallos), 1)


if __name__ == "__main__":
    unittest.main()
