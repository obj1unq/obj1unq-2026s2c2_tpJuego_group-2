import wollok.game.*
import manager.*
import hermanos.*
import caramelos.*
import generador.*
import puertas.*
import administradorDeNiveles.*
import pantallas.*

class Boton inherits Visual {
  override method solido() = false
}

object botonAceptar inherits Boton(position = game.at(6, 6)) {
  override method image() = "botonAceptar.png"
  override method interactuar() {
    vendedor.aceptarIntercambio()
  }
}

object botonRechazar inherits Boton(position = game.at(8, 6)) {
  override method image() = "botonRechazar.png"
  override method interactuar() {
    vendedor.rechazarIntercambio()
  }
}

object entradaTienda inherits PuertaSiguienteNivel(position = game.at(16, 6)) {
  override method image() = "entradaSalidaTienda.png"

  override method posicionesProhibidas() = [self.position()]

  override method interactuar() {
    self.validarEntrar()
    inventario.resetearLlave()
    tienda.entrar()
  }

  method validarEntrar() {
    if (not inventario.tieneLlave()) {
      self.error("¡La puerta está cerrada! Necesitamos encontrar la llave del nivel.")
    }
  }
}

object salidaTienda inherits Visual(position = game.at(1, 1)) {
  override method image() = "entradaSalidaTienda.png"
  override method solido() = false

  override method interactuar() {
    tienda.salir()
  }
}

object exhibidorSuperCaramelo inherits Visual(position = game.at(7, 5)) {
  override method image() = "super-ferreroRocher.png"
  override method solido() = false

  override method interactuar() {
    vendedor.interactuar()
  }
}

object vendedor inherits Visual(position = game.at(7, 6)) {
  var property estado = listoParaOfrecer

  override method image() = "vendedor.png"
  override method solido() = true

  method botones() = [botonAceptar, botonRechazar]

  override method interactuar() {
    estado.interactuar(self)
  }

  method aceptarIntercambio() {
    estado.aceptar(self)
  }

  method rechazarIntercambio() {
    estado.rechazar(self)
  }

  method ofrecerIntercambio() {
    cartelAnuncio.mostrarPorTiempo("respuesta8.png", 3000)
    tienda.mostrarVisuales(self.botones())
  }

  method ocultarBotones() {
    estado = listoParaOfrecer
    tienda.ocultarVisuales(self.botones())
  }

  method concretarCanje() {
    self.validarCanje()
    inventario.consumirCaramelos(4)
    const nuevoSuper = generador.crearSuperCarameloAleatorio(inventario.position())
    inventario.guardarSuperCaramelo(nuevoSuper)
    cartelAnuncio.mostrarPorTiempo("respuesta9.png", 3000)
  }

  method validarCanje() {
    if (not self.tieneCaramelosSuficientes()) {
      self.error("No tenés suficientes caramelos (necesitás 4)")
    }
    if (inventario.estaLleno()) {
      self.error("El inventario de súper caramelos está lleno")
    }
  }

  method tieneCaramelosSuficientes() = contadorDeCaramelos.cantidad() >= 4
}

object listoParaOfrecer {
  method interactuar(_vendedor) {
    _vendedor.ofrecerIntercambio()
    _vendedor.estado(esperandoDecision)
  }

  method aceptar(_vendedor) {
    _vendedor.error("Todavía no te ofrecí ningún intercambio")
  }

  method rechazar(_vendedor) {
    _vendedor.error("Todavía no te ofrecí ningún intercambio")
  }
}

object esperandoDecision {
  method interactuar(_vendedor) {
    _vendedor.error("Elegí aceptar o rechazar el intercambio")
  }

  method aceptar(_vendedor) {
    _vendedor.ocultarBotones()
    _vendedor.concretarCanje()
  }

  method rechazar(_vendedor) {
    _vendedor.ocultarBotones()
    cartelAnuncio.mostrarPorTiempo("respuesta12.png", 3000)
  }
}

object tienda {
  method elementos() = [vendedor, exhibidorSuperCaramelo, salidaTienda]

  method puertas() = [puertaSiguienteNivel, puertaNivelAnterior]

  method entrar() {
    cartelAnuncio.mostrarPorTiempo("respuesta7.png", 2000)
    generador.limpiarNivelAnterior()
    self.ocultarVisuales(self.puertas())
    fondoVisual.imagenActual("tienda.png")
    hermanos.position(game.at(2, 5))
    self.mostrarVisuales(self.elementos())
  }

  method salir() {
    vendedor.ocultarBotones()
    self.ocultarVisuales(self.elementos())
    administradorDeNiveles.avanzarTrasTienda()
  }

  method mostrarVisuales(visuales) {
    visuales
      .filter({ visual => not game.hasVisual(visual) })
      .forEach({ visual => game.addVisual(visual) })
  }

  method ocultarVisuales(visuales) {
    visuales
      .filter({ visual => game.hasVisual(visual) })
      .forEach({ visual => game.removeVisual(visual) })
  }
}