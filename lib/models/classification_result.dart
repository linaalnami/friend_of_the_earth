class CnnPrediction {
  final String predictedClass;
  final double confidence;
  final Map<String, double> allPredictions;

  CnnPrediction({
    required this.predictedClass,
    required this.confidence,
    this.allPredictions = const {},
  });

  factory CnnPrediction.fromMap(Map<String, dynamic> map) {
    return CnnPrediction(
      predictedClass: map['predictedClass'] ?? '',
      confidence: (map['confidence'] ?? 0.0).toDouble(),
      allPredictions: Map<String, double>.from(map['allPredictions'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'predictedClass': predictedClass,
      'confidence': confidence,
      'allPredictions': allPredictions,
    };
  }
}

class GeminiPrediction {
  final String wasteClassification;
  final String confidenceAssessment;
  final List<String> recyclingTips;
  final String environmentalImpact;
  final String properDisposalMethod;
  final String? error;

  GeminiPrediction({
    required this.wasteClassification,
    required this.confidenceAssessment,
    required this.recyclingTips,
    required this.environmentalImpact,
    required this.properDisposalMethod,
    this.error,
  });

  factory GeminiPrediction.fromMap(Map<String, dynamic> map) {
    return GeminiPrediction(
      wasteClassification: map['wasteClassification'] ?? '',
      confidenceAssessment: map['confidenceAssessment'] ?? '',
      recyclingTips: List<String>.from(map['recyclingTips'] ?? []),
      environmentalImpact: map['environmentalImpact'] ?? '',
      properDisposalMethod: map['properDisposalMethod'] ?? '',
      error: map['error'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'wasteClassification': wasteClassification,
      'confidenceAssessment': confidenceAssessment,
      'recyclingTips': recyclingTips,
      'environmentalImpact': environmentalImpact,
      'properDisposalMethod': properDisposalMethod,
      'error': error,
    };
  }
}

class ClassificationResult {
  final CnnPrediction cnnPrediction;
  final GeminiPrediction geminiPrediction;

  ClassificationResult({
    required this.cnnPrediction,
    required this.geminiPrediction,
  });

  factory ClassificationResult.fromMap(Map<String, dynamic> map) {
    return ClassificationResult(
      cnnPrediction: CnnPrediction.fromMap(map['cnnPrediction'] ?? {}),
      geminiPrediction: GeminiPrediction.fromMap(map['geminiPrediction'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cnnPrediction': cnnPrediction.toMap(),
      'geminiPrediction': geminiPrediction.toMap(),
    };
  }
}
