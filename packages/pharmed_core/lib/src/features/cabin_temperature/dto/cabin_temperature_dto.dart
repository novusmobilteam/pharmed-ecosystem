import 'package:pharmed_core/pharmed_core.dart';

class CabinTemperatureDto {
  final int? id;
  final StationDTO? station;
  final CabinDTO? cabin;
  final int? bottomTemperatureInside;
  final int? topTemperatureInside;
  final int? bottomTemperatureOutside;
  final int? topTemperatureOutside;
  final int? bottomLimitHumidity;
  final int? topLimitHumidity;

  CabinTemperatureDto({
    this.id,
    this.station,
    this.cabin,
    this.bottomTemperatureInside,
    this.topTemperatureInside,
    this.bottomTemperatureOutside,
    this.topTemperatureOutside,
    this.bottomLimitHumidity,
    this.topLimitHumidity,
  });

  factory CabinTemperatureDto.fromJson(Map<String, dynamic> json) {
    return CabinTemperatureDto(
      id: (json["id"] as num?)?.toInt(),
      station: json['cabinTemperatureControlStation'] != null
          ? StationDTO.fromJson(json['cabinTemperatureControlStation'])
          : null,
      cabin: json['cabin'] != null ? CabinDTO.fromJson(json['cabin']) : null,
      bottomTemperatureInside: (json["bottomTemperatureInside"] as num?)?.toInt(),
      topTemperatureInside: (json["topTemperatureInside"] as num?)?.toInt(),
      bottomTemperatureOutside: (json["bottomTemperatureOutside"] as num?)?.toInt(),
      topTemperatureOutside: (json["topTemperatureOutside"] as num?)?.toInt(),
      bottomLimitHumidity: (json["bottomLimitHumidity"] as num?)?.toInt(),
      topLimitHumidity: (json["topLimitHumidity"] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "stationId": station?.id,
      "cabinId": cabin?.id,
      "bottomTemperatureInside": bottomTemperatureInside,
      "topTemperatureInside": topTemperatureInside,
      "bottomTemperatureOutside": bottomTemperatureOutside,
      "topTemperatureOutside": topTemperatureOutside,
      "bottomLimitHumidity": bottomLimitHumidity,
      "topLimitHumidity": topLimitHumidity,
    };
  }
}
