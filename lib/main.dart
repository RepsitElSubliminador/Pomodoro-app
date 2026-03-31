import 'package:flutter/material.dart';
import 'dart:async';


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
  int tiempoRestante = 1500;
  bool esDescanso = false;
  bool estarCorriendo = false;

  void iniciarPomodoro() {
    if (_timer != null ) return;
          estarCorriendo = true;

          _timer = Timer.periodic(
            const Duration(seconds:1),
            (t){
              setState(() {
                if (tiempoRestante  > 0) {
                  tiempoRestante --; 
                } 
                else {
                   if (!esDescanso){
                    esDescanso = true;
                    tiempoRestante = 300;} 
                   else {
                    esDescanso = false;
                    tiempoRestante = 1500;
                    }
                  } 
               
                });
              });}
  
  void reiniciarPomodoro() {
      _timer?.cancel();
      _timer = null;
      setState((){
        tiempoRestante  = 1500;
        estarCorriendo = false;
        
      });
  }
  void pausaPomodoro() {
      _timer?.cancel();
      setState((){

        _timer = null;
        estarCorriendo = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    int minutos = tiempoRestante  ~/ 60;
    int segundos = tiempoRestante   % 60;
    String tiempoFormateado = "$minutos:${segundos.toString().padLeft(2,'0')}";
    String modo = esDescanso ? "Descanso" : "Trabajo ";

    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text( modo,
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
                child: const Text("Iniciar contador"),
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
            ],
          ),
        ),
      ),
    );
  }
}

