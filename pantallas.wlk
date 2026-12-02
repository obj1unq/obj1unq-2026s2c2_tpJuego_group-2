import wollok.game.*
import manager.*
import generador.*
import hermanos.*

object fondoVisual inherits Visual(position = game.at(0, 0)) { 
  var property imagenActual = game.boardGround("1erfondo.gif") 
  override method image() = imagenActual 
  override method solido() = false 
}
object botonStart inherits Visual(position = game.at(1, 1)) {
  override method image() = "botonStart.png"
  override method solido() = false
}

object pantallaInicio {
  var activa = true

  method estaActiva() = activa

  method mostrar() {
    activa = true
    game.cellSize(100)
    game.height(10)
    game.width(20)

    fondoVisual.imagenActual("3erfondo.gif")

    if (not game.hasVisual(botonStart)) {
      game.addVisual(botonStart)
    }
  }

  method cerrar() {
    activa = false
    if (game.hasVisual(botonStart)) {
      game.removeVisual(botonStart)
    }
  }
}

object pantallaGameOver {
  var activa = false

  method estaActiva() = activa

  method mostrar() {
    activa = true
    generador.limpiarNivelAnterior()
    fondoVisual.imagenActual("gameover.png")
    game.say(hermanos, "¡Game Over! Te quedaste sin vidas. Presioná R para reiniciar.")
  }

  method cerrar() {
    activa = false
  }
}

object pantallaVictoria {
  var activa = false

  method estaActiva() = activa

  method mostrar() {
    activa = true
    generador.limpiarNivelAnterior()
    fondoVisual.imagenActual("youwin.png")
    game.say(hermanos, "¡VICTORIA! Lograste escapar del bosque. Presioná R para jugar de nuevo.")
  }

  method cerrar() {
    activa = false
  }
}