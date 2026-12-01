import wollok.game.*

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