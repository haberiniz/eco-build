import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

const kMapTilerKey = String.fromEnvironment('MAPTILER_KEY');
const kZoneName = 'Beauséjour';
const kZoneCenter = LatLng(36.880000, 7.750000);
const kZonePolygon = <LatLng>[
  LatLng(36.870000, 7.740000),
  LatLng(36.890000, 7.740000),
  LatLng(36.890000, 7.760000),
  LatLng(36.870000, 7.760000),
];

class PlaceHit {
  const PlaceHit({required this.name, required this.latLng});
  final String name;
  final LatLng latLng;
}

class ParcelInfo {
  const ParcelInfo({
    required this.polygon,
    required this.areaM2,
    required this.name,
    this.weather,
    this.streetCle,
  });

  final List<LatLng> polygon;
  final double areaM2;
  final String name;
  final Map<String, dynamic>? weather;

  /// Rue choisie par l'utilisateur dans la liste de la base (clé de profils_rues.json).
  final String? streetCle;
}

class ParcelService {
  static double areaM2(List<LatLng> points) {
    if (points.length < 3) return 0;
    final origin = points.first;
    final x = points.map((p) => (p.longitude - origin.longitude) * 111320).toList();
    final y = points.map((p) => (p.latitude - origin.latitude) * 110540).toList();
    var sum = 0.0;
    for (var i = 0; i < points.length; i++) {
      final j = (i + 1) % points.length;
      sum += x[i] * y[j] - x[j] * y[i];
    }
    return (sum.abs() / 2);
  }

  static double perimeterM(List<LatLng> points) {
    if (points.length < 2) return 0;
    const distance = Distance();
    var result = 0.0;
    for (var i = 0; i < points.length; i++) {
      result += distance(points[i], points[(i + 1) % points.length]);
    }
    return result;
  }

  static LatLng centroid(List<LatLng> points) {
    if (points.isEmpty) return kZoneCenter;
    if (points.length < 3) {
      final latitude = points.fold<double>(0, (sum, p) => sum + p.latitude) / points.length;
      final longitude = points.fold<double>(0, (sum, p) => sum + p.longitude) / points.length;
      return LatLng(latitude, longitude);
    }

    final origin = points.first;
    final x = points.map((p) => (p.longitude - origin.longitude) * 111320).toList();
    final y = points.map((p) => (p.latitude - origin.latitude) * 110540).toList();
    var area2 = 0.0;
    var cx = 0.0;
    var cy = 0.0;
    for (var i = 0; i < points.length; i++) {
      final j = (i + 1) % points.length;
      final cross = x[i] * y[j] - x[j] * y[i];
      area2 += cross;
      cx += (x[i] + x[j]) * cross;
      cy += (y[i] + y[j]) * cross;
    }
    if (area2.abs() < 1e-9) {
      return centroid(points.take(2).toList());
    }
    cx /= 3 * area2;
    cy /= 3 * area2;
    return LatLng(origin.latitude + cy / 110540, origin.longitude + cx / 111320);
  }

  static bool inside(LatLng point) {
    var inside = false;
    for (var i = 0, j = kZonePolygon.length - 1;
        i < kZonePolygon.length;
        j = i++) {
      final pi = kZonePolygon[i];
      final pj = kZonePolygon[j];
      final intersects = (pi.latitude > point.latitude) !=
              (pj.latitude > point.latitude) &&
          point.longitude <
              (pj.longitude - pi.longitude) *
                      (point.latitude - pi.latitude) /
                      (pj.latitude - pi.latitude) +
                  pi.longitude;
      if (intersects) inside = !inside;
    }
    return inside;
  }

  static Future<String> reverse(LatLng point) async => kZoneName;

  static Future<List<PlaceHit>> search(String query) async => const [];

  // ------------------------------------------------------------- Open-Meteo

