import wollok.game.*
import caramelos.*
import pantallas.*
import manager.*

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
  const property maximo = 3
  const property dueñoDelInventario = hermanos
  const property position = game.at(0, 0)
  var estadoLlave = sinLlave

  method solido() = false
  method interactuar() {}

  method image() = "inventario" + superCaramelos.size().toString() + ".png"

  method guardar(unItem) {
    unItem.guardateEn(self)
  }

  method guardarCaramelo(unTipo) {
    self.asegurarEntradaPara(unTipo)
    self.entradaDe(unTipo).sumar(1)
  }

  method asegurarEntradaPara(unTipo) {
    if (not self.tieneEntradaPara(unTipo)) {
      self.agregarEntradaPara(unTipo)
    }
  }

  method agregarEntradaPara(unTipo) {
    caramelos.add(new EntradaCaramelo(tipo = unTipo, cantidad = 0))
  }

  method tieneEntradaPara(unTipo) =
    caramelos.any({ entrada => entrada.tipo() == unTipo })

  method entradaDe(unTipo) =
    caramelos.find({ entrada => entrada.tipo() == unTipo })

  method totalCaramelos() =
    caramelos.sum({ entrada => entrada.cantidad() })

  method consumirCaramelos(unaCantidad) {
    self.validarConsumirCaramelos(unaCantidad)
    self.descontarDeEntradas(unaCantidad)
    self.limpiarEntradasVacias()
    contadorDeCaramelos.restarCantidad(unaCantidad)
  }

  method validarConsumirCaramelos(unaCantidad) {
    if (not self.tieneCaramelosSuficientes(unaCantidad)) {
      self.error("No tenés suficientes caramelos")
    }
  }

  method tieneCaramelosSuficientes(unaCantidad) =
    self.totalCaramelos() >= unaCantidad

  method descontarDeEntradas(unaCantidad) {
    caramelos.fold(unaCantidad, { restantes, entrada =>
      self.descontarDeEntrada(entrada, restantes)
    })
  }

  method descontarDeEntrada(entrada, restantes) {
    const aQuitar = self.cantidadADescontarDe(entrada, restantes)
    entrada.restar(aQuitar)
    return restantes - aQuitar
  }

  method cantidadADescontarDe(entrada, restantes) =
    entrada.cantidad().min(restantes)

  method limpiarEntradasVacias() {
    caramelos = caramelos.filter({ entrada => entrada.cantidad() > 0 })
  }

  method guardarSuperCaramelo(_superCaramelo) {
    self.validarGuardarSuperCaramelo()
    _superCaramelo.marcarRecolectado()
    self.quitarVisual(_superCaramelo)
    superCaramelos.add(_superCaramelo)
    self.actualizarPosiciones()
  }

  method validarGuardarSuperCaramelo() {
    if (self.estaLleno()) {
      self.error("respuesta6.png")
    }
  }

  method estaLleno() = superCaramelos.size() >= maximo

  method usarSuperCaramelo(_superCaramelo) {
    self.validarUsarSuperCaramelo(_superCaramelo)
    superCaramelos.remove(_superCaramelo)
    self.actualizarPosiciones()
    _superCaramelo.usar()
  }

  method validarUsarSuperCaramelo(_superCaramelo) {
    if (not self.tieneSuperCaramelo(_superCaramelo)) {
      self.error("respuesta5.png")
    }
  }

  method tieneSuperCaramelo(_superCaramelo) =
    superCaramelos.contains(_superCaramelo)

  method usarPrimerSuperCaramelo() {
    self.validarUsarPrimerSuperCaramelo()
    self.usarSuperCaramelo(superCaramelos.first())
  }

  method validarUsarPrimerSuperCaramelo() {
    if (not self.haySuperCaramelos()) {
      self.error("respuesta5.png")
    }
  }

  method haySuperCaramelos() = not superCaramelos.isEmpty()

  method actualizarPosiciones() {
    superCaramelos.fold(0, { indice, unSuper =>
      self.ubicarEnSlot(unSuper, indice)
      indice + 1
    })
  }

  method ubicarEnSlot(unSuper, indice) {
    unSuper.position(self.posicionSlot(indice))
  }

  method posicionSlot(indice) =
    game.at(position.x() + indice, position.y())

  method quitarVisual(_superCaramelo) {
    if (self.estaEnTablero(_superCaramelo)) {
      game.removeVisual(_superCaramelo)
    }
  }

  method estaEnTablero(unVisual) = game.hasVisual(unVisual)

  method quitarVisuales() {
    self.superCaramelosVisibles().forEach({ unSuper => game.removeVisual(unSuper) })
  }

  method superCaramelosVisibles() =
    superCaramelos.filter({ unSuper => self.estaEnTablero(unSuper) })

  method guardarLlave() {
    estadoLlave.guardarEn(self)
  }

  method tieneLlave() = estadoLlave.tieneLlave()

  method asignarLlave(_estadoLlave) {
    estadoLlave = _estadoLlave
  }

  method validarLlave() {
    estadoLlave.validarQueTieneLlave()
  }

  method resetearLlave() {
    estadoLlave = sinLlave
  }

  method resetear() {
    self.quitarVisuales()
    self.vaciarSuperCaramelos()
    self.vaciarCaramelos()
    self.resetearLlave()
  }

  method vaciarSuperCaramelos() {
    superCaramelos = []
  }

  method vaciarCaramelos() {
    caramelos = #{}
  }
}

object sinLlave {
  method tieneLlave() = false

  method guardarEn(unInventario) {
    unInventario.asignarLlave(conLlave)
    cartelAnuncio.mostrarPorTiempo("respuesta4.png", 3000)
  }

  method validarQueTieneLlave() {
    self.error("¡La puerta está cerrada! Necesitamos encontrar la llave del nivel.")
  }
}

object conLlave {
  method tieneLlave() = true

  method guardarEn(unInventario) {
    self.error("Ya tenés la llave de este nivel")
  }

  method validarQueTieneLlave() {}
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