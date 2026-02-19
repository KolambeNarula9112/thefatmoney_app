class TfmScoreModel {
  final List<String>? rulesChecked;
  final String? id;
  final String? userId;
  final int? score;
  final List<RuleEvaluation>? ruleEvaluations;
  final List<String>? skippedRules;
  final String? tenant;
  final String? createdBy;
  final String? status; 

  TfmScoreModel({
    this.rulesChecked,
    this.id,
    this.userId,
    this.score,
    this.ruleEvaluations,
    this.skippedRules,
    this.tenant,
    this.createdBy,
    this.status, 
  });

  factory TfmScoreModel.fromJson(Map<String, dynamic> json) {
    try {
      return TfmScoreModel(
        rulesChecked: json['rulesChecked'] != null 
            ? (json['rulesChecked'] is List 
                ? (json['rulesChecked'] as List).map((item) => item.toString()).toList().cast<String>()
                : <String>[])
            : <String>[],
        id: json['_id']?.toString(),
        userId: (json['userId'] ?? json['usedId'])?.toString(), 
        score: json['score'] is int ? json['score'] : 
               json['score'] is String ? int.tryParse(json['score']) : null,
        ruleEvaluations: (json['ruleEvaluations'] as List<dynamic>?)
            ?.map((e) => RuleEvaluation.fromJson(e))
            .toList(),
        skippedRules: json['skippedRules'] != null 
            ? (json['skippedRules'] is List 
                ? (json['skippedRules'] as List).map((item) {
                    if (item is String) {
                      return item;
                    } else if (item is Map<String, dynamic>) {
                      return item['factor']?.toString() ?? '';
                    } else {
                      return item.toString();
                    }
                  }).toList().cast<String>()
                : <String>[])
            : <String>[],
        tenant: json['tenant']?.toString(),
        createdBy: json['createdBy']?.toString(),
        status: json['status']?.toString(),
      );
    } catch (e) {
      // print("Error parsing TfmScoreModel: $e");
      // print("JSON data: $json");
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'rulesChecked': rulesChecked,
      '_id': id,
      'userId': userId,
      'score': score,
      'ruleEvaluations': ruleEvaluations?.map((e) => e.toJson()).toList(),
      'skippedRules': skippedRules,
      'tenant': tenant,
      'createdBy': createdBy,
      'status': status, 
    };
  }
}

class RuleEvaluation {
  final String? id;
  final String? factor;
  final dynamic userValue;
  final int? score;

  RuleEvaluation({
    this.id,
    this.factor,
    this.userValue,
    this.score,
  });

  factory RuleEvaluation.fromJson(Map<String, dynamic> json) {
    return RuleEvaluation(
      id: json['_id'],
      factor: json['factor'],
      userValue: json['userValue'],
      score: json['score'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'factor': factor,
      'userValue': userValue,
      'score': score,
    };
  }
}
