import 'package:flutter/material.dart';
import 'presentation/controllers/ark_controller.dart';
import 'presentation/screens/ark_control_panel_screen.dart';

void main() {
  runApp(const ArkApp());
}

class ArkApp extends StatelessWidget {
  const ArkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ark Control Panel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(primaryColor: Colors.blueGrey[900]),
      // Injeção de dependência na raiz da view
      home: ArkControlPanelScreen(controller: ArkController()),
    );
  }
}
