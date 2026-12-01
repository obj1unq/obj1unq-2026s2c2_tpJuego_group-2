import wollok.game.*
import direccionesConSolidos.*
import caramelos.*
import ladronYArbusto.*
import juego.*
import manager.*
import pantallaDeInicio.*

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

  /*method guardarSuperCaramelo() {
    if (superCarameloActual != null) {
      inventario.guardarSuperCaramelo(superCarameloActual)
      superCarameloActual = null
    }
  }

  method cambiarDeSuperCaramelo(_superCarameloNuevo) {
    inventario.cambiarDeSuperCaramelo(_superCarameloNuevo, superCarameloActual)
    superCarameloActual = _superCarameloNuevo
  }*/
}

/*object inventario {
  var property superCaramelos = #{}
  var property caramelos = #{}
  const property maximo = 4
  var property image = "inventario.png"
  const property dueñoDelInventario = hermanos
  const property position = game.at(10, 6)
  var tieneLlave = false

  method guardarCaramelo(unTipo) {
    const existente = caramelos.findOrDefault({ entrada => entrada.tipo() == unTipo }, null)
    if (existente != null) {
      existente.sumar(1)
    } else {
      caramelos.add(new EntradaCaramelo(tipo = unTipo, cantidad = 1))
    }
  }

  method cantidadDeCaramelo(unTipo) {
    const existente = caramelos.findOrDefault({ entrada => entrada.tipo() == unTipo }, null)
    return if (existente != null) existente.cantidad() else 0
  }

  method totalCaramelos() {
    return caramelos.sum({ entrada => entrada.cantidad() })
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

  method resumenCaramelos() {
    if (caramelos.isEmpty()) {
      return "Sin caramelos"
    }
    return caramelos.map({ entrada => entrada.descripcion() }).join(", ")
  }

  method guardarSuperCaramelo(_superCaramelo) {
    if (self.estaLleno()) {
      self.error("¡El inventario de super caramelos está lleno!")
    }
    superCaramelos.add(_superCaramelo)
  }

  method superCarameloEnUso(_superCaramelo) {
    if (self.existeSuperCaramelo(_superCaramelo)) {
      superCaramelos.remove(_superCaramelo)
    } else {
      cartelPregunta.text("El super caramelo no está en el inventario para usarla")
    }
  }

  method superCarameloConConPoder(unPoder) {
    return superCaramelos.filter({ superCaramelo => superCaramelo.poder() == unPoder })
  }

  method cambiarDeSuperCaramelo(_superCarameloNuevo, _superCarameloViejo) {
    self.validarCambiarDeSuperCaramelo(_superCarameloNuevo)
    superCaramelos.remove(_superCarameloNuevo)
    if (_superCarameloViejo != null) {
      superCaramelos.add(_superCarameloViejo)
    }
  }

  method validarCambiarDeSuperCaramelo(_superCaramelo) {
    if (not self.existeSuperCaramelo(_superCaramelo)) {
      game.say(dueñoDelInventario, "El super caramelo pedido no está en el inventario")
    }
  }

  method existeSuperCaramelo(_superCaramelo) {
    return superCaramelos.contains(_superCaramelo)
  }

  method estaLleno() {
    return superCaramelos.size() >= maximo
  }

  method guardarLlave() { 
    tieneLlave = true game.say(dueñoDelInventario, "¡Encontré la llave del nivel!") 
  } 
  
  method tieneLlave() = tieneLlave 

  method resetearLlave(){ 
    tieneLlave = false 
  }
}*/

object inventario {
  var property superCaramelos = []
  var property caramelos = #{}
  const property maximo = 4
  var property image = "inventario.jpg"
  const property dueñoDelInventario = hermanos
  const property position = game.at(9, 9)
  var tieneLlave = false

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
    superCaramelos.add(_superCaramelo)
  }

  method usarSuperCaramelo(_superCaramelo) {
    if (superCaramelos.contains(_superCaramelo)) {
      superCaramelos.remove(_superCaramelo)
      _superCaramelo.usar()
    } else {
      game.say(dueñoDelInventario, "El super caramelo no está en el inventario.")
    }
  }

  method usarPrimerSuperCaramelo() {
    if (not superCaramelos.isEmpty()) {
      const unSuper = superCaramelos.first()
      superCaramelos.remove(unSuper)
      unSuper.usar()
    } else {
      game.say(dueñoDelInventario, "¡No tenés super caramelos en el inventario!")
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
}
object vidas {
  var cantDeVida = 7
  const property position = game.at(0, 9)

  method image() {
      return "vida-" + cantDeVida.toString() + ".png"
  }

  method ganarVida() { 
    cantDeVida = (cantDeVida + 1).min(7) 
  }

  method perderVida() {
    cantDeVida = (cantDeVida - 2).max(0)
    if (cantDeVida == 0) {
      pantallaGameOver.mostrar()
    }
  }

  method resetear() {
    cantDeVida = 7
  }
}

