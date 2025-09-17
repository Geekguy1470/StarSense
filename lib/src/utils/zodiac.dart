import 'dart:math' as math;

class Zodiac {
  final String name;
  final String symbol;
  final String dateRange;

  const Zodiac({
    required this.name,
    required this.symbol,
    required this.dateRange,
  });
}

Zodiac computeZodiac(DateTime d) {
  final month = d.month;
  final day = d.day;

  if ((month == 3 && day >= 21) || (month == 4 && day <= 19)) {
    return const Zodiac(name: "Aries", symbol: "♈", dateRange: "Mar 21 – Apr 19");
  }
  if ((month == 4 && day >= 20) || (month == 5 && day <= 20)) {
    return const Zodiac(name: "Taurus", symbol: "♉", dateRange: "Apr 20 – May 20");
  }
  if ((month == 5 && day >= 21) || (month == 6 && day <= 20)) {
    return const Zodiac(name: "Gemini", symbol: "♊", dateRange: "May 21 – Jun 20");
  }
  if ((month == 6 && day >= 21) || (month == 7 && day <= 22)) {
    return const Zodiac(name: "Cancer", symbol: "♋", dateRange: "Jun 21 – Jul 22");
  }
  if ((month == 7 && day >= 23) || (month == 8 && day <= 22)) {
    return const Zodiac(name: "Leo", symbol: "♌", dateRange: "Jul 23 – Aug 22");
  }
  if ((month == 8 && day >= 23) || (month == 9 && day <= 22)) {
    return const Zodiac(name: "Virgo", symbol: "♍", dateRange: "Aug 23 – Sep 22");
  }
  if ((month == 9 && day >= 23) || (month == 10 && day <= 22)) {
    return const Zodiac(name: "Libra", symbol: "♎", dateRange: "Sep 23 – Oct 22");
  }
  if ((month == 10 && day >= 23) || (month == 11 && day <= 21)) {
    return const Zodiac(name: "Scorpio", symbol: "♏", dateRange: "Oct 23 – Nov 21");
  }
  if ((month == 11 && day >= 22) || (month == 12 && day <= 21)) {
    return const Zodiac(name: "Sagittarius", symbol: "♐", dateRange: "Nov 22 – Dec 21");
  }
  if ((month == 12 && day >= 22) || (month == 1 && day <= 19)) {
    return const Zodiac(name: "Capricorn", symbol: "♑", dateRange: "Dec 22 – Jan 19");
  }
  if ((month == 1 && day >= 20) || (month == 2 && day <= 18)) {
    return const Zodiac(name: "Aquarius", symbol: "♒", dateRange: "Jan 20 – Feb 18");
  }
  return const Zodiac(name: "Pisces", symbol: "♓", dateRange: "Feb 19 – Mar 20");
}

/// Convert zodiac name into its starting degree (Aries=0°, Taurus=30°, …)
double zodiacToDegrees(String name) {
  switch (name.toLowerCase()) {
    case "aries":
      return 0.0;
    case "taurus":
      return 30.0;
    case "gemini":
      return 60.0;
    case "cancer":
      return 90.0;
    case "leo":
      return 120.0;
    case "virgo":
      return 150.0;
    case "libra":
      return 180.0;
    case "scorpio":
      return 210.0;
    case "sagittarius":
      return 240.0;
    case "capricorn":
      return 270.0;
    case "aquarius":
      return 300.0;
    case "pisces":
      return 330.0;
    default:
      return 0.0;
  }
}
