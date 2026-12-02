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

object entradaTienda inherits PuertaSiguienteNivel(position = game.at(18, 5)) {
  override method image() = "entradaSalidaTienda.png"

  override method interactuar() {
    if (not inventario.tieneLlave()) {
      game.say(hermanos, "¡La tienda está cerrada! Necesitamos encontrar la llave del nivel.")
    } else {
      game.say(hermanos, "¡Usamos la llave para entrar a la tienda!")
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
        const nuevoSuper = generador.crearSuperCarameloAleatorio(inventario.position())
        inventario.guardarSuperCaramelo(nuevoSuper)
        game.say(self, "¡Trato hecho! Guardé tu super caramelo en el inventario (presiona U para usarlo).")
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