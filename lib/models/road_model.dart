class RoadModel {
  final double id;
  final String rNumber;
  final String rName;
  final String authority;
  final String type;
  final double length;
  final double width;
  final double? devWidth;
  final List<List<double>> coordinates; // [lng, lat] pairs (first line of MultiLineString)
  final double minLat;
  final double maxLat;
  final double minLng;
  final double maxLng;

  RoadModel({
    required this.id,
    required this.rNumber,
    required this.rName,
    required this.authority,
    required this.type,
    required this.length,
    required this.width,
    this.devWidth,
    required this.coordinates,
    this.minLat = 0.0,
    this.maxLat = 0.0,
    this.minLng = 0.0,
    this.maxLng = 0.0,
  });

  @pragma('vm:prefer-inline')
  bool isNearBBox(double lat, double lng, double deltaLat, double deltaLng) {
    return lat >= (minLat - deltaLat) &&
        lat <= (maxLat + deltaLat) &&
        lng >= (minLng - deltaLng) &&
        lng <= (maxLng + deltaLng);
  }

  factory RoadModel.fromFeature(Map<String, dynamic> feature) {
    final props = feature['properties'] as Map<String, dynamic>;
    final geom = feature['geometry'] as Map<String, dynamic>;
    final coords = <List<double>>[];

    // MultiLineString or LineString
    if (geom['type'] == 'MultiLineString') {
      final lines = geom['coordinates'] as List;
      if (lines.isNotEmpty) {
        for (final pt in (lines[0] as List)) {
          coords.add([(pt[0] as num).toDouble(), (pt[1] as num).toDouble()]);
        }
      }
    } else if (geom['type'] == 'LineString') {
      for (final pt in (geom['coordinates'] as List)) {
        coords.add([(pt[0] as num).toDouble(), (pt[1] as num).toDouble()]);
      }
    }

    double minLat = double.infinity;
    double maxLat = -double.infinity;
    double minLng = double.infinity;
    double maxLng = -double.infinity;

    for (final pt in coords) {
      final lng = pt[0];
      final lat = pt[1];
      if (lat < minLat) minLat = lat;
      if (lat > maxLat) maxLat = lat;
      if (lng < minLng) minLng = lng;
      if (lng > maxLng) maxLng = lng;
    }

    if (coords.isEmpty) {
      minLat = 0.0;
      maxLat = 0.0;
      minLng = 0.0;
      maxLng = 0.0;
    }

    return RoadModel(
      id: (props['ID'] as num?)?.toDouble() ?? 0,
      rNumber: props['R_NUMBER']?.toString() ?? '',
      rName: props['R_NAME']?.toString() ?? '',
      authority: props['AUTHORITY']?.toString() ?? '',
      type: props['TYPE']?.toString() ?? '',
      length: (props['LENGTH'] as num?)?.toDouble() ?? 0,
      width: (props['WIDTH'] as num?)?.toDouble() ?? 0,
      devWidth: (props['DEV_WIDTH'] as num?)?.toDouble(),
      coordinates: coords,
      minLat: minLat,
      maxLat: maxLat,
      minLng: minLng,
      maxLng: maxLng,
    );
  }

  String get typeLabel {
    switch (type.toUpperCase()) {
      case 'TAR':
        return 'Tar / Asphalt';
      case 'GRV':
        return 'Gravel';
      case 'CNC':
        return 'Concrete';
      case 'CPT':
        return 'Carpet';
      default:
        return type;
    }
  }
}
