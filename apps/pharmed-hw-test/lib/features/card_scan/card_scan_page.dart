import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../core/cubic_probe.dart';
import '../../core/providers.dart';
import '../../core/report.dart';
import '../../widgets/address_picker.dart';
import '../../widgets/common.dart';

class _CardRow {
  _CardRow({required this.card, required this.matches, required this.types});

  final ControlCard card;

  /// Kartın tip numarasıyla eşleşen TÜM tanımlar (client ilkini seçer).
  final List<DrawerConfig> matches;
  final Map<int, DrawerType> types;

  /// Kübik yoklama ham cevapları: (sıra kartı, göz) → cevap (#267).
  /// null: henüz yoklanmadı.
  Map<CubicLidAddress, String?>? cubicProbe;
  bool probing = false;

  DrawerType? typeOf(DrawerConfig c) => types[c.drawerTypeId];

  int get cubicActiveCount =>
      cubicProbe?.entries.where((e) => e.value != null && e.value!.contains('ok')).length ?? 0;
}

/// Seçilen yönetim kartındaki kontrol kartlarını client'taki taramayla aynı kodla
/// (`discoverControlCards`) bulur; ham tip cevabını, tip numarasıyla eşleşen
/// tanımları ve kübikte hangi slave/gözlerin cevap verdiğini gösterir.
class CardScanPage extends ConsumerStatefulWidget {
  const CardScanPage({super.key});

  @override
  ConsumerState<CardScanPage> createState() => _CardScanPageState();
}

class _CardScanPageState extends ConsumerState<CardScanPage> {
  int _address = 1;
  bool _busy = false;
  List<_CardRow> _rows = [];
  String? _error;
  String? _classification;

  /// Client taramasıyla aynı kural (#195): A dışındaki adreste satır 26'daki
  /// `.250` kabinin kendi serum kartıdır, çekmece sayılmaz.
  static String _classify(List<ControlCard> cards, int address) {
    if (cards.isEmpty) return '-';
    if (address == 1) return 'Master kabin';
    final serum = cards.where((c) => c.isSerum && c.rowAddress == DeviceConstants.serumSlaveRow).firstOrNull;
    if (serum == null) return 'Ek kabin (serum kartı yok)';
    return cards.length == 1
        ? 'Bağımsız serum kabini — kapak sayısı karttan okunamaz, kabin dizaynında sorulur'
        : 'Serum kartına bağlı kabin — satır 26 kabin kartıdır, çekmece sayılmaz';
  }

  Future<void> _scan() async {
    setState(() {
      _busy = true;
      _rows = [];
      _error = null;
    });
    final repo = ref.read(cabinRepositoryProvider);
    final configsRes = await repo.getDrawerConfigs(forceRefresh: true);
    final typesRes = await repo.getDrawerTypes(forceRefresh: true);
    final configs = configsRes.data;
    final types = typesRes.data;
    if (configs == null || types == null) {
      setState(() {
        _busy = false;
        _error = 'Çekmece tanımları servisten alınamadı.';
      });
      ref.read(testReportProvider).add('Kart taraması (${addressLabel(_address)})', StepResult.fail, detail: _error);
      return;
    }
    final typeMap = {for (final t in types) if (t.id != null) t.id!: t};

    final manager = ManagementCard(addressIndex: _address);
    final cards = await ref.read(cabinOpsProvider).discoverControlCards(manager);
    final rows = [
      for (final card in cards)
        _CardRow(
          card: card,
          matches: configs.where((c) => c.deviceTypeNo == card.databaseTypeId).toList(),
          types: typeMap,
        ),
    ];

    final problems = rows.where((r) => r.matches.length != 1).length;
    ref
        .read(testReportProvider)
        .add(
          'Kart taraması (${addressLabel(_address)}): ${rows.length} kart',
          cards.isEmpty || problems > 0 ? StepResult.fail : StepResult.ok,
          detail: ['Sınıf: ${_classify(cards, _address)}', ...rows.map(_describe)].join('\n'),
        );
    if (!mounted) return;
    setState(() {
      _rows = rows;
      _busy = false;
      _classification = _classify(cards, _address);
      if (cards.isEmpty) _error = 'Bu adreste kontrol kartı bulunamadı.';
    });
  }

  String _describe(_CardRow r) {
    final defs = r.matches.isEmpty
        ? 'EŞLEŞEN TANIM YOK'
        : r.matches
              .map((c) {
                final t = r.typeOf(c);
                return 'config ${c.id} → ${t?.name ?? 'tip ${c.drawerTypeId}?'} (${t?.compartmentCount ?? '?'} göz${t?.isKubik == true ? ', kübik' : ''})';
              })
              .join(' | ');
    final warn = r.matches.length > 1 ? '  [UYARI: ${r.matches.length} tanım aynı tip no — client ilkini seçer]' : '';
    final cubic = r.cubicProbe == null ? '' : '  kübik: ${r.cubicActiveCount} göz cevap verdi';
    return 'Satır ${r.card.rowAddress.toString().padLeft(2, '0')}  ham ${r.card.rawTypeResponse.trim()}  tip ${r.card.databaseTypeId}  $defs$warn$cubic';
  }

