import 'package:flutter/material.dart';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_vibrate/flutter_vibrate.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Timer? _timer; 
  Timer? _timerEspera;
  int tiempoRestante = 1500;
  int cuentaPomodoros = 4;
  int cuentaEspera = 5;
  bool esDescanso = false;
  bool estarCorriendo = false;
  bool descansoLargo = false;
  bool esperandoCambio = false;

  


  Future<void> alarma()async{
      bool canVibrate = await Vibrate.canVibrate;
      
      await player.setReleaseMode(ReleaseMode.loop);
      await player.play(AssetSource('sounds/TF002.WAV'));
      if (canVibrate){
        Vibrate.vibrate();
        }
      
  }
  final player = AudioPlayer();

  void iniciarPomodoro() {
    if (_timer != null ) return;
          estarCorriendo = true;
        
        _timer = Timer.periodic(
        const Duration(seconds:1),
        (t){
            setState(() {
                      
                if (tiempoRestante  > 0) 
                    {tiempoRestante --; 
                      } 
                else if (!esperandoCambio){ 
                      esperandoCambio = true;
                      alarma();
                      mostrarVentana();    
                      cuentaEspera = 5;
                      
                      cronometroEspera();
                      
                      Future.delayed(const Duration (seconds: 5), ()
                        { setState((){
                          cambiarModo();
                          
                          esperandoCambio = false;
                         
                           });
                      
                      });
                      }
                });
              });}

  void detenerAlarma(){
      player.stop();
      
  }
  void cronometroEspera(){
          _timerEspera?.cancel();
          _timerEspera = Timer.periodic(
          const Duration  (seconds:1),
          (t){
            setState((){
              if (cuentaEspera > 0) { 
              cuentaEspera--;
            }
          });
        });
  }
  void reiniciarPomodoro() {
      _timer?.cancel();
      _timer = null;
      setState((){
        tiempoRestante  = 1500;
        estarCorriendo = false;
        cuentaPomodoros = 4;     
      });
  }
  void pausaPomodoro() {
      _timer?.cancel();
      setState((){
        _timer = null;
        estarCorriendo = false;
    });
  }
  void cambiarModo(){
      if (!esDescanso){
        cuentaPomodoros--;

      if (cuentaPomodoros == 0 ){
          descansoLargo = true; 
          esDescanso = true; 
          tiempoRestante = 900;
          cuentaPomodoros = 4;
      } else { 
          descansoLargo = false;
          esDescanso = true;
          tiempoRestante = 300;
              } 
      } else {
          descansoLargo = false;
          esDescanso = false;
          tiempoRestante = 1500;  
              }
  }

  void mostrarVentana(){
    showDialog(
                        context: context,
                        builder: (context){
                          return AlertDialog(
                            title: Text("Tiempo terminado"),
                            content: Text("Tu sesion ha terminado"),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  detenerAlarma();
                                  Navigator.pop(context);
                                },
                                child: Text("Detener"),
                              ),
                            ],
                          );
                        },
                      );
  }
  void detenerAlarma2(){

    player.stop();

  }
  
  
  @override
  Widget build(BuildContext context) {
    int minutos = tiempoRestante  ~/ 60;
    int segundos = tiempoRestante   % 60;
    String tiempoFormateado = "$minutos:${segundos.toString().padLeft(2,'0')}";
    String cronometroFormateado = "Cambiando en ${cuentaEspera.toString()} segundos... ";
    String modo;
      if (descansoLargo){
        modo = "Descanso Largo";
        }
      else if ( esDescanso){
        modo = "Descanso corto"; }
      else {
        modo = "Pomodoro";}
    String delayCambio ="";
          if (esperandoCambio) {
            delayCambio = cronometroFormateado;
          }

    return MaterialApp(
      home: Scaffold( 
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(delayCambio,
                    style: const TextStyle(fontSize: 20,)
              ),
              Text(modo,
                    style: const TextStyle(fontSize: 20,)
              ),
              Text(
                tiempoFormateado,
                style: TextStyle(
                  fontSize: 24,
                  color: !estarCorriendo && tiempoRestante  < (esDescanso ? 300 : 1500) ? Colors.red : Colors.black
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: iniciarPomodoro,
                child: const Text("Iniciar Pomodoro"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: reiniciarPomodoro,
                child: const Text("Reiniciar contador"),              
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: _timer == null ? iniciarPomodoro : pausaPomodoro,
                child: _timer == null ? const Text("Reaundar") : const Text("Pausar"),     
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: detenerAlarma2,
                child: const Text("Detener alarma"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

