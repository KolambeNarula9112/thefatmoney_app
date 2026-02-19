class StatesCitiesModel {
  final int id;
  final String stateName;
  final List<CityModel> cities;

  StatesCitiesModel({
    required this.id,
    required this.stateName,
    required this.cities,
  });

  factory StatesCitiesModel.fromJson(Map<String, dynamic> json) {
    return StatesCitiesModel(
      id: json['id'] ?? 0,
      stateName: json['stateName'] ?? '',
      cities: (json['cities'] as List<dynamic>?)
              ?.map((city) => CityModel.fromJson(city))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stateName': stateName,
      'cities': cities.map((city) => city.toJson()).toList(),
    };
  }
}

class CityModel {
  final int id;
  final String cityName;

  CityModel({
    required this.id,
    required this.cityName,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: json['id'] ?? 0,
      cityName: json['cityName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cityName': cityName,
    };
  }
}