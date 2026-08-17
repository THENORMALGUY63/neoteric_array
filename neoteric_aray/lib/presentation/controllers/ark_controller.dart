import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../domain/models/instalacao_halo.dart';

class ArkController extends ChangeNotifier {
  bool _travaSegurancaAtiva = true;
  bool get travaSegurancaAtiva => _travaSegurancaAtiva;

  // Constantes Físicas e de Tempo da Simulação
  // Valores reduzidos para testes fluidos.
  // Lore canônica: Carga = 420.0 (7 min), Expansão = 180.0 (3 min)
  static const double tempoCargaSegundos = 5.0;
  static const double tempoExpansaoSegundos = 10.0;
  static const double alcanceMaximoHaloAnosLuz =
      25000.0; // Limite de sobreposição canônica

  Timer? _systemTicker;
  double _tempoAtivacaoAtual = 0.0;

  List<InstalacaoHalo> _instalacoes = [
    const InstalacaoHalo(
      id: '01',
      designacao: 'Alpha Halo',
      diametroKilometros: 10000.0,
      temperaturaNucleoCelsius: 45.0,
    ),
    const InstalacaoHalo(
      id: '02',
      designacao: 'Beta Halo',
      diametroKilometros: 10000.0,
      temperaturaNucleoCelsius: -10.0,
    ),
    const InstalacaoHalo(
      id: '03',
      designacao: 'Gamma Halo',
      diametroKilometros: 10000.0,
      temperaturaNucleoCelsius: 5100.0,
    ),
    const InstalacaoHalo(
      id: '04',
      designacao: 'Delta Halo',
      diametroKilometros: 10000.0,
      temperaturaNucleoCelsius: 20.0,
    ),
    const InstalacaoHalo(
      id: '05',
      designacao: 'Epsilon Halo',
      diametroKilometros: 10000.0,
      temperaturaNucleoCelsius: -200.0,
    ),
    const InstalacaoHalo(
      id: '06',
      designacao: 'Omega Halo',
      diametroKilometros: 10000.0,
      temperaturaNucleoCelsius: 15.0,
    ),
    const InstalacaoHalo(
      id: '07',
      designacao: 'Zeta Halo',
      diametroKilometros: 10000.0,
      temperaturaNucleoCelsius: 30.0,
    ),
  ];

  List<InstalacaoHalo> get instalacoes => List.unmodifiable(_instalacoes);

  bool get arrayProntoParaDisparo {
    final operacionais = _instalacoes.where(
      (i) => i.status != StatusInstalacao.falhaCritica,
    );
    if (operacionais.isEmpty) return false;
    return operacionais.every(
      (inst) => inst.status == StatusInstalacao.prontoParaDisparo,
    );
  }

  void alternarTravaSeguranca() {
    _travaSegurancaAtiva = !_travaSegurancaAtiva;
    notifyListeners();
  }

  // ==========================================
  // Comunicação por Slipspace (Assíncrona)
  // ==========================================
  Future<void> iniciarProcedimentoIndice(String id) async {
    if (_travaSegurancaAtiva) return;

    final index = _instalacoes.indexWhere((inst) => inst.id == id);
    if (index != -1) {
      final instalacao = _instalacoes[index];

      // Bloqueio de regra de negócios: Núcleo Superaquecido
      if (instalacao.isSuperaquecido) {
        _instalacoes[index] = instalacao.copyWith(
          status: StatusInstalacao.falhaCritica,
        );
        notifyListeners();
        return;
      }

      // 1. Muda estado para sincronização visualizando o carregamento (Loading)
      _instalacoes[index] = instalacao.copyWith(
        status: StatusInstalacao.sincronizandoSlipspace,
      );
      notifyListeners();

      // 2. Latência da Rede Slipspace (simulação de viagem do sinal de 2 segundos)
      await Future.delayed(const Duration(seconds: 2));

      // 3. Resposta de conexão recebida: Inicia a progressão real da carga
      _instalacoes[index] = _instalacoes[index].copyWith(
        status: StatusInstalacao.emCarregamento,
        progressoCarga: 0.0,
      );
      _iniciarSystemTicker();
      notifyListeners();
    }
  }

