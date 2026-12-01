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
        cartelPregunta.text("¡Tenías un Super Caramelo Escudo! Te dejó pasar sin preguntar.")
        hizoPregunta = true
        game.schedule(2500, { cartelPregunta.text("") })
      } else {
        self.hacerPregunta()
      }
    }
  }

  method hacerPregunta() {
    esperandoRespuesta = true
    cartelPregunta.text(pregunta.texto())
    hermanos.conQuienHablo(self)
    hermanos.bloquear()
  }

  method responder(unaRespuesta) {
    if (esperandoRespuesta) {
      if (pregunta.esCorrecta(unaRespuesta)) {
        cartelPregunta.text("¡Rayos, es correcto! Te salvaste...")
      } else {
        vidas.perderVida()
      }
      game.schedule(2000, { cartelPregunta.text("") })
      esperandoRespuesta = false
      hizoPregunta = true
      hermanos.desbloquear()
    }
  }

  method robarCaramelo() {
    if (hermanos.tienenCaramelos()) {
      contadorDeCaramelos.restarCaramelo()
      cartelPregunta.text("¡Incorrecto! ¡Te robé un caramelo muajaja!")
    } else {
      cartelPregunta.text("¡Incorrecto! ¡No tienes caramelos para robar!")
    }
  }
}

object cartelPregunta { 
  var property position = game.at(0, 0)
  var property text = "" 
  method textColor() = "#ffffff" 
  method textSize() = 100
  method solido() = false
}

const preguntasDisponibles = [ 
  new Pregunta(texto = "¿El sol es una estrella? (Presiona V o F)", respuestaCorrecta = "v"),  
  new Pregunta(texto = "¿2 + 2 = 4? (Presiona V o F)", respuestaCorrecta = "v"),  
  new Pregunta(texto = "¿Los peces vuelan? (Presiona V o F)", respuestaCorrecta = "f"), 
  new Pregunta(texto = "¿Wollok es un lenguaje de objetos? (Presiona V o F)", respuestaCorrecta = "v"), 
  new Pregunta(texto = "¿La luna es de queso? (Presiona V o F)", respuestaCorrecta = "f") 
]

class Pregunta {
  const property texto
  const property respuestaCorrecta
  method solido() = false

  method esCorrecta(unaRespuesta) {
    return respuestaCorrecta == unaRespuesta
  }
}