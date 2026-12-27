import 'package:flutter/material.dart';

import '../services/parcel_repo.dart';
import '../theme/app_colors_screen.dart';

/// Choix de la parcelle par numéro (îlot + parcelle) ou par nom de rue.
/// Renvoie un [Parcel] avec surface, forme, voie, sol, risques… déjà connus.
class ParcelPickerPage extends StatefulWidget {
  const ParcelPickerPage({super.key, this.initial});
  final Parcel? initial;

  @override
  State<ParcelPickerPage> createState() => _ParcelPickerPageState();
}

class _ParcelPickerPageState extends State<ParcelPickerPage> {
  final _ctrl = TextEditingController();
  List<Parcel> _hits = const [];
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    ParcelRepo.load().then((_) {
      if (!mounted) return;
      setState(() {
        _ready = true;
        _hits = ParcelRepo.all;
      });
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _search(String q) => setState(() => _hits = ParcelRepo.search(q));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.charcoal),
        title: const Text('Choisir la parcelle',
            style: TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.bold)),
      ),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: TextField(
                    controller: _ctrl,
                    onChanged: _search,
                    keyboardType: TextInputType.text,
                    decoration: InputDecoration(
                      hintText: 'Îlot + parcelle (ex : 13 7), réf. cadastrale ou rue',
                      prefixIcon: const Icon(Icons.search, color: AppColors.leaf),
                      suffixIcon: _ctrl.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _ctrl.clear();
                                _search('');
                              }),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(color: AppColors.sage),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final v in ParcelRepo.topVoies())
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            label: Text(v, style: const TextStyle(fontSize: 12)),
                            onPressed: () {
                              _ctrl.text = v;
                              _search(v);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('${_hits.length} parcelle(s)',
                        style: const TextStyle(color: Colors.grey, fontSize: 12.5)),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: _hits.length,
                    itemBuilder: (_, i) {
                      final p = _hits[i];
                      final sel = widget.initial != null &&
                          widget.initial!.ilot == p.ilot &&
                          widget.initial!.numero == p.numero;
                      return Card(
                        elevation: 0,
                        color: sel ? AppColors.sageSoft : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: sel ? AppColors.leaf : Colors.grey.shade200),
                        ),
                        child: ListTile(
                          onTap: () => Navigator.pop(context, p),
                          leading: CircleAvatar(
                            backgroundColor: AppColors.sageSoft,
                            child: Text('${p.numero}',
                                style: const TextStyle(
                                    color: AppColors.leaf, fontWeight: FontWeight.w800)),
                          ),
                          title: Text(p.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(p.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
                          trailing: const Icon(Icons.chevron_right),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}