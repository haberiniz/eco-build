import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../services/eco_engine.dart';
import '../services/parcel_service.dart';
import '../theme/app_colors_screen.dart';

/// Satellite map restricted to Beauséjour (Annaba, DZ).
/// Tap to draw the land boundary -> area, name, weather. Pops a [ParcelInfo].
/// The street is chosen from the list of streets in our database
/// (profils_rues.json) so it always matches.
class MapPickerPage extends StatefulWidget {
  const MapPickerPage({super.key, this.initial});
  final ParcelInfo? initial;

  @override
  State<MapPickerPage> createState() => _MapPickerPageState();
}

class _MapPickerPageState extends State<MapPickerPage> {
  final _map = MapController();
  final _searchCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _bounds = LatLngBounds.fromPoints(kZonePolygon);

  final List<LatLng> _pts = [];
  String? _streetCle; // الشارع المختار من قائمتنا
  List<Map<String, dynamic>> _streetHits = [];
  String _name = kZoneName;
  Map<String, dynamic>? _weather;
  bool _loadingInfo = false;
  bool _manualArea = false;
  int _token = 0;
  Timer? _debounce;

  double get _autoArea => ParcelService.areaM2(_pts);
  double get _area =>
      _manualArea ? (double.tryParse(_areaCtrl.text.replaceAll(',', '.')) ?? 0) : _autoArea;
  bool get _canConfirm =>
      _pts.length >= 3 && _area > 0 && !_selfIntersects(_pts);

