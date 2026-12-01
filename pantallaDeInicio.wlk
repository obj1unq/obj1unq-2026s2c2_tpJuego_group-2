import wollok.game.*
import juego.*
import hermanos.*

object botonStart {
  const property position = game.at(1, 1)
  method image() = "botonStart.png"
  method solido() = false
  method interactuar() {}
}

object pantallaInicio {
  var activa = true

  method estaActiva() = activa

  method mostrar() {
    activa = true
    game.cellSize(100)
    game.height(10)
    game.width(20)
    game.boardGround("3erfondo.gif")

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
    game.boardGround("gameOver.png")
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
    game.boardGround("pantallaVictoria.png") // Imagen festiva de victoria
    game.say(hermanos, "¡VICTORIA! Lograste escapar del bosque. Presioná R para jugar de nuevo.")
  }

  method cerrar() {
    activa = false
  }
}
