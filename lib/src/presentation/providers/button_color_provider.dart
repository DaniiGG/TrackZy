import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';



const buttonColors = {
  'Rojo': Colors.red,
  'Azul': Colors.blue,
  'Verde': Colors.green,
  'Amarillo': Color(0xFFFFD300),
};

final buttonColorProvider = StateProvider<Color>((ref) => buttonColors['Amarillo']!);
