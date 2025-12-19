class SavedDesign {
  final String id;
  final String originalImagePath;
  final String generatedImageUrl;
  final String roomType;
  final String roomStyle;
  final String colorStyle;
  final DateTime savedAt;

  SavedDesign({
    required this.id,
    required this.originalImagePath,
    required this.generatedImageUrl,
    required this.roomType,
    required this.roomStyle,
    required this.colorStyle,
    required this.savedAt,
  });

  // Convert to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'originalImagePath': originalImagePath,
      'generatedImageUrl': generatedImageUrl,
      'roomType': roomType,
      'roomStyle': roomStyle,
      'colorStyle': colorStyle,
      'savedAt': savedAt.toIso8601String(),
    };
  }

  // Create from Map
  factory SavedDesign.fromMap(Map<String, dynamic> map) {
    return SavedDesign(
      id: map['id'],
      originalImagePath: map['originalImagePath'],
      generatedImageUrl: map['generatedImageUrl'],
      roomType: map['roomType'],
      roomStyle: map['roomStyle'],
      colorStyle: map['colorStyle'],
      savedAt: DateTime.parse(map['savedAt']),
    );
  }
}