  Future<void> _probeCubic(_CardRow row) async {
    final ops = ref.read(cabinOpsProvider);
    setState(() {
      row.probing = true;
      row.cubicProbe = {};
    });
    final probe = await probeCubic(
      ops,
      address: _address,
      row: row.card.rowAddress,
      onResponse: (at, response) {
        if (mounted) setState(() => row.cubicProbe = {...?row.cubicProbe, at: response});
      },
    );
    await _release();
    row.cubicProbe = probe.raw;
    ref
        .read(testReportProvider)
        .add(
          'Kübik yoklama (${addressLabel(_address)} / satır ${row.card.rowAddress})',
          StepResult.info,
          detail: [
            describeCubicProbe(probe),
            for (var card = 1; card <= cubicMaxCard; card++)
              if (probe.raw.keys.any((k) => k.card == card))
                'kart $card: ${[
                  for (var lid = 1; lid <= cubicMaxLid; lid++)
                    if (probe.raw.containsKey((card: card, lid: lid)))
                      '${lid.toString().padLeft(2, '0')}=${probe.raw[(card: card, lid: lid)] ?? '-'}',
                ].join('  ')}',
          ].join('\n'),
        );
    if (mounted) setState(() => row.probing = false);
  }

  Future<void> _release() async {
    try {
      await ref
          .read(serialServiceProvider)
          .sendAndReceive(
            CommandBuilder.buildManagementCommand(addressIndex: _address, row: 0),
            timeout: const Duration(milliseconds: 300),
          );
    } catch (_) {
      // Bilinçli: Yoklama: yanıt gelmemesi "cevap yok" demektir; sonuç çağırana dönüş değeriyle bildirilir.
    }
  }

  @override
  Widget build(BuildContext context) {
    final connected = ref.watch(sessionProvider.select((s) => s.port != null));
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        SectionCard(
          title: 'Kart taraması',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Seçilen yönetim kartında satır 01–26 taranır (client taramasıyla aynı kod). Her kart için ham tip cevabı '
                've bu tip numarasıyla eşleşen servis tanımları gösterilir. Birden fazla tanım eşleşirse client ilkini seçer.',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Yönetim kartı: '),
                  AddressPicker(value: _address, onChanged: (v) => setState(() => _address = v)),
                  const SizedBox(width: 16),
                  BusyButton(label: 'Kartları tara', busy: _busy, onPressed: connected ? _scan : null),
                ],
              ),
              if (_classification != null && _rows.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Sınıf: $_classification', style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
              if (_error != null) ...[
                const SizedBox(height: 8),
                ErrorText(_error!),
              ],
            ],
          ),
        ),
        for (final row in _rows) _CardTile(row: row, describe: _describe, onProbe: () => _probeCubic(row)),
      ],
    );
  }
}

class _CardTile extends StatelessWidget {
  const _CardTile({required this.row, required this.describe, required this.onProbe});

  final _CardRow row;
  final String Function(_CardRow) describe;
  final VoidCallback onProbe;

  @override
  Widget build(BuildContext context) {
    final ok = row.matches.length == 1;
    final type = ok ? row.typeOf(row.matches.first) : null;
    final isKubik = row.matches.any((c) => row.typeOf(c)?.isKubik ?? false);
    final mono = monoStyle();
    return SectionCard(
      title: 'Satır ${row.card.rowAddress.toString().padLeft(2, '0')} — ${type?.name ?? (row.card.isSerum ? 'Serum kartı' : 'Tip ${row.card.databaseTypeId}')}',
      trailing: ResultBadge(
        result: ok ? StepResult.ok : StepResult.fail,
        label: row.matches.isEmpty ? 'Tanım yok' : (ok ? '${type?.compartmentCount ?? '?'} göz' : '${row.matches.length} tanım eşleşti'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ham tip cevabı: ${row.card.rawTypeResponse.trim()}   →   tip no ${row.card.databaseTypeId}', style: mono),
          const SizedBox(height: 6),
          for (final c in row.matches)
            Text(
              '• config ${c.id}: ${row.typeOf(c)?.name ?? 'tip ${c.drawerTypeId} bulunamadı'} — '
              '${row.typeOf(c)?.compartmentCount ?? '?'} göz${(row.typeOf(c)?.isKubik ?? false) ? ', kübik' : ''}',
            ),
          if (row.matches.length > 1)
            Text(
              'Aynı tip numarasına birden fazla tanım bağlı: client ilk tanımı seçer, çekmece yanlış tipte görünebilir.',
              style: TextStyle(color: TestStatus.failed.color),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: row.probing ? null : onProbe,
                icon: const Icon(Icons.grid_view),
                label: Text(isKubik ? 'Kübik gözleri yokla' : 'Kübik yokla (Z M)'),
              ),
              if (row.probing) ...[
                const SizedBox(width: 12),
                const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              ],
              if (row.cubicProbe != null && !row.probing) ...[
                const SizedBox(width: 12),
                Text('${row.cubicActiveCount} göz cevap verdi', style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ],
          ),
          if (row.cubicProbe != null) ...[
            const SizedBox(height: 8),
            Table(
              defaultColumnWidth: const FixedColumnWidth(64),
              border: TableBorder.all(color: MedColors.border),
              children: [
                TableRow(
                  children: [
                    const Padding(padding: EdgeInsets.all(4), child: Text('kart \\ göz')),
                    for (var lid = 1; lid <= cubicMaxLid; lid++)
                      Padding(padding: const EdgeInsets.all(4), child: Text(lid.toString().padLeft(2, '0'))),
                  ],
                ),
                for (var card = 1; card <= cubicMaxCard; card++)
                  TableRow(
                    children: [
                      Padding(padding: const EdgeInsets.all(4), child: Text('kart $card')),
                      for (var lid = 1; lid <= cubicMaxLid; lid++)
                        Builder(
                          builder: (_) {
                            final at = (card: card, lid: lid);
                            final probed = row.cubicProbe!.containsKey(at);
                            final cell = row.cubicProbe![at];
                            return Container(
                              padding: const EdgeInsets.all(4),
                              color: !probed
                                  ? null
                                  : (cell != null && cell.contains('ok')
                                        ? TestStatus.passed.colors.background
                                        : TestStatus.failed.colors.background),
                              child: Text(probed ? (cell ?? '-') : '', style: mono),
                            );
                          },
                        ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
