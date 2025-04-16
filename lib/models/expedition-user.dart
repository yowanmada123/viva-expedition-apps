import 'dart:convert';

class UserExpedition {
  final String expID;
  final String expDescription;
  final String alamat;
  final String kota;
  final String telp;
  final String contact;
  final String activeFlag;
  final String namaGabungan;
  UserExpedition({
    required this.expID,
    required this.expDescription,
    required this.alamat,
    required this.kota,
    required this.telp,
    required this.contact,
    required this.activeFlag,
    required this.namaGabungan,
  });

  UserExpedition copyWith({
    String? expID,
    String? expDescription,
    String? alamat,
    String? kota,
    String? telp,
    String? contact,
    String? activeFlag,
    String? namaGabungan,
  }) {
    return UserExpedition(
      expID: expID ?? this.expID,
      expDescription: expDescription ?? this.expDescription,
      alamat: alamat ?? this.alamat,
      kota: kota ?? this.kota,
      telp: telp ?? this.telp,
      contact: contact ?? this.contact,
      activeFlag: activeFlag ?? this.activeFlag,
      namaGabungan: namaGabungan ?? this.namaGabungan,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'exp_id': expID,
      'exp_descr': expDescription,
      'alamat': alamat,
      'kota': kota,
      'telp': telp,
      'contact': contact,
      'active_flag': activeFlag,
      'nama_gabungan': namaGabungan,
    };
  }

  factory UserExpedition.fromMap(Map<String, dynamic> map) {
    return UserExpedition(
      expID: map['exp_id'] ?? '',
      expDescription: map['exp_descr'] ?? '',
      alamat: map['alamat'] ?? '',
      kota: map['kota'] ?? '',
      telp: map['telp'] ?? '',
      contact: map['contact'] ?? '',
      activeFlag: map['active_flag'] ?? '',
      namaGabungan: map['nama_gabungan'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory UserExpedition.fromJson(String source) =>
      UserExpedition.fromMap(json.decode(source));

  @override
  String toString() {
    return 'UserExpedition(exp_id: $expID, exp_descr: $expDescription, alamat: $alamat, kota: $kota, telp: $telp, contact: $contact, active_flag: $activeFlag, nama_gabungan: $namaGabungan)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserExpedition &&
        other.expID == expID &&
        other.expDescription == expDescription &&
        other.alamat == alamat &&
        other.kota == kota &&
        other.telp == telp &&
        other.contact == contact &&
        other.activeFlag == activeFlag &&
        other.namaGabungan == namaGabungan;
  }

  @override
  int get hashCode {
    return expID.hashCode ^
        expDescription.hashCode ^
        alamat.hashCode ^
        kota.hashCode ^
        telp.hashCode ^
        contact.hashCode ^
        activeFlag.hashCode ^
        namaGabungan.hashCode;
  }
}
