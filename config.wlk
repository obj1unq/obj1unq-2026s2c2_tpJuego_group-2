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
      self.configurarEscenario()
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
    
    self.configurarEscenario()
    self.cargarEscenarioInicial()
  }

  method configurarEscenario() {
    game.boardGround(administradorDeNiveles.fondoSegunNivel())
    cartelPregunta.position(game.at(((game.width() - 1) / 2).truncate(0), 0))
    musicaFondo.play()
  }

  method cargarEscenarioInicial() {
    generador.generarBosqueSolido()

    game.addVisual(vidas)
    game.addVisual(contadorDeCaramelos)
    game.addVisual(inventario)
    administradorDeNiveles.cargarNivelActual()

    cartelPregunta.position(game.at(((game.width() - 1) / 2).truncate(0), 0))

    game.onCollideDo(
      hermanos,
      { algoColisionado => algoColisionado.interactuar() }
    )
    game.addVisual(hermanos)
  }

  method teclas() {
    keyboard.enter().onPressDo({ self.iniciarJuego() })
    keyboard.r().onPressDo({ 
      if (pantallaGameOver.estaActiva() or pantallaVictoria.estaActiva()) {
        self.reiniciarJuego() 
      }
    })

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
      [keyboard.k(), { administradorDeNiveles.irAlNivelFinal() }]
    ]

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
}