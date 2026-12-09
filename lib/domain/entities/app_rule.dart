import 'dart:typed_data';

enum AppRuleMode {
  normal,
  digest,
  autoclean;

  static AppRuleMode fromString(String value) {
    return AppRuleMode.values.firstWhere(
      (r) => r.name == value,
      orElse: () => AppRuleMode.normal,
    );
  }

  String get label {
    switch (this) {
      case AppRuleMode.normal:
        return 'Normal';
      case AppRuleMode.digest:
        return 'Digest';
      case AppRuleMode.autoclean:
        return 'Auto-Clean';
    }
  }
}

class InstalledAppInfo {
  const InstalledAppInfo({
    required this.packageName,
    required this.appName,
    required this.rule,
    this.iconBytes,
  });

  final String packageName;
  final String appName;
  final AppRuleMode rule;
  final Uint8List? iconBytes;

  InstalledAppInfo copyWith({AppRuleMode? rule}) {
    return InstalledAppInfo(
      packageName: packageName,
      appName: appName,
      rule: rule ?? this.rule,
      iconBytes: iconBytes,
    );
  }

  factory InstalledAppInfo.fromMap(Map<dynamic, dynamic> map) {
    final rawIcon = map['iconBytes'];
    Uint8List? bytes;
    if (rawIcon is Uint8List) {
      bytes = rawIcon;
    } else if (rawIcon is List<int>) {
      bytes = Uint8List.fromList(rawIcon);
    }
    return InstalledAppInfo(
      packageName: (map['packageName'] as String?) ?? '',
      appName: (map['appName'] as String?) ?? 'Unknown',
      rule: AppRuleMode.fromString((map['rule'] as String?) ?? 'normal'),
      iconBytes: bytes,
    );
  }
}
