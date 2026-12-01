import wollok.game.*
import direccionesConSolidos.*
import caramelos.*
import ladronYArbusto.*
import hermanos.*
import manager.*

object generador {
  const tiposDeCaramelo = [bonobom, tita]
  const tiposDeSuperCaramelos = [ferreroRocher]
  const bordes = #{} // Guardamos acá todos los arbustos sólidos del borde

  method generarBosqueSolido() {
    const ancho = game.width() - 1
    const alto = game.height() - 1

    (0..ancho).forEach({ x =>
      self.agregarBorde(game.at(x, 0))
      self.agregarBorde(game.at(x, alto))
    })

    (1..alto - 1).forEach({ y =>
      //self.agregarBorde(game.at(0, y))
      if (y != puertaSiguienteNivel.position().y()) {
        self.agregarBorde(game.at(0, y))
      }
      if (y != puertaSiguienteNivel.position().y()) {
        self.agregarBorde(game.at(ancho, y))
      }
    })
  }

  method agregarBorde(posicion) {
    const borde = new BosqueSolido(tipoDeSolido = (1..4).anyOne(),position = posicion)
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

    if (game.hasVisual(entradaTienda)) {
      return base + [entradaTienda.position()]
    }
    return base
  }

  // Evalúa si una posición está libre de objetos fijos y de otros elementos ya generados
  method esPosicionValida(posicion) {
    return not self.posicionesProhibidas().contains(posicion)
           and game.getObjectsIn(posicion).isEmpty()
  }

  // Busca de forma recursiva hasta encontrar una posición totalmente válida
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
    // Calculamos los rangos dinámicamente según la dificultad 
    const minCaramelos = 2 + dificultad 
    const maxCaramelos = 4 + dificultad

    const minLadrones = 1 + ((dificultad - 1) / 2).truncate(0) 
    const maxLadrones = 2 + (dificultad / 2).truncate(0) 

    // Selecciona una cantidad al azar dentro de los nuevos rangos escalonados 
    const cantCaramelos = (minCaramelos..maxCaramelos).anyOne() 
    const cantLadrones = (minLadrones..maxLadrones).anyOne() 

    const contenidos = ["llave"] // Siempre hay una llave en el nivel, que se guarda en el inventario al encontrarla

    cantCaramelos.times({ _ => contenidos.add("caramelo") }) 
    cantLadrones.times({ _ => contenidos.add("ladron") }) 

    // El resto de los arbustos del nivel quedan vacíos (null) 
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
    managerDeEscenario.agregar(arbusto) }) 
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
      game.say(hermanos, "¡Llegaste al nivel final " + nivelMaximo.toString() + "!")
    }
  }

  method avanzarTrasTienda() {
    if (dificultad < nivelMaximo) {
      dificultad = dificultad + 1
      self.cargarNivelActual()
    } else {
      game.say(hermanos, "¡Llegaste al nivel final " + nivelMaximo.toString() + "!")
    }
  }

  method cargarNivelActual() {
    inventario.resetearLlave()
    generador.limpiarNivelAnterior()
    game.boardGround(fondos.anyOne())
    hermanos.position(game.at(1, 5))
    self.añadirObjetos()

    if (self.debeAparecerEntradaTienda() and not game.hasVisual(entradaTienda)) {
      game.addVisual(entradaTienda)
      game.say(hermanos, "¡Hay una entrada a la tienda!")
    } else {
      game.say(hermanos, "¡Avanzaste al nivel " + dificultad.toString() + "!")
    }
  }

  method debeAparecerEntradaTienda() {
    return (dificultad % 3 == 0) and (dificultad < nivelMaximo)
  }

  method añadirObjetos() {
    //const cantidad = dificultad * 2
    const cantidadArbustos = (dificultad * 3 + 4).min(18)

    //cantidad.times({ _ => generador.crearCarameloAleatoriamente() })
    //cantidad.times({ _ => generador.crearArbustoAleatoriamente() })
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
    if (not inventario.tieneLlave()) {
      game.say(hermanos, "¡La puerta está cerrada! Necesitamos encontrar la llave del nivel.")
    } else if (contadorDeCaramelos.cantidad() < 2) {
      game.say(hermanos, "¡Tenemos la llave, pero aún nos faltan caramelos para avanzar!")
    } else {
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

object vendedor {
  var property position = game.at(7, 6)
  var esperandoDecision = false
  method image() = "vendedor.png"
  method solido() = true

  method interactuar() {
    if (not esperandoDecision) {
      game.say(self, "¡Querés cambiar 2 caramelos por un super caramelo? Interactuá con los botones.")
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
      if (contadorDeCaramelos.cantidad() >= 2 and not inventario.estaLleno()) {
        inventario.consumirCaramelos(2)
        const nuevoSuper = new SuperCaramelo(position = game.at(6, 5), tipoDeSuperCaramelo = ferreroRocher)
        inventario.guardarSuperCaramelo(nuevoSuper)
        game.addVisual(nuevoSuper)
        game.say(self, "¡Trato hecho! Guardé tu super caramelo en el inventario.")
      } else if (contadorDeCaramelos.cantidad() >= 2 and inventario.estaLleno()) {
        game.say(self, "¡Tenés el inventario lleno! No podés sumar más super caramelos.")
      } else {
        game.say(self, "¡Necesitás al menos 2 caramelos para hacer el intercambio!")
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
    game.boardGround("fondoTienda.png")
    hermanos.position(game.at(2, 5))
    if (not game.hasVisual(vendedor)) {
      game.addVisual(vendedor)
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