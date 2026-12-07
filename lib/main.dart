import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const CalculadoraCientificaApp());
}

class CalculadoraCientificaApp extends StatelessWidget {
  const CalculadoraCientificaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculadora Científica',
      theme: ThemeData(primarySwatch: Colors.teal, brightness: Brightness.dark),
      home: const CalculadoraPantalla(),
    );
  }
}

class CalculadoraPantalla extends StatefulWidget {
  const CalculadoraPantalla({super.key});

  @override
  State<CalculadoraPantalla> createState() => _CalculadoraPantallaState();
}

class _CalculadoraPantallaState extends State<CalculadoraPantalla> {
  String _expresion = "";
  String _resultado = "0";

  void _presionarBoton(String valor) {
    setState(() {
      if (valor == "C") {
        _expresion = "";
        _resultado = "0";
      } else if (valor == "←") {
        // Borrar el último carácter
        if (_expresion.isNotEmpty) {
          _expresion = _expresion.substring(0, _expresion.length - 1);
        }
      } else if (valor == "=") {
        _calcularResultado();
      } else if (valor == "sin" || valor == "cos" || valor == "tan" || valor == "log") {
        _expresion += "$valor("; // Abre paréntesis automáticamente
      } else if (valor == "√") {
        _expresion += "√("; // Abre paréntesis automáticamente
      } else {
        if (valor == "." && _expresion.endsWith(".")) return;
        _expresion += valor;
      }
    });
  }

  void _calcularResultado() {
    try {
      // Auto-cerrar paréntesis si faltan
      int abiertos = _expresion.split('(').length - 1;
      int cerrados = _expresion.split(')').length - 1;
      while (abiertos > cerrados) {
        _expresion += ')';
        cerrados++;
      }

      String expresionFormateada = _expresion
          .replaceAll('x', '*')
          .replaceAll('÷', '/')
          .replaceAll('π', 'pi')
          .replaceAll('√', 'sqrt');

      Parser p = Parser();
      Expression exp = p.parse(expresionFormateada);
      ContextModel cm = ContextModel();
      
      double evaluacion = exp.evaluate(EvaluationType.REAL, cm);
      
      setState(() {
        _resultado = evaluacion.toString();
        if (_resultado.endsWith(".0")) {
          _resultado = _resultado.substring(0, _resultado.length - 2);
        }
      });
    } catch (e) {
      setState(() {
        _resultado = "Error";
      });
    }
  }

  // Modificamos la función del botón para aceptar un "flex" (para hacer el 0 más ancho)
  Widget _crearBoton(String texto, {Color color = const Color(0xFF333333), int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            padding: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: () => _presionarBoton(texto),
          child: Text(texto, style: const TextStyle(fontSize: 22, color: Colors.white)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Definimos los colores para que sea más fácil cambiarlos
    final Color colorFuncion = Colors.blueGrey.shade700;
    final Color colorOperador = Colors.orange;
    final Color colorLimpiar = Colors.redAccent;
    final Color colorIgual = Colors.teal;

    return Scaffold(
      appBar: AppBar(title: const Text("Calculadora Científica"), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            child: Container(
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(
                      _expresion,
                      style: const TextStyle(fontSize: 32, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _resultado,
                    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          
          Container(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                // Fila 1
                Row(children: [
                  _crearBoton("sin", color: colorFuncion), 
                  _crearBoton("cos", color: colorFuncion), 
                  _crearBoton("tan", color: colorFuncion), 
                  _crearBoton("C", color: colorLimpiar)
                ]),
                // Fila 2
                Row(children: [
                  _crearBoton("log", color: colorFuncion), 
                  _crearBoton("√", color: colorFuncion), 
                  _crearBoton("^", color: colorOperador), 
                  _crearBoton("÷", color: colorOperador)
                ]),
                // Fila 3
                Row(children: [
                  _crearBoton("(", color: colorFuncion), 
                  _crearBoton(")", color: colorFuncion), 
                  _crearBoton("π", color: colorFuncion), 
                  _crearBoton("x", color: colorOperador)
                ]),
                // Fila 4
                Row(children: [
                  _crearBoton("7"), 
                  _crearBoton("8"), 
                  _crearBoton("9"), 
                  _crearBoton("-", color: colorOperador)
                ]),
                // Fila 5
                Row(children: [
                  _crearBoton("4"), 
                  _crearBoton("5"), 
                  _crearBoton("6"), 
                  _crearBoton("+", color: colorOperador)
                ]),
                // Fila 6
                Row(children: [
                  _crearBoton("1"), 
                  _crearBoton("2"), 
                  _crearBoton("3"), 
                  _crearBoton("←", color: colorLimpiar) // Botón de borrar
                ]),
                // Fila 7 (El botón 0 ocupa el doble de espacio)
                Row(children: [
                  _crearBoton("0", flex: 2), 
                  _crearBoton("."), 
                  _crearBoton("=", color: colorIgual)
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}