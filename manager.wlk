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
    cartelAnuncio.ocultar()
  }
}

class Visual {
  var property position

  method image()
  method solido() = false
  method interactuar() {}
}

object cartelAnuncio inherits Visual(position = game.at(5, 0)) {
  var property image = "pregunta1.png" 
  
  override method solido() = false
  
  method mostrar(nuevaImagen) { 
    image = nuevaImagen 
    if (not game.hasVisual(self)) { 
      game.addVisual(self) } 
  } 
  
  method mostrarPorTiempo(nuevaImagen, tiempoMs) { 
    self.mostrar(nuevaImagen) 
    game.schedule(tiempoMs, { self.ocultar() }) 
  } 
  
  method ocultar() { 
    if (game.hasVisual(self)) { 
      game.removeVisual(self) } 
  } 
}

object cartelPregunta { 
  method position() = cartelAnuncio.position() 
  method position(pos) { cartelAnuncio.position(pos) } 
  method image() = cartelAnuncio.image() 
  method mostrar(img) { cartelAnuncio.mostrar(img) } 
  method mostrarPorTiempo(img, ms) { cartelAnuncio.mostrarPorTiempo(img, ms) } 
  method ocultar() { cartelAnuncio.ocultar() } 
}