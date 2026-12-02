import wollok.game.*
import caramelos.*
import pantallas.*

object hermanos {
  var property position = game.at(3, 7)
  var property conQuienHablo = null
  var saltearPregunta = false
  var bloqueado = false
  
  method image() = "fantasmasboo.png"

  method estaBloqueado() = bloqueado

  method bloquear() { 
    bloqueado = true 
  }

  method desbloquear() { 
    bloqueado = false 
  }

  method activarSalteoPregunta() { 
    saltearPregunta = true
  }

  method puedeSaltearPregunta() = saltearPregunta

  method consumirSalteoPregunta() { 
    saltearPregunta = false
  }

  method mover(direccion) {
    if (not self.estaBloqueado()) {
      position = direccion.siguiente(position)
    }
  }

  method tienenCaramelos() {
    return contadorDeCaramelos.cantidad() >= 1
  }

  method responder(unaRespuesta) {
    if (conQuienHablo != null) {
      conQuienHablo.responder(unaRespuesta)
    }
  }

  method usarPrimerSuperCaramelo() { 
    inventario.usarPrimerSuperCaramelo() 
  }
}

object inventario {
  var property superCaramelos = []
  var property caramelos = #{}
  const property maximo = 4
  var property image = "inventario.png"
  const property dueñoDelInventario = hermanos
  const property position = game.at(6, 4)
  var tieneLlave = false

  method interactuar() {}

  method guardarCaramelo(unTipo) {
    const existente = caramelos.findOrDefault({ entrada => entrada.tipo() == unTipo }, null)
    if (existente != null) {
      existente.sumar(1)
    } else {
      caramelos.add(new EntradaCaramelo(tipo = unTipo, cantidad = 1))
    }
  }

  method consumirCaramelos(unaCantidad) {
    var restantesPorQuitar = unaCantidad
    caramelos.forEach({ entrada =>
      if (restantesPorQuitar > 0 and entrada.cantidad() > 0) {
        const aQuitar = entrada.cantidad().min(restantesPorQuitar)
        entrada.restar(aQuitar)
        restantesPorQuitar -= aQuitar
      }
    })
    caramelos = caramelos.filter({ entrada => entrada.cantidad() > 0 })
    contadorDeCaramelos.restarCantidad(unaCantidad)
  }

  method guardarSuperCaramelo(_superCaramelo) {
    if (self.estaLleno()) {
      self.error("¡El inventario de super caramelos está lleno!")
    }
    _superCaramelo.marcarRecolectado()
    self.quitarVisual(_superCaramelo)
    superCaramelos.add(_superCaramelo)
    self.actualizarPosiciones()
    game.addVisual(_superCaramelo)
  }

  method usarSuperCaramelo(_superCaramelo) {
    if (superCaramelos.contains(_superCaramelo)) {
      self.quitarVisual(_superCaramelo)
      superCaramelos.remove(_superCaramelo)
      self.actualizarPosiciones()
      _superCaramelo.usar()
    } else {
      game.say(dueñoDelInventario, "El super caramelo no está en el inventario.")
    }
  }

  method usarPrimerSuperCaramelo() {
    if (not superCaramelos.isEmpty()) {
      const unSuper = superCaramelos.first()
      self.usarSuperCaramelo(unSuper)
    } else {
      game.say(dueñoDelInventario, "¡No tenés super caramelos en el inventario!")
    }
  }

  method actualizarPosiciones() {
    var indice = 0
    superCaramelos.forEach({ unSuper =>
      unSuper.position(self.posicionSlot(indice))
      indice += 1
    })
  }

  method posicionSlot(indice) {
    return game.at(position.x() + indice, position.y())
  }

  method quitarVisual(_superCaramelo) {
    if (game.hasVisual(_superCaramelo)) {
      game.removeVisual(_superCaramelo)
    }
  }

  method estaLleno() {
    return superCaramelos.size() >= maximo
  }

  method guardarLlave() { 
    tieneLlave = true 
    game.say(dueñoDelInventario, "¡Encontré la llave del nivel!") 
  } 
  
  method tieneLlave() = tieneLlave 

  method resetearLlave() { 
    tieneLlave = false 
  }

  method resetear() {
    superCaramelos.forEach({ unSuper => self.quitarVisual(unSuper) })
    superCaramelos = []
    caramelos = #{}
    tieneLlave = false
  }
}

object vidas {
  var cantDeVida = 7
  const property position = game.at(0, 9)

  method cantDeVida() = cantDeVida

  method image() {
    return "vida-" + cantDeVida.toString() + ".png"
  }

  method ganarVida() { 
    cantDeVida = (cantDeVida + 1).min(7) 
  }

  method perderVida() {
    cantDeVida = (cantDeVida - 1).max(0)
    if (cantDeVida <= 1) {
      pantallaGameOver.mostrar()
    }
  }

  method resetear() {
    cantDeVida = 7
  }
}

