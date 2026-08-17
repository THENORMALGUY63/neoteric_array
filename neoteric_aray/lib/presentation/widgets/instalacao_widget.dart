import 'package:flutter/material.dart';
import '../../domain/models/instalacao_halo.dart';

class InstalacaoWidget extends StatelessWidget {
  final InstalacaoHalo instalacao;
  final bool travaAtiva;
  final VoidCallback onPreparar;

  const InstalacaoWidget({
    Key? key,
    required this.instalacao,
    required this.travaAtiva,
    required this.onPreparar,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 1. Mapeamento dos Estados da Instalação
    final isAguardando = instalacao.status == StatusInstalacao.aguardandoIndice;
    final isSincronizando =
        instalacao.status == StatusInstalacao.sincronizandoSlipspace;
    final isCarregando = instalacao.status == StatusInstalacao.emCarregamento;
    final isPronto = instalacao.status == StatusInstalacao.prontoParaDisparo;
    final isAtivado = instalacao.status == StatusInstalacao.ativado;
    final isFalha = instalacao.status == StatusInstalacao.falhaCritica;

    // 2. Definição da Identidade Visual Baseada no Status
    Color corStatus = Colors.grey;
    if (isAguardando) corStatus = Colors.amber;
    if (isSincronizando) corStatus = Colors.purpleAccent;
    if (isCarregando) corStatus = Colors.blueAccent;
    if (isPronto) corStatus = Colors.greenAccent;
    if (isAtivado) corStatus = Colors.cyanAccent;
    if (isFalha) corStatus = Colors.redAccent;

    return Card(
      color: Colors.blueGrey[800],
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // ==========================================
            // CABEÇALHO DO ANEL (Ícone, Textos e Botão)
            // ==========================================
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                isFalha
                    ? Icons.error_outline
                    : (isAtivado ? Icons.radar : Icons.data_usage),
                color: corStatus,
                size: 36,
              ),
              title: Text(
                instalacao.designacao,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Núcleo: ${instalacao.temperaturaNucleoCelsius.toStringAsFixed(1)} °C',
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                  Text(
                    'Status: ${instalacao.status.name.toUpperCase()}',
                    style: TextStyle(
                      color: corStatus,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              // Lógica de exibição da Cauda (Trailing): Botão ou Loading
              trailing: isSincronizando
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.purpleAccent,
                        strokeWidth: 2,
                      ),
                    )
                  : (isCarregando || isPronto || isAtivado || isFalha)
                  ? null // Oculta o botão nesses estados
                  : ElevatedButton(
                      onPressed: isAguardando || travaAtiva ? null : onPreparar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber[700],
                        disabledBackgroundColor: Colors.grey[700],
                      ),
                      child: const Text('Inserir Índice'),
                    ),
            ),

            // ==========================================
            // FEEDBACK VISUAL 1: BARRA DE CARREGAMENTO
            // ==========================================
            if (isCarregando || isPronto) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: instalacao.progressoCarga,
                backgroundColor: Colors.black45,
                color: isPronto ? Colors.greenAccent : Colors.blueAccent,
                minHeight: 6,
              ),
              const SizedBox(height: 4),
              Text(
                'ENERGIA DA INSTALAÇÃO: ${(instalacao.progressoCarga * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  color: isPronto ? Colors.greenAccent : Colors.blueAccent,
                  fontSize: 12,
                ),
              ),
            ],

            // ==========================================
            // FEEDBACK VISUAL 2: ALCANCE DO DISPARO
            // ==========================================
            if (isAtivado) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: Colors.cyanAccent.withOpacity(0.1),
                  border: Border.all(color: Colors.cyanAccent),
                ),
                child: Text(
                  'ALCANCE DO PULSO:\n${instalacao.raioDestruicaoAnosLuz.toStringAsFixed(2)} ANOS-LUZ',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.cyanAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
