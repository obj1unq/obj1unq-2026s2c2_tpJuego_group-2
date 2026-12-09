import wollok.game.*
import caramelos.*
import ladron.*
import arbusto.*
import hermanos.*
import manager.*
import puertas.*
import administradorDeNiveles.*
import tienda.*
import direccionesConSolidos.*

object generador {
  //const tiposDeCaramelo = [bonobom, tita]
  const bordes = #{}

  method crearSuperCarameloAleatorio(posicion) {
    const opciones = [
      new SuperCarameloVida(position = posicion),
      new SuperCarameloSalteador(position = posicion),
      new SuperCarameloDoble(position = posicion)
    ]
    return opciones.anyOne()
  }

  method crearsuperCaramelo(posicion) {
    managerDeEscenario.agregar(self.crearSuperCarameloAleatorio(posicion))
  }

  method crearsuperCarameloAleatoriamente() {
    self.crearsuperCaramelo(self.posicionValidaAleatoria())
  }

  method generarBosqueSolido() {
		if (bordes.isEmpty()) {
			self.generarBordesHorizontales()
			self.generarBordesLaterales()
		}
	}

  method generarBordesHorizontales() {
		const ancho = game.width() - 1
		const alto = game.height() - 1
		(0..ancho).forEach({ columnaX =>
			self.agregarBorde(game.at(columnaX, 0))
			self.agregarBorde(game.at(columnaX, alto))
		})
	}

	method generarBordesLaterales() {
		const ancho = game.width() - 1
		const alto = game.height() - 1
		(1..alto - 1).forEach({ filaY =>
			if (self.correspondeBordeIzquierdo(filaY)) {
				self.agregarBorde(game.at(0, filaY))
			}
			if (self.correspondeBordeDerecho(filaY)) {
				self.agregarBorde(game.at(ancho, filaY))
			}
		})
	}

	method correspondeBordeIzquierdo(filaY) {
		return administradorDeNiveles.dificultad() == 1 or not( filaY == puertaNivelAnterior.position().y())
	}

	method correspondeBordeDerecho(filaY) {
		return not ( filaY == puertaSiguienteNivel.position().y())
	}

  method agregarBorde(posicion) {
    const borde = new BosqueSolido(tipoDeSolido = (1..4).anyOne(), position = posicion)
    bordes.add(borde)
    game.addVisual(borde)
  }

  method posicionAleatoria() {
    return game.at(
      (0..game.width() - 1).anyOne(),
      (0..game.height() - 1).anyOne()
    )
  }

  method posicionesProhibidas() {
    const base = [
      hermanos.position(),
      contadorDeCaramelos.position(),
      vidas.position()
    ]
    const elementosEspeciales = [puertaSiguienteNivel, puertaNivelAnterior, entradaTienda]
      .filter({ obj => game.hasVisual(obj) })

    const areasBloqueadas = elementosEspeciales
      .flatMap({ obj => obj.posicionesProhibidas() })

    return base + areasBloqueadas
  }

  method esPosicionValida(posicion) {
    return not self.posicionesProhibidas().contains(posicion)
           and game.getObjectsIn(posicion).isEmpty()
  }

  method posicionValidaAleatoria() {
    const posicion = self.posicionAleatoria()
    return if (self.esPosicionValida(posicion)) posicion
           else self.posicionValidaAleatoria()
  }

  method limpiarNivelAnterior() {
    managerDeEscenario.limpiarNivel()
  }

  method generarContenidosParaArbustos(cantidadArbustos, dificultad) {
    const minCaramelos = 2 + dificultad
    const maxCaramelos = 4 + dificultad

    const minLadrones = 1 + ((dificultad - 1) / 2).truncate(0)
    const maxLadrones = 2 + (dificultad / 2).truncate(0)

    const cantCaramelos = (minCaramelos..maxCaramelos).anyOne()
    const cantLadrones = (minLadrones..maxLadrones).anyOne()

    administradorDeNiveles.registrarCaramelosGenerados(cantCaramelos)

    const contenidos = [contenidoLlave]

    cantCaramelos.times({ _ => contenidos.add(contenidoCaramelo) })
    cantLadrones.times({ _ => contenidos.add(contenidoLadron) })

    const cantVacios = (cantidadArbustos - contenidos.size()).max(0)
    cantVacios.times({ _ => contenidos.add(contenidoVacio) })

    return contenidos.randomized()
  }

  method crearArbustosDelNivel(cantidadArbustos, dificultad) {
    const contenidos = self.generarContenidosParaArbustos(cantidadArbustos, dificultad)

    (0..cantidadArbustos - 1).forEach({ i =>
      const posicion = self.posicionValidaAleatoria()
      const tipoContenido = contenidos.get(i)
      const arbusto = new Arbusto(position = posicion, tipoContenido = tipoContenido)
      managerDeEscenario.agregar(arbusto)
    })
  }
}