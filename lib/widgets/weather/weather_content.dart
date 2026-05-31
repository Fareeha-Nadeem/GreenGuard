import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/weather_service.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import 'weather_detail_card.dart';

class WeatherContent extends StatelessWidget {
  final WeatherData weather;

  const WeatherContent({
    super.key,
    required this.weather,
  });

  String t(BuildContext context, String key) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    if (!isUrdu) {
      switch (key) {
        case 'feelsLike': return 'Feels like';
        case 'humidity': return 'Humidity';
        case 'windSpeed': return 'Wind Speed';
        case 'pressure': return 'Pressure';
        case 'importantNote': return 'Important Note';
      // Weather condition translations
        case 'clear': return 'Clear';
        case 'sunny': return 'Sunny';
        case 'cloudy': return 'Cloudy';
        case 'rain': return 'Rain';
        case 'drizzle': return 'Drizzle';
        case 'shower': return 'Shower';
        case 'thunderstorm': return 'Thunderstorm';
        case 'storm': return 'Storm';
        case 'mist': return 'Mist';
        case 'fog': return 'Fog';
        case 'snow': return 'Snow';
        default: return key;
      }
    } else {
      switch (key) {
        case 'feelsLike': return 'محسوس ہوتا ہے';
        case 'humidity': return 'نمی';
        case 'windSpeed': return 'ہوا کی رفتار';
        case 'pressure': return 'دباؤ';
        case 'importantNote': return 'اہم نوٹ';
      // Weather condition translations
        case 'clear': return 'صاف';
        case 'sunny': return 'دھوپ';
        case 'cloudy': return 'ابر آلود';
        case 'rain': return 'بارش';
        case 'drizzle': return 'بوندا باندی';
        case 'shower': return 'بارش';
        case 'thunderstorm': return 'طوفان';
        case 'storm': return 'آندھی';
        case 'mist': return 'دھند';
        case 'fog': return 'کہر';
        case 'snow': return 'برف';
        default: return key;
      }
    }
  }

  String _getAccuratePlantCareAdvice(BuildContext context, WeatherData weather) {
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    final condition = weather.condition.toLowerCase();
    final temp = weather.temperature;
    final humidity = weather.humidity;

    if (!isUrdu) {
      // Clear/Sunny conditions
      if (condition.contains('clear') || condition.contains('sunny')) {
        if (temp > 30) {
          return 'High temperature detected! Water your plants in the morning or evening to prevent evaporation. Consider providing shade for sensitive plants.';
        } else if (temp > 25) {
          return 'Sunny day! Your plants need extra water today. Check soil moisture and water if dry.';
        } else {
          return 'Good weather for plant growth. Maintain regular watering schedule.';
        }
      }
      // Cloudy conditions
      else if (condition.contains('cloud')) {
        if (humidity > 70) {
          return 'Cloudy with high humidity. Reduce watering as soil will stay moist longer. Check for fungal growth.';
        } else {
          return 'Cloudy weather. Plants need less water today. Wait for soil to dry before next watering.';
        }
      }
      // Rain conditions
      else if (condition.contains('rain') || condition.contains('drizzle') || condition.contains('shower')) {
        return 'Rainy weather detected! Skip watering today. Natural rain will provide enough moisture. Ensure proper drainage.';
      }
      // Thunderstorm
      else if (condition.contains('thunder') || condition.contains('storm')) {
        return 'Stormy weather! Protect potted plants from strong winds. Avoid watering as heavy rain may cause waterlogging.';
      }
      // Mist/Fog
      else if (condition.contains('mist') || condition.contains('fog')) {
        return 'Foggy conditions. High moisture in air. Reduce watering frequency to prevent root rot.';
      }
      // Snow
      else if (condition.contains('snow')) {
        return 'Snowy weather! Bring sensitive plants indoors. Avoid watering as cold temperatures can freeze roots.';
      }
      // Hot and dry
      else if (temp > 35) {
        return 'Extreme heat alert! Water deeply in early morning. Mulch to retain moisture. Watch for wilting signs.';
      }
      // Cold conditions
      else if (temp < 10) {
        return 'Cold weather! Reduce watering frequency. Protect sensitive plants from frost.';
      }
      // Default advice based on temperature and humidity
      else {
        if (humidity > 80) {
          return 'High humidity detected. Hold off on watering to prevent overwatering and fungal issues.';
        } else if (humidity < 40) {
          return 'Dry air conditions. Your plants may need more frequent watering. Check soil moisture regularly.';
        } else {
          return 'Weather conditions are moderate. Maintain regular plant care routine. Check soil before watering.';
        }
      }
    } else {

      // Clear/Sunny conditions
      if (condition.contains('clear') || condition.contains('sunny')) {
        if (temp > 30) {
          return 'زیادہ درجہ حرارت کا پتہ چلا! اپنے پودوں کو صبح یا شام کو پانی دیں تاکہ بخارات کو روکا جا سکے۔ حساس پودوں کے لیے سایہ فراہم کرنے پر غور کریں۔';
        } else if (temp > 25) {
          return 'دھوپ والا دن! آپ کے پودوں کو آج اضافی پانی کی ضرورت ہے۔ مٹی کی نمی چیک کریں اور اگر خشک ہو تو پانی دیں۔';
        } else {
          return 'پودوں کی نشوونما کے لیے اچھا موسم۔ باقاعدہ پانی دینے کا شیڈول برقرار رکھیں۔';
        }
      }
      // Cloudy conditions
      else if (condition.contains('cloud')) {
        if (humidity > 70) {
          return 'زیادہ نمی کے ساتھ ابر آلود۔ پانی دینا کم کریں کیونکہ مٹی زیادہ دیر تک نم رہے گی۔ فنگل کی افزائش کی جانچ کریں۔';
        } else {
          return 'ابر آلود موسم۔ پودوں کو آج کم پانی کی ضرورت ہے۔ اگلے پانی دینے سے پہلے مٹی کے خشک ہونے کا انتظار کریں۔';
        }
      }
      // Rain conditions
      else if (condition.contains('rain') || condition.contains('drizzle') || condition.contains('shower')) {
        return 'بارش کا موسم! آج پانی دینا چھوڑ دیں۔ قدرتی بارش کافی نمی فراہم کرے گی۔ مناسب نکاسی کو یقینی بنائیں۔';
      }
      // Thunderstorm
      else if (condition.contains('thunder') || condition.contains('storm')) {
        return 'طوفانی موسم! گملوں والے پودوں کو تیز ہواؤں سے بچائیں۔ پانی دینے سے گریز کریں کیونکہ بھاری بارش پانی بھرنے کا سبب بن سکتی ہے۔';
      }
      // Mist/Fog
      else if (condition.contains('mist') || condition.contains('fog')) {
        return 'دھند کے حالات۔ ہوا میں زیادہ نمی۔ جڑوں کو سڑنے سے بچانے کے لیے پانی دینے کی فریکوئنسی کم کریں۔';
      }
      // Snow
      else if (condition.contains('snow')) {
        return 'برفانی موسم! حساس پودوں کو اندر لے آئیں۔ پانی دینے سے گریز کریں کیونکہ سرد درجہ حرارت جڑوں کو منجمد کر سکتا ہے۔';
      }
      // Hot and dry
      else if (temp > 35) {
        return 'شدید گرمی کا الرٹ! صبح سویرے گہرا پانی دیں۔ نمی برقرار رکھنے کے لیے ملچ کریں۔ مرجھانے کی علامات پر نظر رکھیں۔';
      }
      // Cold conditions
      else if (temp < 10) {
        return 'سرد موسم! پانی دینے کی فریکوئنسی کم کریں۔ حساس پودوں کو ٹھنڈ سے بچائیں۔';
      }
      // Default advice based on temperature and humidity
      else {
        if (humidity > 80) {
          return 'زیادہ نمی کا پتہ چلا۔ ضرورت سے زیادہ پانی دینے اور فنگل مسائل کو روکنے کے لیے پانی دینا روک دیں۔';
        } else if (humidity < 40) {
          return 'خشک ہوا کے حالات۔ آپ کے پودوں کو زیادہ بار بار پانی دینے کی ضرورت پڑ سکتی ہے۔ مٹی کی نمی کو باقاعدگی سے چیک کریں۔';
        } else {
          return 'موسم کے حالات معتدل ہیں۔ باقاعدہ پودوں کی دیکھ بھال کا معمول برقرار رکھیں۔ پانی دینے سے پہلے مٹی چیک کریں۔';
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isUrdu = localeProvider.locale.languageCode == 'ur';

    // Translate weather condition
    String getTranslatedCondition() {
      final condition = weather.condition.toLowerCase();
      if (condition.contains('clear')) return t(context, 'clear');
      if (condition.contains('sunny')) return t(context, 'sunny');
      if (condition.contains('cloud')) return t(context, 'cloudy');
      if (condition.contains('rain')) return t(context, 'rain');
      if (condition.contains('drizzle')) return t(context, 'drizzle');
      if (condition.contains('shower')) return t(context, 'shower');
      if (condition.contains('thunder')) return t(context, 'thunderstorm');
      if (condition.contains('storm')) return t(context, 'storm');
      if (condition.contains('mist')) return t(context, 'mist');
      if (condition.contains('fog')) return t(context, 'fog');
      if (condition.contains('snow')) return t(context, 'snow');
      return weather.condition;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Main Weather Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                weather.getWeatherColor().withOpacity(0.25),
                weather.getWeatherColor().withOpacity(0.1),
                Colors.transparent,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: weather.getWeatherColor().withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${weather.temperature.round()}',
                          style: GoogleFonts.poppins(
                            fontSize: 52,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : weather.getWeatherColor(),
                            height: 1,
                          ),
                        ),
                        Text(
                          '°C',
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white70 : weather.getWeatherColor(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${t(context, 'feelsLike')} ${weather.feelsLike.round()}°C',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            weather.getWeatherColor(),
                            weather.getWeatherColor().withOpacity(0.7),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        getTranslatedCondition(),
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      weather.getWeatherColor().withOpacity(0.3),
                      weather.getWeatherColor().withOpacity(0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  weather.getWeatherIcon(),
                  size: 55,
                  color: weather.getWeatherColor(),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Weather Details Grid
        LayoutBuilder(
          builder: (context, constraints) {
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
              children: [
                WeatherDetailCard(
                  icon: Icons.water_drop_rounded,
                  label: t(context, 'humidity'),
                  value: '${weather.humidity.round()}%',
                  color: Colors.blue,
                ),
                WeatherDetailCard(
                  icon: Icons.air_rounded,
                  label: t(context, 'windSpeed'),
                  value: '${weather.windSpeed.toStringAsFixed(1)} km/h',
                  color: Colors.teal,
                ),
                WeatherDetailCard(
                  icon: Icons.compress_rounded,
                  label: t(context, 'pressure'),
                  value: '${weather.pressure} hPa',
                  color: Colors.purple,
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 20),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.red.withOpacity(0.1),
                Colors.orange.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.red.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_rounded,
                  color: Colors.red,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t(context, 'importantNote'),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _getAccuratePlantCareAdvice(context, weather),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}