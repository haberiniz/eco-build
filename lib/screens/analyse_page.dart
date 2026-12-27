import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../generated/l10n/app_localizations.dart';
import '../services/eco_engine.dart';
import '../services/parcel_repo.dart';
import '../services/report_engine.dart';
import '../services/report_export.dart';
import '../theme/app_colors_screen.dart';
import '../widgets/app_widgets.dart';
import 'parcel_picker_page.dart';
import 'result_page.dart';

class AnalysePage extends StatefulWidget {
  const AnalysePage({super.key});

  @override
  State<AnalysePage> createState() => _AnalysePageState();
}

class _AnalysePageState extends State<AnalysePage> {
  // Icon, localization key, engine key, French report label
  static const _goals = <(IconData, String, String, String)>[
    (
      Icons.house_outlined,
      'goalVilla',
      'villa',
      'Villa individuelle',
    ),
    (
      Icons.home_work_outlined,
      'goalFamilyConstruction',
      'auto_construction',
      'Auto-construction familiale (R+1 / R+2)',
    ),
    (
      Icons.apartment_outlined,
      'goalApartment',
      'immeuble',
      'Immeuble résidentiel (R+3 et plus)',
    ),
    (
      Icons.storefront_outlined,
      'goalCommercialHousing',
      'commerce_habitation',
      'Commerce + logement',
    ),
    (
      Icons.cottage_outlined,
      'goalRuralHouse',
      'maison_rurale',
      'Maison rurale / de montagne',
    ),
    (
      Icons.holiday_village_outlined,
      'goalSaharanHouse',
      'maison_saharienne',
      'Maison saharienne (à patio)',
    ),
    (
      Icons.add_home_work_outlined,
      'goalExtension',
      'extension',
      'Extension / surélévation',
    ),
    (
      Icons.warehouse_outlined,
      'goalAgriculturalHangar',
      'hangar',
      'Hangar agricole / atelier',
    ),
  ];

  final _picker = ImagePicker();

  File? _image;
  Parcel? _parcel;

  String? _goalKey;
  String? _goalFr;

  bool _loading = false;

  bool get _ready => _parcel != null && _goalKey != null;

  int get _done =>
      (_image != null ? 1 : 0) +
      (_parcel != null ? 1 : 0) +
      (_goalKey != null ? 1 : 0);

