import 'package:flutter/material.dart';
import '../controllers/ark_controller.dart';

class PainelComandoWidget extends StatelessWidget {
  final ArkController controller;

  const PainelComandoWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final pronto = controller.arrayProntoParaDisparo;

    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.blueGrey[900],
        border: const Border(
          top: BorderSide(color: Colors.cyanAccent, width: 2),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: controller.acionarDesligamentoEmergencia,
                    icon: const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'ABORTAR / EMERGÊNCIA',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[800],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: pronto && !controller.travaSegurancaAtiva
                    ? controller.ativarArray
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyanAccent[700],
                  disabledBackgroundColor: Colors.grey[800],
                ),
                child: Text(
                  controller.travaSegurancaAtiva
                      ? 'SISTEMA BLOQUEADO'
                      : 'INICIAR DISPARO DO ARRAY',
                  style: TextStyle(
                    fontSize: 18,
                    color: controller.travaSegurancaAtiva
                        ? Colors.grey[500]
                        : Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
