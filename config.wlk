import wollok.game.*
import caramelos.*
import hermanos.*
import ladron.*
import arbusto.*
import direccionesConSolidos.*
import manager.*
import generador.*
import administradorDeNiveles.*
import tienda.*
import pantallas.*

object config {
  const musicaFondo = game.sound("musica_general.mp3")

  method prepararMusica() {
    musicaFondo.shouldLoop(true)
    musicaFondo.volume(0.5)
  }

  method iniciarJuego() {
    if (pantallaInicio.estaActiva()) {
      pantallaInicio.cerrar()
      hermanos.desbloquear()
      administradorDeNiveles.resetearTotalCaramelos()
      self.cargarEscenarioInicial()
    }
  }

  method reiniciarJuego() {
    pantallaGameOver.cerrar()
    pantallaVictoria.cerrar()
    vidas.resetear()
    hermanos.desbloquear()
    contadorDeCaramelos.resetear()
    inventario.resetear()
    administradorDeNiveles.dificultad(1)
    administradorDeNiveles.resetearTotalCaramelos()
    
    self.cargarEscenarioInicial()
  }


  method cargarEscenarioInicial() {
    if (not musicaFondo.played()) { musicaFondo.play() }
    generador.generarBosqueSolido()

    if (not game.hasVisual(fondoVisual)) { game.addVisual(fondoVisual) }
    if (not game.hasVisual(vidas)) { game.addVisual(vidas) } 
    if (not game.hasVisual(contadorDeCaramelos)) { game.addVisual(contadorDeCaramelos) } 
    if (not game.hasVisual(inventario)) { game.addVisual(inventario) }

    administradorDeNiveles.cargarNivelActual()

    if (not game.hasVisual(hermanos)){
        game.onCollideDo(hermanos,
        { algoColisionado => algoColisionado.interactuar() }
        )
        game.addVisual(hermanos)
    }
  }
  method cargarInicio () {
    keyboard.enter().onPressDo({ 
        if (pantallaInicio.estaActiva()) { 
            self.iniciarJuego() 
            } else { cartelAnuncio.ocultar() }
    })
  }
  method reiniciarTecla (){
    keyboard.r().onPressDo({ 
      if (pantallaGameOver.estaActiva() or pantallaVictoria.estaActiva()) {
        self.reiniciarJuego() 
      }
    })
  }

  method atajoPantalla(atajos) {
     atajos.forEach({ par =>
      par.get(0).onPressDo({
        if (not pantallaInicio.estaActiva() and 
            not pantallaGameOver.estaActiva() and
            not pantallaVictoria.estaActiva()) {
          par.get(1).apply()
        }
      })
    })
  }
  method teclas() {
   
    self.cargarInicio ()
    self.reiniciarTecla ()



    const atajos = [
      [keyboard.w(), { hermanos.mover(arriba) }],
      [keyboard.s(), { hermanos.mover(abajo) }],
      [keyboard.a(), { hermanos.mover(izquierda) }],
      [keyboard.d(), { hermanos.mover(derecha) }],
      [keyboard.v(), { hermanos.responder("v") }],
      [keyboard.f(), { hermanos.responder("f") }],
      [keyboard.y(), { vendedor.aceptarIntercambio() }],
      [keyboard.n(), { vendedor.rechazarIntercambio() }],
      [keyboard.u(), { hermanos.usarPrimerSuperCaramelo() }],
      [keyboard.k(), { administradorDeNiveles.irAlNivelFinal() }],
      [keyboard.t(), { administradorDeNiveles.irATienda() }]
    ]
    
    self.atajoPantalla(atajos)
    
  }
}