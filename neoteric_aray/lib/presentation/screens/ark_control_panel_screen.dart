import 'package:flutter/material.dart';
import '../controllers/ark_controller.dart';
import '../widgets/instalacao_widget.dart';
import '../widgets/painel_comando_widget.dart';
import '../widgets/radar_galactico_widget.dart';

class ArkControlPanelScreen extends StatelessWidget {
  final ArkController controller;

  const ArkControlPanelScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('ARK CONTROL PANEL - OVERRIDE MODE'),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.cyanAccent,
        actions: [
          AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              return IconButton(
                icon: Icon(
                  controller.travaSegurancaAtiva ? Icons.lock : Icons.lock_open,
                  color: controller.travaSegurancaAtiva
                      ? Colors.redAccent
                      : Colors.cyanAccent,
                ),
                tooltip: 'Alternar Trava de Segurança',
                onPressed: controller.alternarTravaSeguranca,
              );
            },
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return Column(
            children: [
              // ==========================================
              // AQUI ESTÁ A CORREÇÃO: O widget do Radar inserido na tela
              // ==========================================
              RadarGalacticoWidget(
                instalacoes: controller.instalacoes,
              ),

              // A lista de instalações vem logo abaixo
              Expanded(
                child: ListView.builder(
                  itemCount: controller.instalacoes.length,
                  itemBuilder: (context, index) {
                    final instalacao = controller.instalacoes[index];
                    return InstalacaoWidget(
                      instalacao: instalacao,
                      travaAtiva: controller.travaSegurancaAtiva,
                      onPreparar: () =>
                          controller.iniciarProcedimentoIndice(instalacao.id),
                    );
                  },
                ),
              ),
              PainelComandoWidget(controller: controller),
            ],
          );
        },
      ),
    );
  }
}
