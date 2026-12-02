import wollok.game.*
import caramelos.*
import hermanos.*
import manager.*
import arbusto.*

class Ladron inherits Visual {
  const pregunta = preguntasDisponibles.anyOne()
  var esperandoRespuesta = false
  var hizoPregunta = false

  override method image() = "arbusto-ladron.png"

  override method interactuar() {
    self.asaltarHermanos()
  }

  method asaltarHermanos() {
    if (not esperandoRespuesta and not hizoPregunta) {
      if (hermanos.puedeSaltearPregunta()) {
        hermanos.consumirSalteoPregunta()
        cartelPregunta.mostrar("cartel-correcto.png")
        hizoPregunta = true
        game.schedule(2500, { cartelPregunta.ocultar() })
      } else {
        self.hacerPregunta()
      }
    }
  }

  method hacerPregunta() {
    esperandoRespuesta = true
    cartelPregunta.mostrar(pregunta.imagen())
    hermanos.conQuienHablo(self)
    hermanos.bloquear()
  }

  method responder(unaRespuesta) {
    if (esperandoRespuesta) {
      if (pregunta.esCorrecta(unaRespuesta)) {
        cartelPregunta.mostrar("cartel-correcto.png")//"cartel-correcto.png")
      } else {
        cartelPregunta.mostrar("cartel-incorrecto.png")//"cartel-incorrecto.png")
        vidas.perderVida()
      }
      game.schedule(2000, { cartelPregunta.ocultar() })
      esperandoRespuesta = false
      hizoPregunta = true
      hermanos.desbloquear()
    }
  }
}

object cartelPregunta inherits Visual(position = game.at(5, 0)) { 
  var property image = "pregunta1.png"
  override method solido() = false

  method mostrar(nuevaImagen) {
    image = nuevaImagen
    if (not game.hasVisual(self)) { 
      game.addVisual(self)
    }
  }

  method ocultar() {
    if (game.hasVisual(self)) { 
    game.removeVisual(self) }
  }
}

const preguntasDisponibles = [ 
  new Pregunta(imagen = "pregunta1.png", respuestaCorrecta = "v"),
  new Pregunta(imagen = "pregunta2.png", respuestaCorrecta = "v"),
  new Pregunta(imagen = "pregunta3.png", respuestaCorrecta = "f"),
  new Pregunta(imagen = "pregunta4.png", respuestaCorrecta = "v"),
  new Pregunta(imagen = "pregunta5.png", respuestaCorrecta = "v"),
  new Pregunta(imagen = "pregunta6.png", respuestaCorrecta = "v"),
  new Pregunta(imagen = "pregunta7.png", respuestaCorrecta = "v"),
  new Pregunta(imagen = "pregunta8.png", respuestaCorrecta = "v"),
  new Pregunta(imagen = "pregunta9.png", respuestaCorrecta = "v"),
  new Pregunta(imagen = "pregunta10.png", respuestaCorrecta = "v"),
  new Pregunta(imagen = "pregunta11.png", respuestaCorrecta = "v"),
  new Pregunta(imagen = "pregunta12.png", respuestaCorrecta = "v"),
  new Pregunta(imagen = "pregunta13.png", respuestaCorrecta = "f"),
  new Pregunta(imagen = "pregunta14.png", respuestaCorrecta = "v"),
  new Pregunta(imagen = "pregunta15.png", respuestaCorrecta = "v"),
  new Pregunta(imagen = "pregunta16.png", respuestaCorrecta = "v"),
  new Pregunta(imagen = "pregunta17.png", respuestaCorrecta = "f"),
  new Pregunta(imagen = "pregunta18.png", respuestaCorrecta = "f"),
  new Pregunta(imagen = "pregunta19.png", respuestaCorrecta = "f"),
  new Pregunta(imagen = "pregunta20.png", respuestaCorrecta = "f")  
]

class Pregunta {
  const property imagen
  const property respuestaCorrecta
  method solido() = false

  method esCorrecta(unaRespuesta) {
    return respuestaCorrecta == unaRespuesta
  }
}