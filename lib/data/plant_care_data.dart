// lib/data/plant_care_data.dart

class PlantCareData {
  // Complete care data for all 10 plants
  static final Map<String, Map<String, dynamic>> _careData = {
    'Rose': {
      'healthy': {
        'watering': '💧 Water 2-3 times per week. Water at base early morning. Keep soil moist but not waterlogged.',
        'fertilizer': '🌱 Use rose fertilizer (10-10-10) every 4-6 weeks during growing season (spring to fall).',
        'sunlight': '☀️ Needs 6-8 hours of direct sunlight daily. Morning sun is best.',
        'temperature': '🌡️ Ideal: 18-25°C (64-77°F). Protect from extreme heat.',
        'soil': '🪴 Well-draining loamy soil with organic matter. pH 6.0-6.5.',
        'careTip': '🌹 Prune dead or diseased branches in early spring. Mulch to retain moisture.',
        'recoveryTime': 'Maintaining health',
        'severity': 'None',
      },
      'unhealthy': {
        'watering': '💧 Reduce watering. Water only at base. Let top 2 inches dry out. Avoid wetting leaves.',
        'fertilizer': '🚫 Stop fertilizing until plant recovers. Then use half-strength organic fertilizer.',
        'sunlight': '☀️ Ensure 6+ hours sunlight for recovery. Morning sun preferred.',
        'temperature': '🌡️ Maintain 18-25°C. Avoid temperature stress.',
        'soil': '🪴 Check drainage. Add perlite if waterlogging. Remove fallen leaves.',
        'careTip': '🍃 Remove all infected leaves. Apply neem oil weekly. Improve air circulation.',
        'recoveryTime': '2-4 weeks',
        'severity': 'Moderate to Severe',
      },
    },
    'Lemon': {
      'healthy': {
        'watering': '💧 Water deeply when top 2 inches soil is dry (every 5-7 days). Reduce in winter.',
        'fertilizer': '🌱 Use citrus fertilizer (6-6-6) every 6 weeks during growing season.',
        'sunlight': '☀️ Needs 8-12 hours of full sun daily.',
        'temperature': '🌡️ Ideal: 15-30°C (59-86°F). Protect from frost.',
        'soil': '🪴 Well-draining slightly acidic soil (pH 6.0-7.0). Use citrus potting mix.',
        'careTip': '🍋 Yellow leaves? Check drainage. Add iron supplement if needed.',
        'recoveryTime': 'Maintaining health',
        'severity': 'None',
      },
      'unhealthy': {
        'watering': '💧 Reduce watering significantly. Let soil dry completely between watering.',
        'fertilizer': '🚫 Stop fertilizing. Flush soil with water if salt buildup.',
        'sunlight': '☀️ Bright indirect light during recovery. Avoid harsh afternoon sun.',
        'temperature': '🌡️ Keep at 18-25°C. Avoid drafts.',
        'soil': '🪴 Repot with fresh well-draining soil if root rot suspected.',
        'careTip': '🍂 Remove yellow/diseased leaves. Check for pests under leaves. Apply neem oil.',
        'recoveryTime': '3-5 weeks',
        'severity': 'Moderate',
      },
    },
    'AloeVera': {
      'healthy': {
        'watering': '💧 Water deeply every 2-3 weeks. Let soil dry completely between watering.',
        'fertilizer': '🌱 Use cactus fertilizer (1-1-1) once in spring and summer only.',
        'sunlight': '☀️ Bright indirect light. Protect from harsh afternoon sun.',
        'temperature': '🌡️ Ideal: 13-27°C (55-80°F).',
        'soil': '🪴 Sandy cactus/succulent mix. Terracotta pot recommended.',
        'careTip': '🌵 Wipe leaves with damp cloth. Rotate pot for even growth.',
        'recoveryTime': 'Maintaining health',
        'severity': 'None',
      },
      'unhealthy': {
        'watering': '💧 STOP watering immediately. Check for root rot. Water only when soil bone dry.',
        'fertilizer': '🚫 No fertilizer until fully recovered (2-3 months).',
        'sunlight': '☀️ Move to indirect light. No direct sun during recovery.',
        'temperature': '🌡️ Keep at 18-24°C. Away from cold drafts.',
        'soil': '🪴 Repot with fresh dry cactus mix. Remove rotten roots.',
        'careTip': '🍂 Remove mushy leaves. Let cut ends callus. Reduce humidity.',
        'recoveryTime': '4-8 weeks',
        'severity': 'Severe if overwatered',
      },
    },
    'Tomato': {
      'healthy': {
        'watering': '💧 Water deeply 2-3 times per week. Keep soil consistently moist. Water at base.',
        'fertilizer': '🌱 Use tomato fertilizer (5-10-10) every 2 weeks during fruiting.',
        'sunlight': '☀️ Needs 6-8 hours direct sunlight daily.',
        'temperature': '🌡️ Ideal: 20-25°C (68-77°F).',
        'soil': '🪴 Well-draining rich soil (pH 6.2-6.8). Add compost.',
        'careTip': '🍅 Stake plants for support. Remove lower leaves for air circulation.',
        'recoveryTime': 'Maintaining health',
        'severity': 'None',
      },
      'unhealthy': {
        'watering': '💧 Water at base only. Avoid overhead watering. Mulch to prevent splash.',
        'fertilizer': '🚫 Stop fertilizing. Flush soil with water.',
        'sunlight': '☀️ Ensure good air circulation. Morning sun preferred.',
        'temperature': '🌡️ Maintain 20-25°C. Reduce humidity.',
        'soil': '🪴 Remove affected leaves. Don\'t compost them. Rotate crops next year.',
        'careTip': '🍅 Remove infected leaves immediately. Apply copper fungicide. Stake for airflow.',
        'recoveryTime': '2-3 weeks',
        'severity': 'Moderate to Severe',
      },
    },
    'Potato': {
      'healthy': {
        'watering': '💧 Water 1-2 inches per week. Keep soil evenly moist but not waterlogged.',
        'fertilizer': '🌱 Use low nitrogen, high phosphorus fertilizer at planting.',
        'sunlight': '☀️ Full sun (6-8 hours daily).',
        'temperature': '🌡️ Ideal: 15-20°C (59-68°F).',
        'soil': '🪴 Loose, well-draining sandy loam (pH 5.0-6.5).',
        'careTip': '🥔 Hill soil around stems as plants grow. Mulch to retain moisture.',
        'recoveryTime': 'Maintaining health',
        'severity': 'None',
      },
      'unhealthy': {
        'watering': '💧 Reduce watering. Ensure soil drains well. Water in morning only.',
        'fertilizer': '🚫 Stop fertilizing. Test soil for nutrient balance.',
        'sunlight': '☀️ Ensure good air circulation between plants.',
        'temperature': '🌡️ Avoid high humidity and wet conditions.',
        'soil': '🪪 Remove affected plants immediately. Don\'t plant potatoes in same spot for 3 years.',
        'careTip': '🥔 Destroy infected plants. Use disease-free seed potatoes next season.',
        'recoveryTime': 'N/A - Remove plant',
        'severity': 'Severe',
      },
    },
    'Mint': {
      'healthy': {
        'watering': '💧 Keep soil consistently moist. Water when top inch feels dry.',
        'fertilizer': '🌱 Use balanced fertilizer every 4 weeks during growing season.',
        'sunlight': '☀️ Partial shade to full sun (4-6 hours).',
        'temperature': '🌡️ Ideal: 15-25°C (59-77°F).',
        'soil': '🪴 Rich, moist, well-draining soil.',
        'careTip': '🌿 Pinch back growing tips for bushier growth. Harvest regularly.',
        'recoveryTime': 'Maintaining health',
        'severity': 'None',
      },
      'unhealthy': {
        'watering': '💧 Reduce watering. Let soil dry slightly between watering.',
        'fertilizer': '🚫 Stop fertilizing. Use compost instead.',
        'sunlight': '☀️ Ensure good air circulation. Morning sun preferred.',
        'temperature': '🌡️ Maintain moderate temperature. Avoid humidity.',
        'soil': '🪴 Remove affected leaves. Don\'t overcrowd plants.',
        'careTip': '🌿 Remove rust-infected leaves. Apply neem oil. Water at base only.',
        'recoveryTime': '2-3 weeks',
        'severity': 'Mild to Moderate',
      },
    },
    'MoneyPlant': {
      'healthy': {
        'watering': '💧 Water when top soil feels dry (every 5-7 days).',
        'fertilizer': '🌱 Balanced liquid fertilizer monthly during growing season.',
        'sunlight': '☀️ Bright indirect light. Avoid direct sun.',
        'temperature': '🌡️ Ideal: 18-30°C (64-86°F).',
        'soil': '🪴 Well-draining potting mix.',
        'careTip': '💚 Wipe leaves with damp cloth. Rotate pot for even growth.',
        'recoveryTime': 'Maintaining health',
        'severity': 'None',
      },
      'unhealthy': {
        'watering': '💧 Reduce watering. Check roots for rot.',
        'fertilizer': '🚫 Stop fertilizing until recovery.',
        'sunlight': '☀️ Move to brighter indirect light.',
        'temperature': '🌡️ Keep at 18-25°C. Away from drafts.',
        'soil': '🪴 Repot with fresh soil if root rot suspected.',
        'careTip': '💚 Remove yellow leaves. Check for overwatering. Improve drainage.',
        'recoveryTime': '3-4 weeks',
        'severity': 'Moderate',
      },
    },
    'Tulsi': {
      'healthy': {
        'watering': '💧 Water when soil surface feels dry. Regular watering.',
        'fertilizer': '🌱 Organic fertilizer every 4-6 weeks.',
        'sunlight': '☀️ Needs 6-8 hours direct sunlight.',
        'temperature': '🌡️ Ideal: 21-30°C (70-86°F).',
        'soil': '🪴 Well-draining fertile soil.',
        'careTip': '🌿 Pinch flowers for leaf growth. Harvest leaves regularly.',
        'recoveryTime': 'Maintaining health',
        'severity': 'None',
      },
      'unhealthy': {
        'watering': '💧 Reduce watering. Water at base only.',
        'fertilizer': '🚫 Stop fertilizing. Use compost tea.',
        'sunlight': '☀️ Ensure 6+ hours sunlight for recovery.',
        'temperature': '🌡️ Maintain warm temperature. Protect from cold.',
        'soil': '🪴 Remove affected leaves. Improve drainage.',
        'careTip': '🌿 Remove infected leaves. Apply neem oil. Good air circulation.',
        'recoveryTime': '2-3 weeks',
        'severity': 'Mild to Moderate',
      },
    },
    'Jasmine': {
      'healthy': {
        'watering': '💧 Water regularly. Keep soil moist but not soggy.',
        'fertilizer': '🌱 High phosphorus fertilizer for blooming.',
        'sunlight': '☀️ Full sun to partial shade (4-6 hours).',
        'temperature': '🌡️ Ideal: 20-35°C (68-95°F).',
        'soil': '🪴 Well-draining fertile soil.',
        'careTip': '🌸 Prune after flowering. Support climbing varieties.',
        'recoveryTime': 'Maintaining health',
        'severity': 'None',
      },
      'unhealthy': {
        'watering': '💧 Reduce watering. Check drainage.',
        'fertilizer': '🚫 Stop fertilizing. Flush soil.',
        'sunlight': '☀️ Ensure good air circulation.',
        'temperature': '🌡️ Maintain 20-30°C.',
        'soil': '🪴 Remove affected leaves. Don\'t overcrowd.',
        'careTip': '🌸 Remove infected leaves. Apply fungicide. Improve air flow.',
        'recoveryTime': '3-4 weeks',
        'severity': 'Moderate',
      },
    },
    'Apple': {
      'healthy': {
        'watering': '💧 Deep watering once a week during growing season.',
        'fertilizer': '🌱 Balanced fertilizer (10-10-10) in early spring.',
        'sunlight': '☀️ Full sun (8+ hours daily).',
        'temperature': '🌡️ Ideal: 15-25°C (59-77°F).',
        'soil': '🪴 Loamy, well-draining soil (pH 6.0-7.0).',
        'careTip': '🍎 Prune in late winter. Remove fallen leaves and fruit.',
        'recoveryTime': 'Maintaining health',
        'severity': 'None',
      },
      'unhealthy': {
        'watering': '💧 Water at base. Avoid wetting leaves.',
        'fertilizer': '🚫 Stop fertilizing. Rake up fallen leaves.',
        'sunlight': '☀️ Ensure good air circulation between branches.',
        'temperature': '🌡️ Protect from extreme weather.',
        'soil': '🪴 Mulch around base. Remove infected leaves immediately.',
        'careTip': '🍎 Remove affected leaves. Apply fungicide in spring. Plant resistant varieties.',
        'recoveryTime': 'Seasonal',
        'severity': 'Moderate to Severe',
      },
    },
  };

