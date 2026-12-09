class FilterSettings {
  const FilterSettings({
    this.autoCopyOtp = true,
    this.autoCleanExpiredOtp = true,
    this.autoCleanPromo = true,
    this.otpExpiryMinutes = 3,
    this.digestHour = 20,
    this.digestMinute = 0,
    this.totalOtpsCopied = 0,
  });

  final bool autoCopyOtp;
  final bool autoCleanExpiredOtp;
  final bool autoCleanPromo;
  final int otpExpiryMinutes;
  final int digestHour;
  final int digestMinute;
  final int totalOtpsCopied;

  FilterSettings copyWith({
    bool? autoCopyOtp,
    bool? autoCleanExpiredOtp,
    bool? autoCleanPromo,
    int? otpExpiryMinutes,
    int? digestHour,
    int? digestMinute,
    int? totalOtpsCopied,
  }) {
    return FilterSettings(
      autoCopyOtp: autoCopyOtp ?? this.autoCopyOtp,
      autoCleanExpiredOtp: autoCleanExpiredOtp ?? this.autoCleanExpiredOtp,
      autoCleanPromo: autoCleanPromo ?? this.autoCleanPromo,
      otpExpiryMinutes: otpExpiryMinutes ?? this.otpExpiryMinutes,
      digestHour: digestHour ?? this.digestHour,
      digestMinute: digestMinute ?? this.digestMinute,
      totalOtpsCopied: totalOtpsCopied ?? this.totalOtpsCopied,
    );
  }

  Map<String, dynamic> toMap() => {
        'autoCopyOtp': autoCopyOtp,
        'autoCleanExpiredOtp': autoCleanExpiredOtp,
        'autoCleanPromo': autoCleanPromo,
        'otpExpiryMinutes': otpExpiryMinutes,
        'digestHour': digestHour,
        'digestMinute': digestMinute,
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
    );
  }
}
