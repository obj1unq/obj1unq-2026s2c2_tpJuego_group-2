import wollok.game.*
import direccionesConSolidos.*
import juego.*
import caramelos.*
import hermanos.*
import manager.*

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
      self.hacerPregunta()
    }
  }

  method hacerPregunta() {
    esperandoRespuesta = true
    cartelPregunta.text(pregunta.texto())
    hermanos.conQuienHablo(self)
  }

  method responder(unaRespuesta) {
    if (esperandoRespuesta) {
      if (pregunta.esCorrecta(unaRespuesta)) {
        cartelPregunta.text("¡Rayos, es correcto! Te salvaste...")
      } else {
        self.robarCaramelo()
        vidas.perderMediaVida()
      }
      game.schedule(2000, { cartelPregunta.text("") })
      esperandoRespuesta = false
      hizoPregunta = true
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
    method solido() { return false }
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
  method solido() { return false }
  method realizar(unVisual) {
    game.say(unVisual, texto)
  }

  method identidad() = self.identity().toString()

  method esCorrecta(unaRespuesta) {
    return respuestaCorrecta == unaRespuesta
  }
}

class Arbusto inherits Visual { 
  const property tipoContenido = null // Puede ser "caramelo", "ladron" o null

  override method image() = "arbusto.png" 

  override method interactuar() { 
    managerDeEscenario.remover(self) 
    self.revelarContenido() 
  } 
  method revelarContenido() {  
    if (tipoContenido == "caramelo") { 
      const nuevoCaramelo = new Caramelo( position = self.position(), tipoDeCaramelo = [bonobom, tita].anyOne()) 
      managerDeEscenario.agregar(nuevoCaramelo) }
       else if (tipoContenido == "ladron") { 
        const nuevoLadron = new Ladron(position = self.position()) 
        managerDeEscenario.agregar(nuevoLadron) 
        nuevoLadron.interactuar() 
      }
      else if (tipoContenido == "llave") { 
        const nuevaLlave = new Llave(position = self.position()) 
        managerDeEscenario.agregar(nuevaLlave) } 
  } 
}
