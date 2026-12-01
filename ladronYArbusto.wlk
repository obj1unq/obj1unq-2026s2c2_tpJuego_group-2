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
      if (hermanos.puedeSaltearPregunta()) {
        hermanos.consumirSalteoPregunta()
        cartelPregunta.text("¡Tenías un Super Caramelo Escudo! Te dejó pasar sin preguntar.")
        hizoPregunta = true
        game.schedule(2500, { cartelPregunta.text("") })
      } else{
          self.hacerPregunta()}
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
        //self.robarCaramelo()
        //vidas.perderMediaVida()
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

class ArbustoRevisado inherits Visual {
  override method image() = "arbustoRevisado.png" // O el nombre de la imagen que tengas para la tierra/arbusto pisado
}

class Arbusto inherits Visual {
  const property tipoContenido = null 

  override method image() = "arbusto.png" 

  override method interactuar() {
    managerDeEscenario.remover(self)
    self.revelarContenido()
  }

  method revelarContenido() {
    if (tipoContenido == "caramelo") {
      self.colocarArbustoRevisado()
      const nuevoCaramelo = new Caramelo(
        position = self.position(), 
        tipoDeCaramelo = [bonobom, tita].anyOne()
      )
      managerDeEscenario.agregar(nuevoCaramelo)
    } else if (tipoContenido == "ladron") {
        const nuevoLadron = new Ladron(position = self.position())
        managerDeEscenario.agregar(nuevoLadron)
        nuevoLadron.interactuar()
      } else if (tipoContenido == "llave") {
          self.colocarArbustoRevisado()
          const nuevaLlave = new Llave(position = self.position())
          managerDeEscenario.agregar(nuevaLlave)
        } else {
            self.colocarArbustoRevisado()
          }
  }

  method colocarArbustoRevisado() {
    const revisado = new ArbustoRevisado(position = self.position())
    managerDeEscenario.agregar(revisado)
  }
}