  static Map<String, dynamic> getCare(String plantName, String condition, double confidence) {
    // Find plant (case-insensitive)
    String? matchedPlant;
    for (var key in _careData.keys) {
      if (plantName.toLowerCase() == key.toLowerCase()) {
        matchedPlant = key;
        break;
      }
    }

    if (matchedPlant == null) {
      // Default fallback for any plant
      return {
        'plantName': plantName,
        'condition': condition,
        'confidence': confidence,
        'watering': '💧 Water when soil feels dry. Adjust based on plant needs.',
        'fertilizer': '🌱 Use balanced fertilizer during growing season.',
        'sunlight': '☀️ Provide appropriate light for your plant type.',
        'temperature': '🌡️ Maintain room temperature, avoid extremes.',
        'soil': '🪴 Use well-draining potting mix.',
        'careTip': '🌿 Monitor plant regularly. Remove dead leaves.',
        'recoveryTime': 'Varies',
        'severity': condition.toLowerCase() == 'healthy' ? 'None' : 'Unknown',
      };
    }

    final isHealthy = condition.toLowerCase() == 'healthy';
    final careType = isHealthy ? 'healthy' : 'unhealthy';
    final data = _careData[matchedPlant]![careType];

    return {
      'plantName': matchedPlant,
      'condition': condition,
      'confidence': confidence,
      ...data,
    };
  }
}