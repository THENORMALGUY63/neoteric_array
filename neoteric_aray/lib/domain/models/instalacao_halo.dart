enum StatusInstalacao {
  offline,
  sincronizandoSlipspace,
  aguardandoIndice,
  emCarregamento,
  prontoParaDisparo,
  ativado,
  falhaCritica,
}

class InstalacaoHalo {
  final String id;
  final String designacao;
  final double diametroKilometros;
  final double temperaturaNucleoCelsius;
  final StatusInstalacao status;
  final double progressoCarga;
  final double raioDestruicaoAnosLuz;

  const InstalacaoHalo({
    required this.id,
    required this.designacao,
    required this.diametroKilometros,
    this.temperaturaNucleoCelsius = -270.0,
    this.status = StatusInstalacao.offline,
    this.progressoCarga = 0.0,
    this.raioDestruicaoAnosLuz = 0.0,
  });

  bool get isSuperaquecido => temperaturaNucleoCelsius > 5000.0;

  InstalacaoHalo copyWith({
    double? temperaturaNucleoCelsius,
    StatusInstalacao? status,
    double? progressoCarga,
    double? raioDestruicaoAnosLuz,
  }) {
    return InstalacaoHalo(
      id: id,
      designacao: designacao,
      diametroKilometros: diametroKilometros,
      temperaturaNucleoCelsius:
          temperaturaNucleoCelsius ?? this.temperaturaNucleoCelsius,
      status: status ?? this.status,
      progressoCarga: progressoCarga ?? this.progressoCarga,
      raioDestruicaoAnosLuz:
          raioDestruicaoAnosLuz ?? this.raioDestruicaoAnosLuz,
    );
  }
}
