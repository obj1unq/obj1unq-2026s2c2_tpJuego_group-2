import wollok.game.*
import caramelos.*
import hermanos.*
import manager.*
import arbusto.*

class Ladron inherits Visual {
  const pregunta = preguntasDisponibles.anyOne()
  var property estado = listoParaAsaltar

  override method image() = "arbusto-ladron.png"

  override method interactuar() {
    self.asaltarHermanos()
  }

  method asaltarHermanos() {
    estado.asaltar(self)
  }

  method responder(unaRespuesta) {
    estado.responder(self, unaRespuesta)
  }

  method saltearPregunta() {
    hermanos.consumirSalteoPregunta()
    cartelPregunta.mostrar("respuesta1.png")
    game.schedule(2500, { cartelPregunta.ocultar() })
  }

  method hacerPregunta() {
    cartelPregunta.mostrar(pregunta.imagen())
    hermanos.conQuienHablo(self)
    hermanos.bloquear()
  }

  method evaluarRespuesta(unaRespuesta) {
    if (pregunta.esCorrecta(unaRespuesta)) {
      cartelPregunta.mostrar("respuesta1.png")
    } else {
      cartelPregunta.mostrar("respuesta2.png")
      vidas.perderVida()
    }
    game.schedule(2000, { cartelPregunta.ocultar() })
    hermanos.desbloquear()
  }
}

object listoParaAsaltar {
  method asaltar(ladron) {
    if (hermanos.puedeSaltearPregunta()) {
      ladron.saltearPregunta()
      ladron.estado(asaltoFinalizado)
    } else {
      ladron.hacerPregunta()
      ladron.estado(esperandoRespuesta)
    }
  }

  method responder(ladron, unaRespuesta) {
  }
}

object esperandoRespuesta {
  method asaltar(ladron)  {

  }

  method responder(ladron, unaRespuesta) {
    ladron.evaluarRespuesta(unaRespuesta)
    ladron.estado(asaltoFinalizado)
  }
}

object asaltoFinalizado {
  method asaltar(ladron) {
  }

  method responder(ladron, unaRespuesta) {
   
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