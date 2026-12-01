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
  const property position = game.at(19, 9)

  method text() = self.cantidad().toString() + " caramelos"
  method textColor() = "#ffffff"
  method textSize() = 100

  method sumarUnCaramelo() {
    cantidad += 1
  }

  method restarCaramelo() {
    cantidad = 0.max(cantidad - 1)
  }

  method restarCantidad(unaCantidad) {
    cantidad = 0.max(cantidad - unaCantidad)
  }

  method interactuar(){}
}


class SuperCaramelo inherits Visual {
  const property tipoDeSuperCaramelo
  var property poder = 10

  override method image() = "super-" + tipoDeSuperCaramelo.toString() + ".png"

  override method interactuar() {
  managerDeEscenario.remover(self)
  inventario.guardarSuperCaramelo(self)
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