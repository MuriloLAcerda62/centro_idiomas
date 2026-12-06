class Curso {
  final String? id;
  final String idioma;
  final String nivel;
  final int vagas;

  Curso({this.id, required this.idioma, required this.nivel, required this.vagas});

  factory Curso.fromJson(Map<String, dynamic> json) => Curso(
        id: json['id']?.toString(),
        idioma: (json['idioma'] ?? '').toString(),
        nivel: (json['nivel'] ?? '').toString(),
        vagas: int.tryParse(json['vagas'].toString()) ?? 0,
      );

  // O id é gerado pela API, por isso não vai no corpo.
  Map<String, dynamic> toJson() => {
        'idioma': idioma,
        'nivel': nivel,
        'vagas': vagas,
      };
}
