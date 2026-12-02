import wollok.game.*
import manager.*
import hermanos.*
import administradorDeNiveles.*
import caramelos.*

class Puerta inherits Visual {
  override method image() = "puerta.png"
  override method solido() = false

  method rangoX() = 0..0 
  method rangoY() = 0..0

  method posicionesProhibidas() {
    return self.rangoX().flatMap({ dx =>
      self.rangoY().map({ dy =>
        game.at(self.position().x() + dx, self.position().y() + dy)
      })
    })
  }
}

class PuertaSiguienteNivel inherits Puerta {

  override method rangoX() = -3..0 
  override method rangoY() = -1..1

  override method interactuar() {
      if (not inventario.tieneLlave()) {
      game.say(hermanos, "¡La puerta está cerrada! Necesitamos encontrar la llave del nivel.")
    } else {
      game.say(hermanos, "¡Usamos la llave para avanzar al siguiente nivel!")
      inventario.resetearLlave()
      administradorDeNiveles.pasarASiguienteNivel()
    }
  }
}

class PuertaNivelAnterior inherits Puerta {

  override method rangoX() = 0..3
  override method rangoY() = -1..1
  
  override method interactuar() {
    game.say(hermanos, "¡No podemos volver al nivel anterior! Debemos seguir adelante.")
  }
}

object puertaSiguienteNivel inherits PuertaSiguienteNivel(position = game.at(18, 5)) {}
object puertaNivelAnterior inherits PuertaNivelAnterior(position = game.at(0, 5)) {}