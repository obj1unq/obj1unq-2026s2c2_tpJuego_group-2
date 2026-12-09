import wollok.game.*
import hermanos.*
import manager.*

object ferreroRocher {}
object bonobom {}
object tita {}

class Caramelo inherits Visual {
  const property tipoDeCaramelo
  var recolectado = false

  override method image() = "caramelo-" + tipoDeCaramelo.toString() + ".png"

  override method interactuar() {
    if (not recolectado) {
      recolectado = true
      inventario.guardar(self)
      contadorDeCaramelos.sumarUnCaramelo()
      game.schedule(500, { managerDeEscenario.remover(self) })
    }
  }

  method guardateEn(unInventario) {
    unInventario.guardarCaramelo(tipoDeCaramelo)
  }
}

object contadorDeCaramelos {
  var property cantidad = 0
  var caramelosDoblesRestantes = 0
  const property position = game.at(19, 9)

  method text() = self.cantidad().toString() + " caramelos"
  method textColor() = "#ffffff"
  method textSize() = 100

  method activarCaramelosDobles(cantidadCaramelos) {
    caramelosDoblesRestantes += cantidadCaramelos
  }

  method sumarUnCaramelo() {
    if (caramelosDoblesRestantes > 0) {
      cantidad += 2
      caramelosDoblesRestantes -= 1
    } else {
      cantidad += 1
    }
  }

  method restarCaramelo() {
    cantidad = 0.max(cantidad - 1)
  }

  method restarCantidad(unaCantidad) {
    cantidad = 0.max(cantidad - unaCantidad)
  }

  method resetear() {
    cantidad = 0
    caramelosDoblesRestantes = 0
  }

  method interactuar() {}
}

class SuperCaramelo inherits Visual {
  var recolectado = false

  method usar()

  method marcarRecolectado() {
    recolectado = true
  }

  override method interactuar() {
    if (not recolectado) {
      inventario.guardar(self)
      managerDeEscenario.remover(self)
    }
  }

  method guardateEn(unInventario) {
    unInventario.guardarSuperCaramelo(self)
  }
}

class SuperCarameloVida inherits SuperCaramelo {
  override method image() = "super-ferreroRocher.png"

  override method usar() {
    vidas.ganarVida()
    cartelAnuncio.mostrarPorTiempo("respuesta22.png", 3000)
  }
}

class SuperCarameloSalteador inherits SuperCaramelo {
  override method image() = "super-escudo.png"

  override method usar() {
    hermanos.activarSalteoPregunta()
    cartelAnuncio.mostrarPorTiempo("respuesta20.png", 3000)
  }
}

class SuperCarameloDoble inherits SuperCaramelo {
  override method image() = "super-doble.png"

  override method usar() {
    contadorDeCaramelos.activarCaramelosDobles(10)
    cartelAnuncio.mostrarPorTiempo("respuesta21.png", 3000)
  }
}

class EntradaCaramelo {
  const property tipo
  var property cantidad = 1

  method sumar(unaCantidad) {
    cantidad += unaCantidad
  }

  method restar(unaCantidad) {
    cantidad = 0.max(cantidad - unaCantidad)
  }

  method descripcion() = tipo.toString() + ": " + cantidad.toString()
}

class Llave inherits Visual {
  var recolectada = false

  override method image() = "llave.png"

  override method interactuar() {
    if (not recolectada) {
      inventario.guardar(self)
      recolectada = true
      game.schedule(500, { managerDeEscenario.remover(self) })
    }
  }

  method guardateEn(unInventario) {
    unInventario.guardarLlave()
  }
}