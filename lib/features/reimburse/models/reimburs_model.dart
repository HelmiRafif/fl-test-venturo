import 'dart:convert';

class ReimbursModel {
  final String id;
  final DateTime tanggal;
  final String jenisKlaim;
  final String detail;
  final List<String>? buktiFilePaths;
  final List<String>? buktiFileNames;
  final List<String>? buktiFileTypes;
  final double nominal;
  final String keterangan;
  final DateTime createdAt;
  final DateTime updatedAt;

  ReimbursModel({
    required this.id,
    required this.tanggal,
    required this.jenisKlaim,
    required this.detail,
    this.buktiFilePaths,
    this.buktiFileNames,
    this.buktiFileTypes,
    required this.nominal,
    required this.keterangan,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ReimbursModel.fromMap(Map<String, dynamic> map) {
    return ReimbursModel(
      id: map['id'] ?? '',
      tanggal: DateTime.parse(map['tanggal']),
      jenisKlaim: map['jenisKlaim'] ?? '',
      detail: map['detail'] ?? '',
      buktiFilePaths: map['buktiFilePaths'] != null ? List<String>.from(map['buktiFilePaths']) : null,
      buktiFileNames: map['buktiFileNames'] != null ? List<String>.from(map['buktiFileNames']) : null,
      buktiFileTypes: map['buktiFileTypes'] != null ? List<String>.from(map['buktiFileTypes']) : null,
      nominal: (map['nominal'] ?? 0.0).toDouble(),
      keterangan: map['keterangan'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tanggal': tanggal.toIso8601String(),
      'jenisKlaim': jenisKlaim,
      'detail': detail,
      'buktiFilePaths': buktiFilePaths,
      'buktiFileNames': buktiFileNames,
      'buktiFileTypes': buktiFileTypes,
      'nominal': nominal,
      'keterangan': keterangan,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String toJson() => json.encode(toMap());

  factory ReimbursModel.fromJson(String source) => ReimbursModel.fromMap(json.decode(source));

  ReimbursModel copyWith({
    String? id,
    DateTime? tanggal,
    String? jenisKlaim,
    String? detail,
    List<String>? buktiFilePaths,
    List<String>? buktiFileNames,
    List<String>? buktiFileTypes,
    double? nominal,
    String? keterangan,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReimbursModel(
      id: id ?? this.id,
      tanggal: tanggal ?? this.tanggal,
      jenisKlaim: jenisKlaim ?? this.jenisKlaim,
      detail: detail ?? this.detail,
      buktiFilePaths: buktiFilePaths ?? this.buktiFilePaths,
      buktiFileNames: buktiFileNames ?? this.buktiFileNames,
      buktiFileTypes: buktiFileTypes ?? this.buktiFileTypes,
      nominal: nominal ?? this.nominal,
      keterangan: keterangan ?? this.keterangan,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
