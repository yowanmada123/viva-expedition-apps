import 'dart:convert';

class VehicleType {
  final String keyID;
  final String str1;
  final String str2;
  final String str3;
  final String str4;
  final String int1;
  final String int2;
  final String int3;
  final String namaGabungan;
  VehicleType({
    required this.keyID,
    required this.str1,
    required this.str2,
    required this.str3,
    required this.str4,
    required this.int1,
    required this.int2,
    required this.int3,
    required this.namaGabungan,
  });

  VehicleType copyWith({
    String? keyID,
    String? str1,
    String? str2,
    String? str3,
    String? str4,
    String? int1,
    String? int2,
    String? int3,
    String? namaGabungan,
  }) {
    return VehicleType(
      keyID: keyID ?? this.keyID,
      str1: str1 ?? this.str1,
      str2: str2 ?? this.str2,
      str3: str3 ?? this.str3,
      str4: str4 ?? this.str4,
      int1: int1 ?? this.int1,
      int2: int2 ?? this.int2,
      int3: int3 ?? this.int3,
      namaGabungan: namaGabungan ?? this.namaGabungan,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'key_id': keyID,
      'str1': str1,
      'str2': str2,
      'str3': str3,
      'str4': str4,
      'int1': int1,
      'int2': int2,
      'int3': int3,
      'nama_gabungan': namaGabungan,
    };
  }

  factory VehicleType.fromMap(Map<String, dynamic> map) {
    return VehicleType(
      keyID: map['key_id'] ?? '',
      str1: map['str1'] ?? '',
      str2: map['str2'] ?? '',
      str3: map['str3'] ?? '',
      str4: map['str4'] ?? '',
      int1: map['int1'] ?? '',
      int2: map['int2'] ?? '',
      int3: map['int3'] ?? '',
      namaGabungan: map['nama_gabungan'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory VehicleType.fromJson(String source) =>
      VehicleType.fromMap(json.decode(source));

  @override
  String toString() {
    return 'VehicleType(key_id: $keyID, str1: $str1, str2: $str2, str3: $str3, str4: $str4, int1: $int1, int2: $int2, int3: $int3, nama_gabungan: $namaGabungan)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is VehicleType &&
        other.keyID == keyID &&
        other.str1 == str1 &&
        other.str2 == str2 &&
        other.str3 == str3 &&
        other.str4 == str4 &&
        other.int1 == int1 &&
        other.int2 == int2 &&
        other.int3 == int3 &&
        other.namaGabungan == namaGabungan;
  }

  @override
  int get hashCode {
    return keyID.hashCode ^
        str1.hashCode ^
        str2.hashCode ^
        str3.hashCode ^
        str4.hashCode ^
        int1.hashCode ^
        int2.hashCode ^
        int3.hashCode ^
        namaGabungan.hashCode;
  }
}
