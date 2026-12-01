import wollok.game.*
import direccionesConSolidos.*
import caramelos.*
import ladronYArbusto.*
import hermanos.*
import manager.*

object generador {
  const tiposDeCaramelo = [bonobom, tita]
  const tiposDeSuperCaramelos = [ferreroRocher]
  const bordes = #{}

  method generarBosqueSolido() {
    const ancho = game.width() - 1
    const alto = game.height() - 1

    (0..ancho).forEach({ x =>
      self.agregarBorde(game.at(x, 0))
      self.agregarBorde(game.at(x, alto))
    })

    (1..alto - 1).forEach({ y =>
      self.agregarBorde(game.at(0, y))
      if (y != meta.position().y()) {
        self.agregarBorde(game.at(ancho, y))
      }
    })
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

  // Lista con las posiciones de los elementos fijos que NO se pueden pisar en un nivel
  method posicionesProhibidas() {
    const base = [
      hermanos.position(),
      contadorDeCaramelos.position(),
      vidas.position(),
      meta.position()
    ] + meta.posicionesProhibidas()

    if (administradorDeNiveles.debeAparecerEntradaTienda() or game.hasVisual(entradaTienda)) {
      return base + [entradaTienda.position()]
    }
    return base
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

  method crearCaramelo(posicion) {
    managerDeEscenario.agregar(
      new Caramelo(position = posicion, tipoDeCaramelo = tiposDeCaramelo.anyOne())
    )
  }

  method crearCarameloAleatoriamente() {
    self.crearCaramelo(self.posicionValidaAleatoria())
  }

  method crearsuperCaramelo(posicion) {
    managerDeEscenario.agregar(
      new SuperCaramelo(position = posicion, tipoDeSuperCaramelo = tiposDeSuperCaramelos.anyOne())
    )
  }

  method crearsuperCarameloAleatoriamente() {
    self.crearsuperCaramelo(self.posicionValidaAleatoria())
  }

  method crearArbusto(posicion) {
    managerDeEscenario.agregar(new Arbusto(position = posicion))
  }

  method crearArbustoAleatoriamente() {
    self.crearArbusto(self.posicionValidaAleatoria())
  }

  method limpiarNivelAnterior() {
    managerDeEscenario.limpiarNivel()
  }

  // Genera la lista de contenidos para los arbustos del nivel respetando min y max
  method generarContenidosParaArbustos(cantidadArbustos, dificultad) {
    const minCaramelos = 2 + dificultad
    const maxCaramelos = 4 + dificultad

    const minLadrones = 1 + ((dificultad - 1) / 2).truncate(0)
    const maxLadrones = 2 + (dificultad / 2).truncate(0)

    const cantCaramelos = (minCaramelos..maxCaramelos).anyOne()
    const cantLadrones = (minLadrones..maxLadrones).anyOne()

    const contenidos = []

    cantCaramelos.times({ _ => contenidos.add("caramelo") })
    cantLadrones.times({ _ => contenidos.add("ladron") })

    const cantVacios = (cantidadArbustos - contenidos.size()).max(0)
    cantVacios.times({ _ => contenidos.add(null) })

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

object administradorDeNiveles {
  var property dificultad = 1
  const nivelMaximo = 9
  const fondos = ["1erfondo.gif", "2dofondo.gif", "3erfondo.gif"]

  method pasarASiguienteNivel() {
    if (dificultad < nivelMaximo) {
      dificultad = dificultad + 1
      self.cargarNivelActual()
    } else {
      game.say(hermanos, "¡Ganaste! Completaste los " + nivelMaximo.toString() + " niveles.")
    }
  }

  method avanzarTrasTienda() {
    if (dificultad < nivelMaximo) {
      dificultad = dificultad + 1
      self.cargarNivelActual()
    }
  }

  method cargarNivelActual() {
    generador.limpiarNivelAnterior()
    if (not game.hasVisual(meta)) {
      game.addVisual(meta)
    }
    game.boardGround(fondos.anyOne())
    hermanos.position(game.at(1, 5))
    self.añadirObjetos()

    if (self.debeAparecerEntradaTienda()) {
      managerDeEscenario.agregar(entradaTienda)
      game.say(hermanos, "¡Nivel " + dificultad.toString() + "! Apareció la entrada a la tienda.")
    } else {
      game.say(hermanos, "¡Avanzaste al nivel " + dificultad.toString() + "!")
    }
  }

  // Aparece cada 3 niveles (niveles 3 y 6), nunca en el nivel final (9)
  method debeAparecerEntradaTienda() {
    return (dificultad % 3 == 0) and (dificultad < nivelMaximo)
  }

  method añadirObjetos() {
    const cantidadArbustos = (dificultad * 3 + 4).min(18)
    generador.crearArbustosDelNivel(cantidadArbustos, dificultad)
  }
}

object meta {
  method position() = game.at(game.width() - 1, 2)
  method solido() = false
  method image() = "puerta.png"

  method interactuar() {
    if (administradorDeNiveles.debeAparecerEntradaTienda()) {
      game.say(hermanos, "¡Hay una tienda en este nivel! Entrá por la tienda para continuar.")
    } else if (contadorDeCaramelos.cantidad() >= 2) {
      if (administradorDeNiveles.dificultad() == 9) {
        administradorDeNiveles.pasarASiguienteNivel()
      } else {
        game.say(hermanos, "¡Cumplimos el objetivo! Avanzamos al siguiente nivel.")
        administradorDeNiveles.pasarASiguienteNivel()
      }
    } else {
      game.say(hermanos, "¡Aún faltan caramelos para poder avanzar!")
    }
  }

  method posicionesProhibidas() {
    return (-3..0).map({ dx =>
      (-1..1).map({ dy =>
        game.at(self.position().x() + dx, self.position().y() + dy)
      })
    }).flatten()
  }
}

object entradaTienda {
  var property position = game.at(17, 1)
  method image() = "entradaSalidaTienda.png"
  method solido() = false

  method interactuar() {
    tienda.entrar()
  }
}

object botonAceptar {
  var property position = game.at(6, 6)
  method image() = "botonAceptar.png"
  method solido() = false

  method interactuar() {
    vendedor.aceptarIntercambio()
  }
}

object botonRechazar {
  var property position = game.at(8, 6)
  method image() = "botonRechazar.png"
  method solido() = false

  method interactuar() {
    vendedor.rechazarIntercambio()
  }
}

object exhibidorSuperCaramelo {
  var property position = game.at(7, 5)
  method image() = "super-ferreroRocher.png"
  method solido() = true

  method interactuar() {
    vendedor.interactuar()
  }
}

object vendedor {
  var property position = game.at(7, 6)
  var esperandoDecision = false
  method image() = "vendedor.png"
  method solido() = true

  method interactuar() {
    if (not esperandoDecision) {
      game.say(self, "¡Querés cambiar 3 caramelos por un super caramelo? Interactuá con los botones.")
      self.ofrecerIntercambio()
    }
  }

  method ofrecerIntercambio() {
    esperandoDecision = true
    if (not game.hasVisual(botonAceptar)) {
      game.addVisual(botonAceptar)
    }
    if (not game.hasVisual(botonRechazar)) {
      game.addVisual(botonRechazar)
    }
  }

  method aceptarIntercambio() {
    if (esperandoDecision) {
      self.ocultarBotones()
      if (contadorDeCaramelos.cantidad() >= 3 and not inventario.estaLleno()) {
        inventario.consumirCaramelos(3)
        const nuevoSuper = new SuperCaramelo(position = game.at(6, 5), tipoDeSuperCaramelo = ferreroRocher)
        inventario.guardarSuperCaramelo(nuevoSuper)
        game.say(self, "¡Trato hecho! Guardé tu super caramelo en el inventario.")
      } else if (contadorDeCaramelos.cantidad() >= 3 and inventario.estaLleno()) {
        game.say(self, "¡Tenés el inventario lleno! No podés sumar más super caramelos.")
      } else {
        game.say(self, "¡Necesitás al menos 3 caramelos para obtener un super caramelo!")
      }
    }
  }

  method rechazarIntercambio() {
    if (esperandoDecision) {
      self.ocultarBotones()
      game.say(self, "¡Todo bien! Avisame si cambiás de opinión.")
    }
  }

  method ocultarBotones() {
    esperandoDecision = false
    if (game.hasVisual(botonAceptar)) {
      game.removeVisual(botonAceptar)
    }
    if (game.hasVisual(botonRechazar)) {
      game.removeVisual(botonRechazar)
    }
  }
}

object tienda {
  method entrar() {
    game.say(hermanos, "¡Entramos a la tienda!")
    generador.limpiarNivelAnterior()
    if (game.hasVisual(meta)) {
      game.removeVisual(meta)
    }
    game.boardGround("fondoTienda.png")
    hermanos.position(game.at(2, 5))
    if (not game.hasVisual(vendedor)) {
      game.addVisual(vendedor)
    }
    if (not game.hasVisual(exhibidorSuperCaramelo)) {
      game.addVisual(exhibidorSuperCaramelo)
    }
    if (not game.hasVisual(salidaTienda)) {
      game.addVisual(salidaTienda)
    }
  }

  method salir() {
    vendedor.ocultarBotones()
    if (game.hasVisual(vendedor)) {
      game.removeVisual(vendedor)
    }
    if (game.hasVisual(exhibidorSuperCaramelo)) {
      game.removeVisual(exhibidorSuperCaramelo)
    }
    if (game.hasVisual(salidaTienda)) {
      game.removeVisual(salidaTienda)
    }
    administradorDeNiveles.avanzarTrasTienda()
  }
}

object salidaTienda {
  var property position = game.at(1, 1)
  method image() = "entradaSalidaTienda.png"
  method solido() = false

  method interactuar() {
    tienda.salir()
  }
}