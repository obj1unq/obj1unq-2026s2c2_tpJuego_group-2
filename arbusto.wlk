import wollok.game.*
import ladron.*
import caramelos.*
import hermanos.*
import manager.*

class ArbustoRevisado inherits Visual {
  override method image() = "arbustoRevisado.png"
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