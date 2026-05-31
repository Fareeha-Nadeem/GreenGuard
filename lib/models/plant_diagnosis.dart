class PlantDiagnosis {
  final String plantName;
  final String condition;
  final double confidence;
  final DateTime timestamp;
  final String? imagePath;
  final String? imageUrl;

  PlantDiagnosis({
    required this.plantName,
    required this.condition,
    required this.confidence,
    required this.timestamp,
    this.imagePath,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'plantName': plantName,
      'condition': condition,
      'confidence': confidence,
      'timestamp': timestamp.toIso8601String(),
      'imagePath': imagePath,
      'imageUrl': imageUrl,
    };
  }

  factory PlantDiagnosis.fromMap(Map<String, dynamic> map) {
    return PlantDiagnosis(
      plantName: map['plantName'] ?? '',
      condition: map['condition'] ?? '',
      confidence: (map['confidence'] ?? 0.0).toDouble(),
      timestamp: DateTime.parse(map['timestamp']),
      imagePath: map['imagePath'],
      imageUrl: map['imageUrl'],
    );
  }
}