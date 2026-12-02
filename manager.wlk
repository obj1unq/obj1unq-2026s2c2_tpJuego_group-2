import wollok.game.*
import hermanos.*

object managerDeEscenario {
  const elementosActivos = #{}

  method agregar(elemento) {
    elementosActivos.add(elemento)
    game.addVisual(elemento)
  }

  method remover(elemento) {
    if (elementosActivos.contains(elemento)) {
      elementosActivos.remove(elemento)
    }
    if (game.hasVisual(elemento)) {
      game.removeVisual(elemento)
    }
  }

  method limpiarNivel() {
    elementosActivos.copy().forEach({ elemento =>
      self.remover(elemento)
    })
    hermanos.conQuienHablo(null)
  }
}

class Visual {
  const property position

  method image()
  method solido() = false
  method interactuar() {}
}