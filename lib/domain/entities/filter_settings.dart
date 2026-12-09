class FilterSettings {
  const FilterSettings({
    this.autoCopyOtp = true,
    this.autoCleanExpiredOtp = true,
    this.autoCleanPromo = true,
    this.otpExpiryMinutes = 3,
    this.digestHour = 20,
    this.digestMinute = 0,
    this.totalOtpsCopied = 0,
    this.textScale = 1.0,
  });

  final bool autoCopyOtp;
  final bool autoCleanExpiredOtp;
  final bool autoCleanPromo;
  final int otpExpiryMinutes;
  final int digestHour;
  final int digestMinute;
  final int totalOtpsCopied;
  final double textScale;

  FilterSettings copyWith({
    bool? autoCopyOtp,
    bool? autoCleanExpiredOtp,
    bool? autoCleanPromo,
    int? otpExpiryMinutes,
    int? digestHour,
    int? digestMinute,
    int? totalOtpsCopied,
    double? textScale,
  }) {
    return FilterSettings(
      autoCopyOtp: autoCopyOtp ?? this.autoCopyOtp,
      autoCleanExpiredOtp: autoCleanExpiredOtp ?? this.autoCleanExpiredOtp,
      autoCleanPromo: autoCleanPromo ?? this.autoCleanPromo,
      otpExpiryMinutes: otpExpiryMinutes ?? this.otpExpiryMinutes,
      digestHour: digestHour ?? this.digestHour,
      digestMinute: digestMinute ?? this.digestMinute,
      totalOtpsCopied: totalOtpsCopied ?? this.totalOtpsCopied,
      textScale: textScale ?? this.textScale,
    );
  }

  Map<String, dynamic> toMap() => {
        'autoCopyOtp': autoCopyOtp,
        'autoCleanExpiredOtp': autoCleanExpiredOtp,
        'autoCleanPromo': autoCleanPromo,
        'otpExpiryMinutes': otpExpiryMinutes,
        'digestHour': digestHour,
        'digestMinute': digestMinute,
        'textScale': textScale,
      };

  factory FilterSettings.fromMap(Map<dynamic, dynamic> map) {
    return FilterSettings(
      autoCopyOtp: (map['autoCopyOtp'] as bool?) ?? true,
      autoCleanExpiredOtp: (map['autoCleanExpiredOtp'] as bool?) ?? true,
      autoCleanPromo: (map['autoCleanPromo'] as bool?) ?? true,
      otpExpiryMinutes: (map['otpExpiryMinutes'] as num?)?.toInt() ?? 3,
      digestHour: (map['digestHour'] as num?)?.toInt() ?? 20,
      digestMinute: (map['digestMinute'] as num?)?.toInt() ?? 0,
      totalOtpsCopied: (map['totalOtpsCopied'] as num?)?.toInt() ?? 0,
      textScale: ((map['textScale'] as num?)?.toDouble() ?? 1.0).clamp(0.8, 1.5),
    );
  }
}
