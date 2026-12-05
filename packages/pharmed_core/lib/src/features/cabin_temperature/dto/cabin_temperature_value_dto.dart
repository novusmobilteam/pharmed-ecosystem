/// `/Report/stationTemperatureList` satırı.
///
/// Backend sayısal alanları `decimal` olarak tutar; JSON'da aynı alan bazen
/// `26.0000000000` (double), bazen `15` (int) gelebilir. Doğrudan atama
/// runtime'da `TypeError` fırlatıp tüm listeyi düşürdüğü için sayısal alanlar
/// her zaman `num` üzerinden okunur. [#416]
class CabinTemperatureValueDto {
  final int? id;
  final DateTime? createdDate;
  final int? stationId;
  final String? stationName;
  final int? cabinId;
  final String? cabinName;
  final double? insideTemperature;
  final double? outsideTemperature;
  final double? humidity;
  final int? bottomTemperatureInside;
  final int? topTemperatureInside;
  final int? bottomTemperatureOutside;
  final int? topTemperatureOutside;
  final int? bottomLimitHumidity;
  final int? topLimitHumidity;
  final bool? isInsideTemperatureOutOfRange;
  final bool? isOutsideTemperatureOutOfRange;
  final bool? isHumidityOutOfRange;
  final bool? isOutOfRange;

  CabinTemperatureValueDto({
    this.id,
    this.createdDate,
    this.stationId,
    this.stationName,
    this.cabinId,
    this.cabinName,
    this.insideTemperature,
    this.outsideTemperature,
    this.humidity,
    this.bottomTemperatureInside,
    this.topTemperatureInside,
    this.bottomTemperatureOutside,
    this.topTemperatureOutside,
    this.bottomLimitHumidity,
    this.topLimitHumidity,
    this.isInsideTemperatureOutOfRange,
    this.isOutsideTemperatureOutOfRange,
    this.isHumidityOutOfRange,
    this.isOutOfRange,
  });

  factory CabinTemperatureValueDto.fromJson(Map<String, dynamic> json) {
    return CabinTemperatureValueDto(
      id: (json["id"] as num?)?.toInt(),
      createdDate: json['dateTime'] is String ? DateTime.tryParse(json['dateTime'] as String) : null,
      stationId: (json["stationId"] as num?)?.toInt(),
      stationName: json["stationName"],
      cabinId: (json["cabinId"] as num?)?.toInt(),
      cabinName: json["cabinName"],
      insideTemperature: (json["insideTemperature"] as num?)?.toDouble(),
      outsideTemperature: (json["outsideTemperature"] as num?)?.toDouble(),
      humidity: (json["humidity"] as num?)?.toDouble(),
      bottomTemperatureInside: (json["bottomTemperatureInside"] as num?)?.toInt(),
      topTemperatureInside: (json["topTemperatureInside"] as num?)?.toInt(),
      bottomTemperatureOutside: (json["bottomTemperatureOutside"] as num?)?.toInt(),
      topTemperatureOutside: (json["topTemperatureOutside"] as num?)?.toInt(),
      bottomLimitHumidity: (json["bottomLimitHumidity"] as num?)?.toInt(),
      topLimitHumidity: (json["topLimitHumidity"] as num?)?.toInt(),
      isInsideTemperatureOutOfRange: json["isInsideTemperatureOutOfRange"],
      isOutsideTemperatureOutOfRange: json["isOutsideTemperatureOutOfRange"],
      isHumidityOutOfRange: json["isHumidityOutOfRange"],
      isOutOfRange: json["isOutOfRange"],
    );
  }
}
