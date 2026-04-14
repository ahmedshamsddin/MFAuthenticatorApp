import 'dart:math';

class Account {
  const Account({
    required this.id,
    required this.issuer,
    required this.label,
    required this.secret,
    this.algorithm = 'SHA1',
    this.digits = 6,
    this.period = 30,
    required this.addedAt,
    this.sortOrder = 0,
  });

  final String id;
  final String issuer;
  final String label;

  /// Base32-encoded shared secret (RFC 4648, no padding).
  final String secret;

  /// Digest algorithm: 'SHA1' | 'SHA256' | 'SHA512'
  final String algorithm;

  /// Number of OTP digits (6 or 8).
  final int digits;

  /// Time step in seconds (30 or 60).
  final int period;

  final DateTime addedAt;
  final int sortOrder;

  Account copyWith({
    String? id,
    String? issuer,
    String? label,
    String? secret,
    String? algorithm,
    int? digits,
    int? period,
    DateTime? addedAt,
    int? sortOrder,
  }) {
    return Account(
      id: id ?? this.id,
      issuer: issuer ?? this.issuer,
      label: label ?? this.label,
      secret: secret ?? this.secret,
      algorithm: algorithm ?? this.algorithm,
      digits: digits ?? this.digits,
      period: period ?? this.period,
      addedAt: addedAt ?? this.addedAt,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'issuer': issuer,
        'label': label,
        'secret': secret,
        'algorithm': algorithm,
        'digits': digits,
        'period': period,
        'addedAt': addedAt.toIso8601String(),
        'sortOrder': sortOrder,
      };

  factory Account.fromJson(Map<String, dynamic> json) => Account(
        id: json['id'] as String,
        issuer: json['issuer'] as String,
        label: json['label'] as String,
        secret: json['secret'] as String,
        algorithm: (json['algorithm'] as String?) ?? 'SHA1',
        digits: (json['digits'] as int?) ?? 6,
        period: (json['period'] as int?) ?? 30,
        addedAt: DateTime.parse(json['addedAt'] as String),
        sortOrder: (json['sortOrder'] as int?) ?? 0,
      );

  /// Generates a new RFC 4122 v4 UUID for use as an account ID.
  static String generateId() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex =
        bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Account && other.id == id);

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Account(issuer: $issuer, label: $label)';
}