  bool _selfIntersects(List<LatLng> points) {
    if (points.length < 4) return false;

    double cross(LatLng a, LatLng b, LatLng c) =>
        (b.longitude - a.longitude) * (c.latitude - a.latitude) -
        (b.latitude - a.latitude) * (c.longitude - a.longitude);

    bool onSegment(LatLng a, LatLng b, LatLng c) =>
        c.longitude >= (a.longitude < b.longitude ? a.longitude : b.longitude) &&
        c.longitude <= (a.longitude > b.longitude ? a.longitude : b.longitude) &&
        c.latitude >= (a.latitude < b.latitude ? a.latitude : b.latitude) &&
        c.latitude <= (a.latitude > b.latitude ? a.latitude : b.latitude);

    bool intersects(LatLng a, LatLng b, LatLng c, LatLng d) {
      final abC = cross(a, b, c);
      final abD = cross(a, b, d);
      final cdA = cross(c, d, a);
      final cdB = cross(c, d, b);
      if (((abC > 0 && abD < 0) || (abC < 0 && abD > 0)) &&
          ((cdA > 0 && cdB < 0) || (cdA < 0 && cdB > 0))) return true;
      if (abC == 0 && onSegment(a, b, c)) return true;
      if (abD == 0 && onSegment(a, b, d)) return true;
      if (cdA == 0 && onSegment(c, d, a)) return true;
      if (cdB == 0 && onSegment(c, d, b)) return true;
      return false;
    }

    for (var i = 0; i < points.length; i++) {
      final a = points[i];
      final b = points[(i + 1) % points.length];
      for (var j = i + 1; j < points.length; j++) {
        final c = points[j];
        final d = points[(j + 1) % points.length];
        if (j == i + 1 || (i == 0 && j == points.length - 1)) continue;
        if (intersects(a, b, c, d)) return true;
      }
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    // charge profils_rues.json pour afficher si la rue est dans la base
    EcoEngine.ensureLoaded().then((_) {
      if (mounted) setState(() {});
    });
    final i = widget.initial;
    if (i != null) {
      _pts.addAll(i.polygon);
      _name = i.name;
      _weather = i.weather;
      _streetCle = i.streetCle;
      _areaCtrl.text = i.areaM2.round().toString();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _areaCtrl.dispose();
    super.dispose();
  }

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m, textDirection: TextDirection.rtl)));

  void _onTap(LatLng p) {
    FocusScope.of(context).unfocus();
    if (!ParcelService.inside(p)) {
      _toast('اختر نقطة داخل منطقة Beauséjour (عنابة) فقط');
      return;
    }
    setState(() {
      _pts.add(p);
      _streetHits = [];
    });
    if (_selfIntersects(_pts)) {
      _toast('الخطوط تتقاطع: تراجع عن آخر نقطة أو غيّر ترتيب النقاط');
    }
    _refresh();
  }

  void _undo() {
    if (_pts.isEmpty) return;
    setState(() => _pts.removeLast());
    _refresh();
  }

  void _clear() {
    setState(() {
      _pts.clear();
      _manualArea = false;
      _areaCtrl.clear();
      _weather = null;
      _name = kZoneName;
      _streetCle = null;
    });
  }

  void _refresh() {
    if (!_manualArea) _areaCtrl.text = _autoArea > 0 ? _autoArea.round().toString() : '';
    if (_pts.length < 3) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _loadInfo);
  }

  Future<void> _loadInfo() async {
    final token = ++_token;
    final c = ParcelService.centroid(_pts);
    setState(() => _loadingInfo = true);
    final r = await Future.wait([ParcelService.reverse(c), ParcelService.weather(c)]);
    if (!mounted || token != _token) return;
    setState(() {
      // لا نكتب فوق اسم الشارع المختار من قائمتنا
      if (_streetCle == null) _name = r[0] as String;
      _weather = r[1] as Map<String, dynamic>?;
      _loadingInfo = false;
    });
  }

  /// يعرض الشوارع/الأحياء من قاعدة البيانات حسب النص (فارغ = الكل).
  void _onSearchChanged(String q) {
    setState(() => _streetHits = EcoEngine.searchStreets(q).take(40).toList());
  }

  Future<void> _pickStreet(Map<String, dynamic> s) async {
    final nom = s['nom'] as String;
    FocusScope.of(context).unfocus();
    setState(() {
      _streetCle = s['cle'] as String;
      _name = nom;
      _searchCtrl.text = nom;
      _streetHits = [];
    });
    // نحرّك الخريطة إلى الشارع (اختياري، إن وجده الـ geocoder)
    final r = await ParcelService.search(nom);
    if (mounted && r.isNotEmpty) _goTo(r.first.latLng, zoom: 18);
  }

  void _goTo(LatLng p, {double zoom = 17}) => _map.move(p, zoom);

  void _confirm() {
    Navigator.pop(
      context,
      ParcelInfo(
        polygon: List.of(_pts),
        areaM2: _area,
        name: _name,
        weather: _weather,
        streetCle: _streetCle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: Stack(
          children: [
            _buildMap(),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  children: [
                    _titleBar(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _searchBox()),
                        const SizedBox(width: 10),
                        _squareBtn(Icons.my_location_rounded, () {
                          _goTo(_pts.isNotEmpty
                              ? ParcelService.centroid(_pts)
                              : kZoneCenter);
                        }, filled: true),
                      ],
                    ),
                    if (_streetHits.isNotEmpty) _hitsList(),
                    const SizedBox(height: 12),
                    _hintBar(),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              top: MediaQuery.of(context).size.height * .36,
              child: Column(
                children: [
                  _squareBtn(Icons.close_rounded, _clear, filled: true),
                  const SizedBox(height: 10),
                  _squareBtn(Icons.undo_rounded, _undo),
                ],
              ),
            ),
            _sheet(),
          ],
        ),
      ),
    );
  }

  Widget _buildMap() {
    return FlutterMap(
      mapController: _map,
      options: MapOptions(
        initialCenter: _pts.isNotEmpty ? ParcelService.centroid(_pts) : kZoneCenter,
        initialZoom: 16,
        minZoom: 14,
        maxZoom: 20,
        // Locked to Beauséjour: the user can't pan outside the zone
        cameraConstraint: CameraConstraint.contain(bounds: _bounds),
        onTap: (_, p) => _onTap(p),
      ),
      children: [
        TileLayer(
          // satellite + street labels
          urlTemplate:
              'https://api.maptiler.com/maps/hybrid/256/{z}/{x}/{y}.jpg?key=$kMapTilerKey',
          userAgentPackageName: 'com.example.app', // TODO: your package id
          maxNativeZoom: 20,
        ),
        // Zone border
        PolylineLayer(polylines: [
          Polyline(
            points: [...kZonePolygon, kZonePolygon.first],
            color: Colors.white.withValues(alpha: .8),
            strokeWidth: 2,
            pattern: StrokePattern.dashed(segments: const [8, 6]),
          ),
        ]),
        if (_pts.length >= 3)
          PolygonLayer(polygons: [
            Polygon(
              points: _pts,
              color: AppColors.leaf.withValues(alpha: .35),
              borderColor: const Color(0xFF2EE62E),
              borderStrokeWidth: 3,
            ),
          ])
        else if (_pts.length == 2)
          PolylineLayer(polylines: [
            Polyline(points: _pts, color: const Color(0xFF2EE62E), strokeWidth: 3),
          ]),
        MarkerLayer(markers: [
          for (final p in _pts)
            Marker(
              point: p,
              width: 44,
              height: 52,
              alignment: Alignment.topCenter,
              child: const Icon(Icons.location_on,
                  color: Color(0xFF2EE62E), size: 46, shadows: [
                Shadow(blurRadius: 6, color: Colors.black54),
              ]),
            ),
        ]),
      ],
    );
  }

  // ---------- top widgets ----------

  Widget _titleBar() => Row(
        children: [
          _squareBtn(Icons.arrow_forward_rounded, () => Navigator.pop(context),
              dark: true),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 52,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: .55),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('حدد موقع أرضك',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      );

  Widget _searchBox() => Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppColors.leaf),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                onTap: () => _onSearchChanged(_searchCtrl.text), // يعرض القائمة كاملة عند الضغط
                onChanged: _onSearchChanged,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'اختر شارعاً أو حياً من قاعدة البيانات',
                ),
              ),
            ),
            if (_searchCtrl.text.isNotEmpty)
              GestureDetector(
                onTap: () => setState(() {
                  _searchCtrl.clear();
                  _streetHits = [];
                }),
                child: const Icon(Icons.close, color: Colors.grey),
              ),
          ],
        ),
      );

  Widget _hitsList() => Container(
        margin: const EdgeInsets.only(top: 6),
        constraints: const BoxConstraints(maxHeight: 260),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: _streetHits.length,
          itemBuilder: (_, k) {
            final s = _streetHits[k];
            return ListTile(
              dense: true,
              leading: const Icon(Icons.place_outlined, color: AppColors.leaf),
              title: Text(s['nom'] as String,
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: Text('${s['n']} قطعة',
                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
              onTap: () => _pickStreet(s),
            );
          },
        ),
      );

  Widget _hintBar() => Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.leaf,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const Icon(Icons.touch_app_outlined, color: Colors.white),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('انقر على الخريطة لرسم حدود أرضك (يفضل 4 نقاط)',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ),
            Text('${_pts.length} نقطة',
                style: const TextStyle(color: Colors.white70)),
          ],
        ),
      );

  Widget _squareBtn(IconData icon, VoidCallback onTap,
      {bool filled = false, bool dark = false}) {
    return Material(
      color: dark
          ? Colors.black.withValues(alpha: .55)
          : filled
              ? AppColors.leaf
              : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          width: 56,
          height: 56,
          child: Icon(icon,
              color: (filled || dark) ? Colors.white : AppColors.leaf),
        ),
      ),
    );
  }

  // ---------- bottom sheet ----------

  Widget _sheet() {
    return DraggableScrollableSheet(
      initialChildSize: .34,
      minChildSize: .14,
      maxChildSize: .88,
      builder: (context, scroll) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _infoTile(Icons.square_foot_rounded, 'مساحة الأرض المحسوبة',
                _autoArea > 0 ? _fmtArea(_autoArea) : '—'),
            const SizedBox(height: 16),
            const Text('مساحة الأرض (م²) *',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 8),
            TextField(
              controller: _areaCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() => _manualArea = true),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.square_foot_rounded, color: AppColors.leaf),
                suffixText: 'م²',
                filled: true,
                fillColor: AppColors.sageSoft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: AppColors.sage),
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text('أو ارسم حدود الأرض على الخريطة لحساب المساحة تلقائياً',
                style: TextStyle(color: Colors.grey, fontSize: 12.5)),
            if (_pts.length == 3)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text('رسمت 3 نقاط فقط (مثلث). أضف نقاطاً إذا كان شكل أرضك مختلفاً.',
                    style: TextStyle(color: Colors.orange, fontSize: 12.5)),
              ),
            if (_selfIntersects(_pts))
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text('الخطوط تتقاطع: لا يمكن تأكيد الموقع قبل التصحيح.',
                    style: TextStyle(color: Colors.red, fontSize: 12.5)),
              ),
            const SizedBox(height: 18),
            _sectionTitle('معلومات المنطقة'),
            if (_loadingInfo)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              ),
            _infoTile(Icons.place_rounded, 'اسم المكان', _name),
            ..._streetMatch(),
            if (_pts.length >= 3) ...[
              const SizedBox(height: 8),
              _infoTile(Icons.straighten_rounded, 'المحيط',
                  '${ParcelService.perimeterM(_pts).round()} م'),
              const SizedBox(height: 8),
              _infoTile(
                  Icons.my_location,
                  'الإحداثيات (المركز)',
                  '${ParcelService.centroid(_pts).latitude.toStringAsFixed(6)}, '
                      '${ParcelService.centroid(_pts).longitude.toStringAsFixed(6)}'),
            ],
            ..._weatherSection(),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(58),
                      side: BorderSide(color: AppColors.leaf, width: 1.5),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22)),
                    ),
                    child: Text('رجوع',
                        style: TextStyle(color: AppColors.leaf, fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: ElevatedButton.icon(
                    onPressed: _canConfirm ? _confirm : null,
                    icon: const Icon(Icons.check),
                    label: const Text('تأكيد الموقع',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(58),
                      backgroundColor: AppColors.leaf,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.leaf.withValues(alpha: .4),
                      disabledForegroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Dit à l'utilisateur si la rue (choisie ou trouvée par le géocodeur) est dans la base.
  List<Widget> _streetMatch() {
    if (_pts.length < 3) return const [];
    final s = _streetCle != null
        ? EcoEngine.streetByCle(_streetCle!)
        : EcoEngine.matchStreet(_name);
    final n = (s?['n'] as num?)?.toInt() ?? 0;
    final ok = s != null && n >= EcoEngine.minParcellesRue;
    final nom = s?['nom'];
    final text = ok
        ? 'الشارع موجود في بيانات المسح: $nom ($n قطعة)'
        : s != null
            ? 'الشارع في بيانات المسح بعدد قليل من القطع ($n)، سنستعمل إحصاءات الحي'
            : 'الشارع غير موجود في بيانات المسح، سنستعمل إحصاءات حي Beauséjour';
    return [
      const SizedBox(height: 8),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: ok ? AppColors.sageSoft : Colors.orange.shade50,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ok ? AppColors.sage : Colors.orange.shade200),
        ),
        child: Row(children: [
          Icon(ok ? Icons.verified_outlined : Icons.info_outline,
              size: 20, color: ok ? AppColors.leaf : Colors.orange.shade800),
          const SizedBox(width: 8),
          Expanded(
              child: Text(text,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: ok ? AppColors.leaf : Colors.orange.shade900))),
        ]),
      ),
    ];
  }

  List<Widget> _weatherSection() {
    final w = _weather;
    if (w == null) return const [];
    String f(dynamic v, [String u = '', int d = 1]) =>
        v is num ? '${v.toStringAsFixed(d)}$u' : '—';
    final items = <(IconData, String, String)>[
      (Icons.thermostat, 'درجة الحرارة', f(w['temp_c'], '°C')),
      (Icons.device_thermostat, 'الإحساس الحراري', f(w['feels_like_c'], '°C')),
      (Icons.water_drop_outlined, 'الرطوبة', f(w['humidity_pct'], '%', 0)),
      (Icons.grain, 'الأمطار الحالية', f(w['rain_mm'], ' mm')),
      (Icons.air, 'الرياح', f(w['wind_kmh'], ' km/h')),
      (Icons.cloud_outlined, 'الغطاء السحابي', f(w['cloud_pct'], '%', 0)),
      (Icons.speed, 'الضغط', f(w['pressure_hpa'], ' hPa', 0)),
      (Icons.terrain, 'الارتفاع', f(w['elevation_m'], ' م', 0)),
      (Icons.opacity, 'رطوبة سطح التربة', f(w['soil_moisture'], ' m³/m³', 3)),
      (Icons.thermostat_auto, 'حرارة سطح التربة', f(w['soil_temp_c'], '°C')),
    ];
    final fc = (w['forecast'] as List?) ?? const [];
    return [
      const SizedBox(height: 18),
      _sectionTitle('الطقس الحالي (للعلم فقط، ليس معدلاً سنوياً)'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final it in items)
            SizedBox(
              width: (MediaQuery.of(context).size.width - 40 - 8) / 2,
              child: _infoTile(it.$1, it.$2, it.$3),
            ),
        ],
      ),
      if (fc.isNotEmpty) ...[
        const SizedBox(height: 14),
        _sectionTitle('توقعات 7 أيام'),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: fc.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final d = fc[i] as Map;
              return Container(
                width: 92,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.sageSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text((d['date'] as String).substring(5),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('${f(d['tmax'], '°', 0)} / ${f(d['tmin'], '°', 0)}'),
                    Text('💧 ${f(d['rain_mm'], ' mm')}',
                        style: const TextStyle(fontSize: 12)),
                    Text('UV ${f(d['uv_max'], '', 0)}',
                        style: const TextStyle(fontSize: 12)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    ];
  }

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      );

  Widget _infoTile(IconData icon, String label, String value) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.sageSoft,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.sage),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.leaf),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  Text(value,
                      style: TextStyle(
                          color: AppColors.leaf,
                          fontWeight: FontWeight.w800,
                          fontSize: 15)),
                ],
              ),
            ),
          ],
        ),
      );

  String _fmtArea(double m2) =>
      m2 >= 10000 ? '${(m2 / 10000).toStringAsFixed(2)} هكتار' : '${m2.round()} م²';
}