  void ativarArray() {
    if (_travaSegurancaAtiva || !arrayProntoParaDisparo) return;

    _tempoAtivacaoAtual = 0.0;
    for (int i = 0; i < _instalacoes.length; i++) {
      if (_instalacoes[i].status == StatusInstalacao.prontoParaDisparo) {
        _instalacoes[i] = _instalacoes[i].copyWith(
          status: StatusInstalacao.ativado,
        );
      }
    }
    notifyListeners();
  }

  void acionarDesligamentoEmergencia() {
    // Protocolo Canônico: Uma vez ativado, não pode ser abortado.
    if (_instalacoes.any((i) => i.status == StatusInstalacao.ativado)) return;

    for (int i = 0; i < _instalacoes.length; i++) {
      _instalacoes[i] = _instalacoes[i].copyWith(
        status: StatusInstalacao.offline,
        temperaturaNucleoCelsius: -270.0,
        progressoCarga: 0.0,
        raioDestruicaoAnosLuz: 0.0,
      );
    }
    _travaSegurancaAtiva = true; // Retrava automaticamente em emergências
    _systemTicker?.cancel();
    _systemTicker = null;
    notifyListeners();
  }

  // ==========================================
  // Motor de Física e Tempo (Game Loop)
  // ==========================================
  void _iniciarSystemTicker() {
    if (_systemTicker != null && _systemTicker!.isActive) return;

    const tickMillis = 100; // Atualiza a 10 frames reais por segundo
    _systemTicker = Timer.periodic(const Duration(milliseconds: tickMillis), (
      timer,
    ) {
      bool precisaNotificar = false;
      bool arrayEstaAtivado = _instalacoes.any(
        (i) => i.status == StatusInstalacao.ativado,
      );

      // FASE 1: Carregamento Linear (Progresso)
      for (int i = 0; i < _instalacoes.length; i++) {
        final inst = _instalacoes[i];
        if (inst.status == StatusInstalacao.emCarregamento) {
          double novoProgresso =
              inst.progressoCarga + ((tickMillis / 1000) / tempoCargaSegundos);

          if (novoProgresso >= 1.0) {
            _instalacoes[i] = inst.copyWith(
              progressoCarga: 1.0,
              status: StatusInstalacao.prontoParaDisparo,
            );
          } else {
            _instalacoes[i] = inst.copyWith(progressoCarga: novoProgresso);
          }
          precisaNotificar = true;
        }
      }

      // FASE 2: Expansão Exponencial (Ativação)
      if (arrayEstaAtivado) {
        _tempoAtivacaoAtual += (tickMillis / 1000);

        // Mantém a proporção do tempo entre 0 (0%) e 1 (100%)
        double proporcaoTempo = (_tempoAtivacaoAtual / tempoExpansaoSegundos)
            .clamp(0.0, 1.0);

        // Aceleração Exponencial Limitada a 25.000 AL por anel
        double expansaoAtual =
            alcanceMaximoHaloAnosLuz * pow(proporcaoTempo, 4);

        for (int i = 0; i < _instalacoes.length; i++) {
          if (_instalacoes[i].status == StatusInstalacao.ativado) {
            _instalacoes[i] = _instalacoes[i].copyWith(
              raioDestruicaoAnosLuz: expansaoAtual,
            );
          }
        }
        precisaNotificar = true;

        if (proporcaoTempo >= 1.0) timer.cancel(); // Fim da purga galáctica
      }

      // Só recarrega a UI se houve mudanças (otimização de renderização)
      if (precisaNotificar) notifyListeners();
    });
  }

  @override
  void dispose() {
    _systemTicker?.cancel();
    super.dispose();
  }
}
