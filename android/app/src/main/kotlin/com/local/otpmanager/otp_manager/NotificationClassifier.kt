package com.local.otpmanager.otp_manager

data class ClassificationResult(
    val category: String,
    val extractedCode: String?,
    val carrierName: String?
)

object NotificationClassifier {
    private val otpKeywords = listOf(
        "otp", "one time password", "one-time password", "verification code",
        "security code", "auth code", "login code", "passcode", "2fa",
        "pin is", "verify your", "do not share"
    )

    private val promoKeywords = listOf(
        "% off", "sale", "discount", "cashback", "limited time", "offer",
        "promo", "coupon", "unsubscribe", "flash deal", "special price",
        "exclusive", "free gift", "shop now", "order now", "hurry", "flat rs"
    )

    private val deliveryKeywords = listOf(
        "shipped", "out for delivery", "delivered", "arriving", "dispatched",
        "in transit", "tracking", "awb", "parcel", "courier", "order #", "package"
    )

    private val financeKeywords = listOf(
        "debited", "credited", "spent", "transaction", "payment", "statement",
        "due", "bank", "upi", "a/c", "acct", "balance", "withdrawn", "paid"
    )

    private val importantKeywords = listOf(
        "alert", "security", "login", "appointment", "reminder", "flight", "ticket"
    )

    private val carriers = listOf(
        "Amazon", "Flipkart", "FedEx", "UPS", "USPS", "DHL",
        "Delhivery", "BlueDart", "DTDC", "Ekart", "Swiggy", "Zomato"
    )

    private val otpCodeRegex = Regex("""\b(\d{4,8})\b""")
    private val currencyRegex = Regex(
        """((?:₹|Rs\.?|INR|\$|USD)\s*[\d,]+(?:\.\d{1,2})?)""",
        RegexOption.IGNORE_CASE
    )
    private val trackingRegexes = listOf(
        Regex("""(?:awb|tracking(?:\s*(?:id|no|number|#))?)[:\s#-]*([A-Z0-9-]{8,24})""", RegexOption.IGNORE_CASE),
        Regex("""\b(1Z[A-Z0-9]{16})\b"""),
        Regex("""\b(TBA\d{12,})\b"""),
        Regex("""\b([A-Z]{2}\d{9}[A-Z]{2})\b""")
    )

    fun classify(appName: String, title: String, body: String): ClassificationResult {
        val combined = "$appName $title $body"
        val lower = combined.lowercase()

        if (otpKeywords.any { lower.contains(it) }) {
            val code = extractOtp(combined)
            if (code != null) {
                return ClassificationResult("otp", code, null)
            }
        }

        if (deliveryKeywords.any { lower.contains(it) }) {
            val tracking = extractTracking(combined)
            val carrier = carriers.firstOrNull { lower.contains(it.lowercase()) }
            return ClassificationResult("delivery", tracking, carrier)
        }

        val amount = currencyRegex.find(combined)?.groupValues?.getOrNull(1)?.trim()
        if (amount != null || financeKeywords.any { lower.contains(it) }) {
            return ClassificationResult("finance", amount, null)
        }

        if (promoKeywords.any { lower.contains(it) }) {
            return ClassificationResult("promo", null, null)
        }

        if (importantKeywords.any { lower.contains(it) }) {
            return ClassificationResult("important", null, null)
        }

        return ClassificationResult("other", null, null)
    }

    private fun extractOtp(text: String): String? {
        val matches = otpCodeRegex.findAll(text).map { it.groupValues[1] }.toList()
        return matches.firstOrNull { code ->
            val asInt = code.toIntOrNull()
            !(code.length == 4 && asInt != null && asInt in 2020..2035)
        }
    }

    private fun extractTracking(text: String): String? {
        for (regex in trackingRegexes) {
            val match = regex.find(text)
            if (match != null && match.groupValues.size > 1) {
                return match.groupValues[1].uppercase()
            }
        }
        return null
    }
}
