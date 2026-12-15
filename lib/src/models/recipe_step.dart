/// One instruction with its own timer.
class RecipeStep {
  const RecipeStep({required this.name, required this.duration});

  final String name;

  /// Steps can take less than a minute, so we keep seconds here.
  final int duration;

  String get time {
    final minutes = (duration ~/ 60).toString().padLeft(2, '0');
    final seconds = (duration % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  factory RecipeStep.fromJson(Map<String, dynamic> json) {
    return RecipeStep(name: json['name'], duration: json['duration']);
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'duration': duration};
  }
}
