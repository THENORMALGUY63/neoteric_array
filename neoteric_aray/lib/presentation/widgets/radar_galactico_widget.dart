import 'dart:math';
import 'package:flutter/material.dart';
import '../../domain/models/instalacao_halo.dart';

class RadarGalacticoWidget extends StatelessWidget {
  final List<InstalacaoHalo> instalacoes;

  const RadarGalacticoWidget({super.key, required this.instalacoes});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      width: double.infinity,
      color: Colors.black,
      child: CustomPaint(painter: _RadarPainter(instalacoes: instalacoes)),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final List<InstalacaoHalo> instalacoes;

  // A galáxia tem 100k AL de diâmetro, logo o raio (do centro até a borda) é 50k.
  static const double raioGalaxiaAnosLuz = 50000.0;

  _RadarPainter({required this.instalacoes});

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    final raioMaximoTela = size.height / 2.2; // Equivale aos 50.000 AL visuais

    // 1. Fundo: Grids da Galáxia
    final paintGalaxia = Paint()
      ..color = Colors.blueGrey.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(centro, raioMaximoTela, paintGalaxia);
    canvas.drawCircle(centro, raioMaximoTela * 0.66, paintGalaxia);
    canvas.drawCircle(centro, raioMaximoTela * 0.33, paintGalaxia);

    // 2. Desenhando os Anéis e os seus Pulsos individually
    final int numInstalacoes = instalacoes.length;
    if (numInstalacoes > 0) {
      final double anguloPasso = (2 * pi) / numInstalacoes;
      final double raioOrbita = raioMaximoTela * 0.8;

      for (int i = 0; i < numInstalacoes; i++) {
        final double angulo = (i * anguloPasso) - (pi / 2);

        // Coordenada exata da instalação no radar
        final double dx = centro.dx + raioOrbita * cos(angulo);
        final double dy = centro.dy + raioOrbita * sin(angulo);
        final Offset posicaoInstalacao = Offset(dx, dy);

        final instalacao = instalacoes[i];

        // ==========================================
        // NOVO: DESENHA O PULSO DESTA INSTALAÇÃO
        // ==========================================
        if (instalacao.raioDestruicaoAnosLuz > 0) {
          // Regra de três: Se o raioMaximoTela é 50k, quanto é o raioAtual?
          double proporcaoRaio =
              (instalacao.raioDestruicaoAnosLuz / raioGalaxiaAnosLuz).clamp(
                0.0,
                1.0,
              );
          double raioTelaPulso = raioMaximoTela * proporcaoRaio;

          // Opacidade cai conforme a onda cresce (baseado em 25k AL máximo)
          double opacidade =
              (0.5 - (0.5 * (instalacao.raioDestruicaoAnosLuz / 25000.0)))
                  .clamp(0.0, 0.5);

          final paintPulso = Paint()
            ..color = Colors.cyanAccent.withOpacity(opacidade)
            ..style = PaintingStyle.fill;

          final paintPulsoBorda = Paint()
            ..color = Colors.cyanAccent.withOpacity(0.8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5;

          // O círculo agora nasce das coordenadas (dx, dy) da instalação, não do centro!
          canvas.drawCircle(posicaoInstalacao, raioTelaPulso, paintPulso);
          canvas.drawCircle(posicaoInstalacao, raioTelaPulso, paintPulsoBorda);
        }

        // ==========================================
        // DESENHA O PONTO DO HALO
        // ==========================================
        Color corPonto = Colors.grey;
        if (instalacao.status == StatusInstalacao.aguardandoIndice)
          corPonto = Colors.amber;
        if (instalacao.status == StatusInstalacao.sincronizandoSlipspace)
          corPonto = Colors.purpleAccent;
        if (instalacao.status == StatusInstalacao.emCarregamento)
          corPonto = Colors.blueAccent;
        if (instalacao.status == StatusInstalacao.prontoParaDisparo)
          corPonto = Colors.greenAccent;
        if (instalacao.status == StatusInstalacao.ativado)
          corPonto = Colors.cyanAccent;
        if (instalacao.status == StatusInstalacao.falhaCritica)
          corPonto = Colors.redAccent;

        final paintHalo = Paint()
          ..color = corPonto
          ..style = PaintingStyle.fill;

        canvas.drawCircle(posicaoInstalacao, 4.0, paintHalo);
      }
    }

    // 3. A Ark (Permanece passiva no centro)
    final paintArk = Paint()
      ..color = Colors.cyanAccent
      ..style = PaintingStyle.fill;
    canvas.drawCircle(centro, 6.0, paintArk);
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) {
    return true; // Simplificado para garantir o redesenho durante a animação
  }
}