  String _goalLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'goalVilla':
        return l10n.goalVilla;
      case 'goalFamilyConstruction':
        return l10n.goalFamilyConstruction;
      case 'goalApartment':
        return l10n.goalApartment;
      case 'goalCommercialHousing':
        return l10n.goalCommercialHousing;
      case 'goalRuralHouse':
        return l10n.goalRuralHouse;
      case 'goalSaharanHouse':
        return l10n.goalSaharanHouse;
      case 'goalExtension':
        return l10n.goalExtension;
      case 'goalAgriculturalHangar':
        return l10n.goalAgriculturalHangar;
      default:
        return key;
    }
  }

  @override
  void initState() {
    super.initState();
    ParcelRepo.load();
  }

  Future<void> _pick(ImageSource source) async {
    final x = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );

    if (x != null && mounted) {
      setState(() => _image = File(x.path));
    }
  }

  Future<void> _openPicker() async {
    final r = await Navigator.push<Parcel>(
      context,
      MaterialPageRoute(
        builder: (_) => ParcelPickerPage(initial: _parcel),
      ),
    );

    if (r != null && mounted) {
      setState(() => _parcel = r);
    }
  }

  void _showSourceSheet() {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _grabber(),
              const SizedBox(height: 12),
              _SheetTile(
                icon: Icons.photo_camera_outlined,
                label: l10n.takePhoto,
                onTap: () {
                  Navigator.pop(context);
                  _pick(ImageSource.camera);
                },
              ),
              _SheetTile(
                icon: Icons.photo_library_outlined,
                label: l10n.chooseFromGallery,
                onTap: () {
                  Navigator.pop(context);
                  _pick(ImageSource.gallery);
                },
              ),
              if (_image != null)
                _SheetTile(
                  icon: Icons.delete_outline,
                  label: l10n.removePhoto,
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _image = null);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showGoalSheet() {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cream,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * .8,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: _grabber()),
                const SizedBox(height: 16),
                Text(
                  l10n.whatWouldYouLikeToBuild,
                  style: AppText.title,
                ),
                const SizedBox(height: 8),
                for (final g in _goals)
                  _SheetTile(
                    icon: g.$1,
                    label: _goalLabel(l10n, g.$2),
                    selected: g.$3 == _goalKey,
                    onTap: () {
                      setState(() {
                        _goalKey = g.$3;
                        _goalFr = g.$4;
                      });
                      Navigator.pop(context);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _grabber() => Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.sage,
          borderRadius: BorderRadius.circular(2),
        ),
      );

  /// If the parcel is already built and the project is not an extension,
  /// ask the user whether they want to demolish or keep the building.
  Future<bool> _askDemolition() async {
    final l10n = AppLocalizations.of(context)!;
    final p = _parcel!;

    if (_image != null) {
      ReportExport.photos[p.label] = await _image!.readAsBytes();
    } else {
      ReportExport.photos.remove(p.label);
    }

    if (p.occupation != 'Bâtie' || _goalKey == 'extension') {
      return true;
    }

    final keep = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.alreadyBuiltParcel),
        content: Text(
          l10n.alreadyBuiltParcelMessage(
            p.niveauxLabel ?? l10n.levelsNotSpecified,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.demolish),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.keepAndExtend),
          ),
        ],
      ),
    );

    if (keep == null || !mounted) return false;

    if (keep) {
      setState(() {
        _goalKey = 'extension';
        _goalFr = 'Extension / surélévation';
      });
    }

    return true;
  }

  Future<void> _start() async {
    if (!await _askDemolition()) return;
    if (!mounted) return;

    setState(() => _loading = true);

    final p = _parcel!;

    // 1. Photo analysis (optional).
    var photo = <String, dynamic>{
      'photo_exploitable': false,
    };

    String? photoError;

    if (_image != null) {
      try {
        photo = await EcoEngine.analyzeImage(
          await _image!.readAsBytes(),
          goalLabel: _goalFr ?? '',
          streetName: p.voie ?? '',
        );
      } catch (e) {
        photoError = e.toString();
      }
    }

    // 2. Dataset + photo -> report.
    final report = ReportEngine.build(
      p: p,
      goalKey: _goalKey ?? 'villa',
      goalLabel: _goalFr ?? '',
      photo: photo,
      photoProvided: _image != null,
    );

    if (!mounted) return;

    setState(() => _loading = false);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultPage(
          parcel: p,
          goalLabel: _goalFr ?? '',
          report: report,
          photoError: photoError,
          goalKey: _goalKey ?? 'villa',
          photo: photo,
          photoProvided: _image != null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = _parcel;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.presentYourLand,
                style: AppText.display,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.analysePageDescription,
                style: AppText.caption.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 16),

              _Progress(done: _done),

              const SizedBox(height: 20),

              // Parcel selection
              GestureDetector(
                onTap: _openPicker,
                child: _FieldShell(
                  icon: Icons.location_on_rounded,
                  done: p != null,
                  child: Text(
                    p?.label ?? l10n.chooseYourParcel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: p == null
                          ? AppColors.faint
                          : AppColors.charcoal,
                    ),
                  ),
                  trailing: const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.search_rounded,
                      color: AppColors.leaf,
                    ),
                  ),
                ),
              ),

              if (p != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.sageSoft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.sage),
                  ),
                  child: Text(
                    '${p.voie ?? '—'}\n'
                    '${p.surface.round()} m² · '
                    '${p.forme ?? '—'} · '
                    '${p.position ?? '—'}\n'
                    '${l10n.soilLabel} : ${p.sol ?? '—'} · '
                    '${p.constructibilite}',
                    style: const TextStyle(
                      color: AppColors.charcoal,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Construction goal selection
              GestureDetector(
                onTap: _showGoalSheet,
                child: _FieldShell(
                  icon: Icons.home_work_rounded,
                  done: _goalKey != null,
                  child: Text(
                    _goalKey == null
                        ? l10n.chooseConstructionType
                        : _goalLabel(
                            l10n,
                            _goals.firstWhere(
                              (g) => g.$3 == _goalKey,
                            ).$2,
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _goalKey == null
                          ? AppColors.faint
                          : AppColors.charcoal,
                    ),
                  ),
                  trailing: const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.charcoal,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Optional photo
              _DropZone(
                image: _image,
                onTap: _showSourceSheet,
                title: l10n.addLandPhoto,
                subtitle: l10n.landPhotoDescription,
                editLabel: l10n.editPhoto,
              ),

              const SizedBox(height: 26),

              // Start analysis button
              AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: _ready ? 1 : .45,
                child: SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton(
                    onPressed: _ready && !_loading ? _start : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.leaf,
                      disabledBackgroundColor: AppColors.leaf,
                      foregroundColor: AppColors.cream,
                      disabledForegroundColor: AppColors.cream,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(29),
                      ),
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: AppColors.cream,
                            ),
                          )
                        : Text(
                            l10n.startAnalysis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),

              if (!_ready) ...[
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    l10n.selectParcelAndConstruction,
                    style: AppText.caption.copyWith(fontSize: 12.5),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Progress indicator
// -----------------------------------------------------------------------------

class _Progress extends StatelessWidget {
  const _Progress({required this.done});

  final int done;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (i) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == 2 ? 0 : 6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              height: 5,
              decoration: BoxDecoration(
                color: i < done
                    ? AppColors.leaf
                    : AppColors.border,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// -----------------------------------------------------------------------------
// Photo selection area
// -----------------------------------------------------------------------------

class _DropZone extends StatelessWidget {
  const _DropZone({
    required this.image,
    required this.onTap,
    required this.title,
    required this.subtitle,
    required this.editLabel,
  });

  final File? image;
  final VoidCallback onTap;
  final String title;
  final String subtitle;
  final String editLabel;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        foregroundPainter: image == null
            ? _DashedRRectPainter(
                color: AppColors.leaf,
                radius: 28,
              )
            : null,
        child: Container(
          height: 190,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.sageSoft,
            borderRadius: BorderRadius.circular(28),
          ),
          clipBehavior: Clip.antiAlias,
          child: image != null
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      image!,
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.charcoal.withValues(
                            alpha: .85,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.edit_rounded,
                              size: 14,
                              color: AppColors.cream,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              editLabel,
                              style: const TextStyle(
                                color: AppColors.cream,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: AppColors.leaf,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.photo_camera_rounded,
                        color: AppColors.cream,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppText.section,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: AppText.caption.copyWith(
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Selection field
// -----------------------------------------------------------------------------

class _FieldShell extends StatelessWidget {
  const _FieldShell({
    required this.icon,
    required this.child,
    this.trailing,
    this.done = false,
  });

  final IconData icon;
  final Widget child;
  final Widget? trailing;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: 60,
      padding: const EdgeInsets.only(left: 7),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(
          color: done ? AppColors.leaf : AppColors.sage,
          width: done ? 1.5 : 1.2,
        ),
      ),
      child: Row(
        children: [
          IconBadge(
            icon: icon,
            size: 44,
            filled: done,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: child,
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Bottom sheet item
// -----------------------------------------------------------------------------

class _SheetTile extends StatelessWidget {
  const _SheetTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: IconBadge(
        icon: icon,
        size: 40,
      ),
      title: Text(
        label,
        style: TextStyle(
          color: AppColors.charcoal,
          fontWeight: selected
              ? FontWeight.w800
              : FontWeight.w600,
        ),
      ),
      trailing: selected
          ? const Icon(
              Icons.check_circle_rounded,
              color: AppColors.leaf,
            )
          : null,
    );
  }
}

// -----------------------------------------------------------------------------
// Dashed border painter
// -----------------------------------------------------------------------------

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );

    for (final metric in path.computeMetrics()) {
      double distance = 0;

      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + 8),
          paint,
        );
        distance += 14;
      }
    }
  }

  @override
  bool shouldRepaint(
    covariant _DashedRRectPainter old,
  ) {
    return old.color != color || old.radius != radius;
  }
}