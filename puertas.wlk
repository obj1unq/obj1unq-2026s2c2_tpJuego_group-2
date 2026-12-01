import wollok.game.*
import manager.*
import hermanos.*
import administradorDeNiveles.*
import caramelos.*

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
    } else {
      game.say(hermanos, "¡Usamos la llave para avanzar al siguiente nivel!")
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