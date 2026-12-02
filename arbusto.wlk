import wollok.game.*
import ladron.*
import caramelos.*
import hermanos.*
import manager.*

class ArbustoRevisado inherits Visual {
  override method image() = "arbustoRevisado.png"
}

class Arbusto inherits Visual {
  const property tipoContenido = contenidoVacio

  override method image() = "arbusto.png"

  override method interactuar() {
    managerDeEscenario.remover(self)
    tipoContenido.revelarEn(self)
  }

  method colocarArbustoRevisado() {
    const revisado = new ArbustoRevisado(position = self.position())
    managerDeEscenario.agregar(revisado)
  }
}

object contenidoCaramelo {
  method revelarEn(arbusto) {
    arbusto.colocarArbustoRevisado()
    const nuevoCaramelo = new Caramelo(
      position = arbusto.position(),
      tipoDeCaramelo = [bonobom, tita].anyOne()
    )
    managerDeEscenario.agregar(nuevoCaramelo)
  }
}

object contenidoLadron {
  method revelarEn(arbusto) {
    const nuevoLadron = new Ladron(position = arbusto.position())
    managerDeEscenario.agregar(nuevoLadron)
    nuevoLadron.interactuar()
  }
}

object contenidoLlave {
  method revelarEn(arbusto) {
    arbusto.colocarArbustoRevisado()
    const nuevaLlave = new Llave(position = arbusto.position())
    managerDeEscenario.agregar(nuevaLlave)
  }
}

object contenidoVacio {
  method revelarEn(arbusto) {
    arbusto.colocarArbustoRevisado()
  }
}