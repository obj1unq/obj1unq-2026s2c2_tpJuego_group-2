import wollok.game.*
import direccionesConSolidos.*
import caramelos.*
import ladronYArbusto.*
import hermanos.*
import manager.*
import pantallaDeInicio.*

object generador {
  const tiposDeCaramelo = [bonobom, tita]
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
    const ancho = game.width() - 1
    const alto = game.height() - 1

    (0..ancho).forEach({ x =>
      self.agregarBorde(game.at(x, 0))
      self.agregarBorde(game.at(x, alto))
    })

    (1..alto - 1).forEach({ y =>
      if (y != puertaNivelAnterior.position().y()) {
        self.agregarBorde(game.at(0, y))
      }
      if (y != puertaSiguienteNivel.position().y()) {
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
      puertaSiguienteNivel.position(),
      puertaNivelAnterior.position()
    ] + puertaSiguienteNivel.posicionesProhibidas()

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

    administradorDeNiveles.registrarCaramelosGenerados(cantCaramelos)

    const contenidos = ["llave"] // Siempre hay una llave en el nivel, que se guarda en el inventario al encontrarla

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
  const nivelMaximo = 10
  var totalCaramelosGenerados = 0
  var descuentoCaramelos = 0
  const fondos = ["1erfondo.gif", "2dofondo.gif", "3erfondo.gif"]

  method resetearTotalCaramelos() { 
    totalCaramelosGenerados = 0
    descuentoCaramelos = (5..15).anyOne()
  }

  method registrarCaramelosGenerados(cantidad) { 
    totalCaramelosGenerados += cantidad 
  }

  method caramelosRequeridosParaGanar() { 
    return (totalCaramelosGenerados - descuentoCaramelos).max(0)
  }

  method pasarASiguienteNivel() {
    if (dificultad < nivelMaximo) {
      dificultad = dificultad + 1
      self.cargarNivelActual()
    }
  }

  method avanzarTrasTienda() {
    if (dificultad < nivelMaximo) {
      dificultad = dificultad + 1
      self.cargarNivelActual()
    }
  }

  method cargarNivelActual() {
    inventario.resetearLlave()
    generador.limpiarNivelAnterior()
    
    if (dificultad == nivelMaximo) {
      self.cargarNivelFinal()
    } else {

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
  }

  method cargarNivelFinal() {
    game.boardGround("fondoBosqueFinal.png")
    hermanos.position(game.at(1, 5))

    managerDeEscenario.agregar(puertaNivelAnterior) 
    managerDeEscenario.agregar(guardianBosque)

    game.say(hermanos, "¡Llegamos al final del bosque! debemos hablar con el Guardián para que nos dejen salir.")
  }

  // Aparece cada 3 niveles (niveles 3 y 6), nunca en el nivel final (9)
  method debeAparecerEntradaTienda() {
    return (dificultad % 3 == 0) and (dificultad < nivelMaximo)
  }

  method añadirObjetos() {
    managerDeEscenario.agregar(puertaSiguienteNivel) 
    managerDeEscenario.agregar(puertaNivelAnterior)

    const cantidadArbustos = (dificultad * 3 + 4).min(18)
    generador.crearArbustosDelNivel(cantidadArbustos, dificultad)

  }
}

class Puerta inherits Visual {
  override method image() = "puerta.png"
  override method solido() = false

  method posicionesProhibidas() {
    return (-3..0).map({ dx =>
      (-1..1).map({ dy =>
        game.at(self.position().x() + dx, self.position().y() + dy)
      })
    }).flatten()
  }
}

class PuertaSiguienteNivel inherits Puerta {
  override method interactuar() {
    if (administradorDeNiveles.debeAparecerEntradaTienda()) {
      game.say(hermanos, "¡Hay una tienda en este nivel! Entrá por la tienda para continuar.")
    } else if (not inventario.tieneLlave()) {
      game.say(hermanos, "¡La puerta está cerrada! Necesitamos encontrar la llave del nivel.")
    } /*else if (contadorDeCaramelos.cantidad() < 2) {
      game.say(hermanos, "¡Tenemos la llave, pero aún nos faltan caramelos para avanzar!")
    }*/ else {
      game.say(hermanos, "¡Usamos la llave y los caramelos para avanzar al siguiente nivel!")
      inventario.resetearLlave()
      administradorDeNiveles.pasarASiguienteNivel()
    }
  }
}

class PuertaNivelAnterior inherits Puerta {
  override method interactuar() {
    game.say(hermanos, "¡No podemos volver al nivel anterior! Debemos seguir adelante.")
  }
}

object puertaSiguienteNivel inherits PuertaSiguienteNivel(position = game.at(18, 5)) {}
object puertaNivelAnterior inherits PuertaNivelAnterior(position = game.at(0, 5)) {}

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
  method solido() = false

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
        const nuevoSuper = generador.crearSuperCarameloAleatorio(game.at(6, 5))
        inventario.guardarSuperCaramelo(nuevoSuper)
        game.say(self, "¡Trato hecho! Guardé tu super caramelo en el inventario.")
      } else if (contadorDeCaramelos.cantidad() >= 3 and inventario.estaLleno()) {
        game.say(self, "¡Tenés el inventario lleno! No podés sumar más super caramelos.")
      } else {
        game.say(self, "¡Necesitás al menos 3 caramelos para intercambiar!")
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
    if (game.hasVisual(puertaSiguienteNivel)) {
      game.removeVisual(puertaSiguienteNivel)
    }
    if (game.hasVisual(puertaNivelAnterior)) {
      game.removeVisual(puertaNivelAnterior)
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

object guardianBosque inherits Visual(position = game.at(10, 5)) {

  override method image() = "guardian.png"
  override method solido() = true

  override method interactuar() {
    hermanos.bloquear()
    const requeridos = administradorDeNiveles.caramelosRequeridosParaGanar()
    
    if (contadorDeCaramelos.cantidad() >= requeridos) {
      game.say(self, "¡Impresionante! Me entregaste los " + requeridos.toString() + " caramelos. ¡Ya podés irte del bosque!")
      game.schedule(2500, { pantallaVictoria.mostrar() })
    } else {
      game.say(self, "Mejor suerte en la próxima...")
      game.schedule(2500, { pantallaGameOver.mostrar() })
    }
  }
}