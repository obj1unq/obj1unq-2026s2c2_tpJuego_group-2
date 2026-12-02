import wollok.game.*
import manager.*
import generador.*
import hermanos.*

object fondoVisual inherits Visual(position = game.at(0, 0)) {
  var property imagenActual = "1erfondo.gif"
  override method image() = imagenActual
  override method solido() = false
}

object botonStart inherits Visual(position = game.at(1, 1)) {
  override method image() = "botonStart.png"
  override method solido() = false
}

class Pantalla {
  var activa = false

  method estaActiva() = activa

  method imagenFondo()

  method mostrar() {
    activa = true
    fondoVisual.imagenActual(self.imagenFondo())
    self.prepararEscenario()
  }

  method prepararEscenario() {
    generador.limpiarNivelAnterior()
  }

  method cerrar() {
    activa = false
  }
}

object pantallaInicio inherits Pantalla(activa = true) {
  override method imagenFondo() = "3erfondo.gif"

  override method prepararEscenario() {
    game.cellSize(100)
    game.height(10)
    game.width(20)

    if (not game.hasVisual(fondoVisual)) {
      game.addVisual(fondoVisual)
    }
    if (not game.hasVisual(botonStart)) {
      game.addVisual(botonStart)
    }
  }

  override method cerrar() {
    super()
    if (game.hasVisual(botonStart)) {
      game.removeVisual(botonStart)
    }
  }
}

object pantallaGameOver inherits Pantalla {
  override method imagenFondo() = "gameover.png"
}

object pantallaVictoria inherits Pantalla {
  override method imagenFondo() = "youwin.png"
}