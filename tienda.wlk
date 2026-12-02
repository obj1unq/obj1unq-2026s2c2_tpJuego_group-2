import wollok.game.*
import manager.*
import hermanos.*
import caramelos.*
import generador.*
import puertas.*
import administradorDeNiveles.*
import pantallas.*

class Boton inherits Visual {
  override method solido() = false
}

object botonAceptar inherits Boton(position = game.at(6, 6)) {
  override method image() = "botonAceptar.png"
  override method interactuar() {
    vendedor.aceptarIntercambio()
  }
}

object botonRechazar inherits Boton(position = game.at(8, 6)) {
  override method image() = "botonRechazar.png"
  override method interactuar() {
    vendedor.rechazarIntercambio()
  }
}

object entradaTienda inherits PuertaSiguienteNivel(position = game.at(16, 6)) {
  override method image() = "entradaSalidaTienda.png"

  override method posicionesProhibidas() = [self.position()]

  override method interactuar() {
    if (not inventario.tieneLlave()) {
      cartelAnuncio.mostrarPorTiempo("¡La puerta está cerrada! Necesitamos encontrar la llave del nivel.", 3000)
    } else {
      inventario.resetearLlave()
      tienda.entrar()
    }
  }
}

object salidaTienda inherits Visual(position = game.at(1, 1)) {
  override method image() = "entradaSalidaTienda.png"
  override method solido() = false

  override method interactuar() {
    tienda.salir()
  }
}

object exhibidorSuperCaramelo inherits Visual(position = game.at(7, 5)) {
  override method image() = "super-ferreroRocher.png"
  override method solido() = false

  override method interactuar() {
    vendedor.interactuar()
  }
}

object vendedor inherits Visual(position = game.at(7, 6)) {
  var esperandoDecision = false

  override method image() = "vendedor.png"
  override method solido() = true

  override method interactuar() {
    if (not esperandoDecision) {
      cartelAnuncio.mostrarPorTiempo("respuesta8.png", 3000)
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
      if (contadorDeCaramelos.cantidad() >= 4 and not inventario.estaLleno()) {
        inventario.consumirCaramelos(4)
        const nuevoSuper = generador.crearSuperCarameloAleatorio(inventario.position())
        inventario.guardarSuperCaramelo(nuevoSuper)
        cartelAnuncio.mostrarPorTiempo("respuesta9.png", 3000)
      } else if (contadorDeCaramelos.cantidad() >= 4 and inventario.estaLleno()) {
        cartelAnuncio.mostrarPorTiempo("respuesta10.png", 3000)
      } else {
        cartelAnuncio.mostrarPorTiempo("respuesta11.png", 3000)
      }
    }
  }

  method rechazarIntercambio() {
    if (esperandoDecision) {
      self.ocultarBotones()
      cartelAnuncio.mostrarPorTiempo("respuesta12.png", 3000)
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
    cartelAnuncio.mostrarPorTiempo("respuesta7.png", 2000)
    generador.limpiarNivelAnterior()
    if (game.hasVisual(puertaSiguienteNivel)) {
      game.removeVisual(puertaSiguienteNivel)
    }
    if (game.hasVisual(puertaNivelAnterior)) {
      game.removeVisual(puertaNivelAnterior)
    }

    fondoVisual.imagenActual("tienda.png")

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