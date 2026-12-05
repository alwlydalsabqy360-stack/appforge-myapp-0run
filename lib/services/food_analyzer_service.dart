import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../data/food_database.dart';
import '../models/food_item.dart';

class ImageAnalysisResult {
  final String dominantProfile;
  final String visualHintAr;
  final List<FoodItem> suggestedFoods;

  const ImageAnalysisResult({
    required this.dominantProfile,
    required this.visualHintAr,
    required this.suggestedFoods,
  });
}

class FoodAnalyzerService {
  /// تحليل بصري حقيقي لصورة الوجبة عبر قراءة وحدات البكسل وحساب متوسط الألوان
  /// لاقتراح أقرب الأصناف الغذائية من قاعدة البيانات المحلية.
  static Future<ImageAnalysisResult> analyzeFoodImage(String imagePath) async {
    try {
      final bytes = await File(imagePath).readAsBytes();
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: 64,
        targetHeight: 64,
      );
      final frame = await codec.getNextFrame();
      final byteData =
          await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);

      if (byteData == null) {
        return _defaultSuggestions();
      }

      double totalR = 0, totalG = 0, totalB = 0;
      final pixelCount = byteData.lengthInBytes ~/ 4;
      for (int i = 0; i < byteData.lengthInBytes; i += 4) {
        totalR += byteData.getUint8(i);
        totalG += byteData.getUint8(i + 1);
        totalB += byteData.getUint8(i + 2);
      }

      final avgR = totalR / pixelCount;
      final avgG = totalG / pixelCount;
      final avgB = totalB / pixelCount;

      // تصنيف بصري بناءً على توازن الألوان في الطبق
      if (avgG > avgR * 1.04 && avgG > avgB * 1.08) {
        return ImageAnalysisResult(
          dominantProfile: 'أطعمة خضراء / سلطات وألياف',
          visualHintAr:
              'رصدت الكاميرا طيفاً أخضر غالباً — يبدو الطبق سلطة، تبولة، أفوكادو أو خضروات طازجة.',
          suggestedFoods: FoodDatabase.items
              .where((f) =>
                  f.id == 'tabbouleh' ||
                  f.id == 'green_salad' ||
                  f.id == 'avocado' ||
                  f.id == 'broccoli_steamed' ||
                  f.id == 'grape_leaves')
              .toList(),
        );
      } else if (avgR > 165 && avgG > 115 && avgB < 110) {
        return ImageAnalysisResult(
          dominantProfile: 'أطباق رئيسية مشوية أو أرز متبل',
          visualHintAr:
              'رصدت الكاميرا ألواناً ذهبية ودافئة — غالباً كبسة، مندي، دجاج مشوي أو مخبوزات.',
          suggestedFoods: FoodDatabase.items
              .where((f) =>
                  f.id == 'kabsa_chicken' ||
                  f.id == 'mandi_lamb' ||
                  f.id == 'grilled_chicken_breast' ||
                  f.id == 'shawarma_chicken' ||
                  f.id == 'sambosa_fried')
              .toList(),
        );
      } else if (avgR > 180 && avgG > 175 && avgB > 160) {
        return ImageAnalysisResult(
          dominantProfile: 'ألبان أو أرز أبيض أو حمص',
          visualHintAr:
              'رصدت الكاميرا ألواناً فاتحة — يرجح وجود أرز بسمتي، لبنة، زبادي يوناني أو حمص.',
          suggestedFoods: FoodDatabase.items
              .where((f) =>
                  f.id == 'basmati_rice' ||
                  f.id == 'hummus' ||
                  f.id == 'labneh' ||
                  f.id == 'greek_yogurt' ||
                  f.id == 'halloumi_grilled')
              .toList(),
        );
      } else {
        return ImageAnalysisResult(
          dominantProfile: 'وجبة متكاملة / لحوم أو تمور',
          visualHintAr:
              'تم تحليل الإضاءة والألوان — اختر الصنف الأقرب لوجبتك أو ابحث بالاسم.',
          suggestedFoods: FoodDatabase.items
              .where((f) =>
                  f.id == 'shuwa_omani' ||
                  f.id == 'beef_steak_lean' ||
                  f.id == 'salmon_grilled' ||
                  f.id == 'dates_khalas' ||
                  f.id == 'foul_medames')
              .toList(),
        );
      }
    } catch (e) {
      debugPrint('Image analysis error: $e');
      return _defaultSuggestions();
    }
  }

  static ImageAnalysisResult _defaultSuggestions() {
    return ImageAnalysisResult(
      dominantProfile: 'اقتراحات سريعة',
      visualHintAr: 'اختر الصنف المطابق لصورة وجبتك لحساب السعرات والدهون بدقة.',
      suggestedFoods: FoodDatabase.items.take(6).toList(),
    );
  }

  /// بحث حقيقي عبر واجهة Open Food Facts API باستخدام الباركود
  static Future<FoodItem?> lookupBarcode(String barcode) async {
    final clean = barcode.trim();
    if (clean.isEmpty) return null;
    try {
      final uri = Uri.parse(
        'https://world.openfoodfacts.org/api/v0/product/$clean.json',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['status'] != 1) return null;
      final product = data['product'] as Map<String, dynamic>?;
      if (product == null) return null;

      final nutriments =
          product['nutriments'] as Map<String, dynamic>? ?? <String, dynamic>{};
      final name = (product['product_name_ar'] as String?)?.trim().isNotEmpty == true
          ? product['product_name_ar'] as String
          : (product['product_name'] as String? ?? 'منتج باركود $clean');

      final kcal = (nutriments['energy-kcal_100g'] as num?)?.toDouble() ?? 0;
      final fat = (nutriments['fat_100g'] as num?)?.toDouble() ?? 0;
      final satFat = (nutriments['saturated-fat_100g'] as num?)?.toDouble() ?? 0;
      final protein = (nutriments['proteins_100g'] as num?)?.toDouble() ?? 0;
      final carbs = (nutriments['carbohydrates_100g'] as num?)?.toDouble() ?? 0;
      final fiber = (nutriments['fiber_100g'] as num?)?.toDouble() ?? 0;

      return FoodItem(
        id: 'barcode_$clean',
        nameAr: name,
        nameEn: product['product_name'] as String? ?? '',
        category: 'منتجات ممسوحة',
        caloriesPer100g: kcal,
        fatPer100g: fat,
        saturatedFatPer100g: satFat,
        proteinPer100g: protein,
        carbsPer100g: carbs,
        fiberPer100g: fiber,
        defaultServingGrams: 100,
        servingDescription: 'لكل 100 جم',
      );
    } catch (_) {
      return null;
    }
  }
}