  static Future<Map<String, dynamic>?> _getJson(Uri u) async {
    try {
      final r = await http.get(u).timeout(const Duration(seconds: 15));
      if (r.statusCode != 200) return null;
      return jsonDecode(r.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Météo actuelle + 7 jours + climat du site (2024-2025). Null si tout échoue.
  static Future<Map<String, dynamic>?> weather(LatLng p) async {
    final lat = p.latitude.toStringAsFixed(5);
    final lon = p.longitude.toStringAsFixed(5);

    final res = await Future.wait([
      _getJson(Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': lat,
        'longitude': lon,
        'current': 'temperature_2m,apparent_temperature,relative_humidity_2m,'
            'precipitation,wind_speed_10m,cloud_cover,surface_pressure,'
            'soil_moisture_0_to_1cm,soil_temperature_0cm',
        'daily': 'temperature_2m_max,temperature_2m_min,precipitation_sum,uv_index_max',
        'timezone': 'auto',
        'forecast_days': '7',
      })),
      _getJson(Uri.https('archive-api.open-meteo.com', '/v1/archive', {
        'latitude': lat,
        'longitude': lon,
        'start_date': '2024-01-01',
        'end_date': '2025-12-31',
        'daily': 'temperature_2m_max,temperature_2m_min,precipitation_sum,'
            'wind_speed_10m_max,wind_direction_10m_dominant',
        'timezone': 'auto',
      })),
    ]);

    final f = res[0];
    if (f == null) return null;
    final cur = (f['current'] as Map?) ?? const {};
    final daily = (f['daily'] as Map?) ?? const {};
    List l(String k) => (daily[k] as List?) ?? const [];
    final dates = l('time');
    final forecast = [
      for (var i = 0; i < dates.length; i++)
        {
          'date': dates[i],
          'tmax': l('temperature_2m_max')[i],
          'tmin': l('temperature_2m_min')[i],
          'rain_mm': l('precipitation_sum')[i],
          'uv_max': l('uv_index_max')[i],
        }
    ];

    return {
      'temp_c': cur['temperature_2m'],
      'feels_like_c': cur['apparent_temperature'],
      'humidity_pct': cur['relative_humidity_2m'],
      'rain_mm': cur['precipitation'],
      'wind_kmh': cur['wind_speed_10m'],
      'cloud_pct': cur['cloud_cover'],
      'pressure_hpa': cur['surface_pressure'],
      'soil_moisture': cur['soil_moisture_0_to_1cm'],
      'soil_temp_c': cur['soil_temperature_0cm'],
      'elevation_m': f['elevation'],
      'forecast': forecast,
      'climat': _climate(res[1]),
    };
  }

  static const _dirs = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];

  /// Résume 2 ans de données journalières : pluie annuelle, températures
  /// d'été / d'hiver, vent dominant (direction d'où il vient).
  static Map<String, dynamic>? _climate(Map<String, dynamic>? a) {
    final d = a?['daily'] as Map?;
    if (d == null) return null;
    final t = (d['time'] as List?) ?? const [];
    if (t.isEmpty) return null;
    List l(String k) => (d[k] as List?) ?? const [];
    final tmax = l('temperature_2m_max');
    final tmin = l('temperature_2m_min');
    final rain = l('precipitation_sum');
    final wsp = l('wind_speed_10m_max');
    final wdr = l('wind_direction_10m_dominant');

    final years = math.max(1, t.length / 365.0);
    var rainTotal = 0.0;
    final rainByMonth = List<double>.filled(12, 0);
    final sumaxS = <double>[];
    final tminW = <double>[];
    var sx = 0.0, sy = 0.0, wsum = 0.0, wcnt = 0;

    for (var i = 0; i < t.length; i++) {
      final m = int.parse((t[i] as String).substring(5, 7));
      final r = (rain[i] as num?)?.toDouble() ?? 0;
      rainTotal += r;
      rainByMonth[m - 1] += r;
      final mx = (tmax[i] as num?)?.toDouble();
      final mn = (tmin[i] as num?)?.toDouble();
      if (mx != null && (m == 7 || m == 8)) sumaxS.add(mx);
      if (mn != null && (m == 1 || m == 2)) tminW.add(mn);
      final dir = (wdr[i] as num?)?.toDouble();
      final sp = (wsp[i] as num?)?.toDouble();
      if (dir != null && sp != null) {
        final rad = dir * math.pi / 180;
        sx += sp * math.sin(rad);
        sy += sp * math.cos(rad);
        wsum += sp;
        wcnt++;
      }
    }
    double avg(List<double> v) =>
        v.isEmpty ? double.nan : v.reduce((x, y) => x + y) / v.length;

    final out = <String, dynamic>{
      'pluie_annuelle_mm': (rainTotal / years).round(),
    };
    var wet = 0;
    for (var i = 1; i < 12; i++) {
      if (rainByMonth[i] > rainByMonth[wet]) wet = i;
    }
    out['mois_plus_pluvieux'] = wet + 1;
    final ts = avg(sumaxS), tw = avg(tminW);
    if (!ts.isNaN) out['tmax_ete_c'] = double.parse(ts.toStringAsFixed(1));
    if (!tw.isNaN) out['tmin_hiver_c'] = double.parse(tw.toStringAsFixed(1));
    if (wcnt > 0) {
      final deg = ((math.atan2(sx, sy) * 180 / math.pi) + 360) % 360;
      out['vent_dominant'] = _dirs[((deg + 22.5) % 360) ~/ 45];
      out['vent_max_moyen_kmh'] = (wsum / wcnt).round();
    }
    return out;
  }
}