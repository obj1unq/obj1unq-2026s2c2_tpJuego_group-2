import wollok.game.*
import hermanos.*
import caramelos.*
import generador.*
import manager.*
import puertas.*
import tienda.*
import pantallas.*

object administradorDeNiveles {
  var property dificultad = 1
  const nivelMaximo = 10
  var totalCaramelosGenerados = 0
  var descuentoCaramelos = 0

  method irAlNivelFinal() { 
    dificultad = nivelMaximo
    self.cargarNivelActual()
  }

  method irATienda() { 
    dificultad = 3 self.cargarNivelActual() 
  }

  method resetearTotalCaramelos() { 
    totalCaramelosGenerados = 0
    descuentoCaramelos = (5..15).anyOne()
  }

  method registrarCaramelosGenerados(cantidad) { 
    totalCaramelosGenerados += cantidad 
  }

  method caramelosRequeridosParaGanar() { 
    return if (totalCaramelosGenerados <= 10){ 10
    } else{
        (totalCaramelosGenerados - descuentoCaramelos).max(0)
    }
  }

  method fondoSegunNivel() { 
    return if (dificultad <= 3) "1erfondo.gif" 
        else if (dificultad <= 6) "2dofondo.gif" 
            else "3erfondo.gif" }

  method pasarASiguienteNivel() {
    if (dificultad < nivelMaximo) {
      dificultad = dificultad + 1
      self.cargarNivelActual()
    }
  }

  method avanzarTrasTienda() {
    if (dificultad < nivelMaximo) {
      dificultad = dificultad + 1
      self.cargarNivelActual()
    }
  }

  method cargarNivelActual() {
    inventario.resetearLlave()
    generador.limpiarNivelAnterior()
    
    if (dificultad == nivelMaximo) {
      self.cargarNivelFinal()
    } else {
      fondoVisual.imagenActual(self.fondoSegunNivel())
      hermanos.position(game.at(1, 5))
      self.añadirObjetos()
    }
  }

  method cargarNivelFinal() {
    fondoVisual.imagenActual("3erfondo.gif")
    hermanos.position(game.at(1, 5))

    managerDeEscenario.agregar(puertaNivelAnterior) 
    managerDeEscenario.agregar(guardianBosque)

    cartelAnuncio.mostrarPorTiempo("respuesta15.png", 3000)
  }

  method debeAparecerEntradaTienda() {
    return (dificultad % 3 == 0) and (dificultad < 9)
  }

  method añadirObjetos() {
    if (self.debeAparecerEntradaTienda()) {
      managerDeEscenario.agregar(entradaTienda)
    } else {
      managerDeEscenario.agregar(puertaSiguienteNivel)
    }

    if (dificultad > 1) {
      managerDeEscenario.agregar(puertaNivelAnterior)
    }

    const cantidadArbustos = (dificultad * 3 + 4).min(18)
    generador.crearArbustosDelNivel(cantidadArbustos, dificultad)
  }
}

object guardianBosque inherits Visual(position = game.at(10, 5)) {
  override method image() = "guardian.png"

  override method interactuar() {
    hermanos.bloquear()
    const requeridos = administradorDeNiveles.caramelosRequeridosParaGanar()
    cartelAnuncio.mostrarPorTiempo("respuesta16.png", 3000)
    if (contadorDeCaramelos.cantidad() >= requeridos) {
      cartelAnuncio.mostrarPorTiempo("respuesta13.png", 3000)
      game.schedule(2500, { pantallaVictoria.mostrar() })
    } else {
      cartelAnuncio.mostrarPorTiempo("respuesta14.png", 3000)
      game.schedule(2500, { pantallaGameOver.mostrar() })
    }
  }
}