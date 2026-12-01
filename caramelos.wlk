import wollok.game.*
import direccionesConSolidos.*
import juego.*
import ladronYArbusto.*
import hermanos.*
import manager.*

class Visual {
  const property position

  method image()
  method solido() = false
  method interactuar() {}
  
}

class Caramelo inherits Visual {
  const property tipoDeCaramelo
  var recolectado = false

  override method image() = "caramelo-" + tipoDeCaramelo.toString() + ".png"
  
  override method interactuar() {
    if (not recolectado){ 
      recolectado = true 
      inventario.guardarCaramelo(tipoDeCaramelo) 
      contadorDeCaramelos.sumarUnCaramelo() 
      game.schedule(500, { managerDeEscenario.remover(self) }) 
    }
  }
}
object ferreroRocher {}
object bonobom {}
object tita {}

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

  method interactuar(){}
}


class SuperCaramelo inherits Visual {
  var recolectado = false

  method usar()

  override method interactuar() {
    if (not recolectado) {
      recolectado = true
      inventario.guardarSuperCaramelo(self)
      game.schedule(500, { managerDeEscenario.remover(self) })
    }
  }
}

class SuperCarameloVida inherits SuperCaramelo {
  override method image() = "super-ferreroRocher.png"

  override method usar() {
    vidas.ganarVida()
    game.say(hermanos, "¡Usaste Super Caramelo de Vida! (+1 vida)")
  }
}

class SuperCarameloSalteador inherits SuperCaramelo {
  override method image() = "super-escudo.png"

  override method usar() {
    hermanos.activarSalteoPregunta()
    game.say(hermanos, "¡Escudo activo! Saltearemos la próxima pregunta del ladrón.")
  }
}

class SuperCarameloDoble inherits SuperCaramelo {
  override method image() = "super-doble.png"

  override method usar() {
    contadorDeCaramelos.activarCaramelosDobles(10)
    game.say(hermanos, "¡Potenciador activo! Los próximos 10 caramelos valen doble.")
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
  override method image() = "llave.jpg" 
  override method interactuar() { 
    if (not recolectada) { 
      recolectada = true 
      inventario.guardarLlave() 
      game.schedule(500, { managerDeEscenario.remover(self) }) 
    }
  } 
}