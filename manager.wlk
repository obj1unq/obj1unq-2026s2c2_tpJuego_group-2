import wollok.game.*
import juego.*
import direccionesConSolidos.*
import ladronYArbusto.*
import caramelos.*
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
    // Hacemos una copia o recorremos para remover uno por uno sin romper la iteración
    elementosActivos.copy().forEach({ elemento =>
      self.remover(elemento)
    })
    // Soltamos cualquier referencia que haya quedado apuntando a un ladrón del nivel anterior
    hermanos.conQuienHablo(null)
  }
}