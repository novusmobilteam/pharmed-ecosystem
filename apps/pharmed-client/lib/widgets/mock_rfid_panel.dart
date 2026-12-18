// [SWREQ-CORE-007] Sahte RFID geliştirme paneli.
//
// Sahte okuyucu açıkken (RFID_REAL=false), bir mobil işlem kabini ilk kez
// taradıktan sonra sol altta "Sahte RFID" düğmesi çıkar;
// açılan panelden kabindeki etiketler konup çıkarılır (bkz.
// [MockRfidController]). Dialogların üstünde kalması için MaterialApp
// builder'ında, Navigator'ın üstüne yerleşir. Gerçek okuyucuda hiçbir şey çizmez.
// Teknik bir test aracıdır ([BuildVariantBadge] gibi); yerelleştirilmez.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/hardware/rfid/mock/mock_rfid_controller.dart';

class MockRfidPanelHost extends ConsumerStatefulWidget {
  const MockRfidPanelHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MockRfidPanelHost> createState() => _MockRfidPanelHostState();
}

class _MockRfidPanelHostState extends ConsumerState<MockRfidPanelHost> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(mockRfidControllerProvider);
    if (controller == null) return widget.child;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => Stack(
        textDirection: TextDirection.ltr,
        children: [
          child!,
          // Bir mobil işlem ilk taramayı yapana kadar (ör. master kabinde) gizli.
          if (controller.hint != null)
            Positioned(
              left: 8,
              bottom: 34,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: _open
                    ? _Panel(controller: controller, onClose: () => setState(() => _open = false))
                    : _Fab(count: controller.present.length, onTap: () => setState(() => _open = true)),
              ),
            ),
        ],
      ),
      child: widget.child,
    );
  }
}

const _ink = Color(0xFF1F2933);
const _muted = Color(0xFF6B7785);
const _line = Color(0xFFDCE2E8);
const _accent = Color(0xFF9A6205);
const _ok = Color(0xFF1E8E5A);

const _text = TextStyle(color: _ink, fontSize: 12, decoration: TextDecoration.none);

class _Fab extends StatelessWidget {
  const _Fab({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _accent,
      borderRadius: BorderRadius.circular(16),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.sensors, size: 16, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                'Sahte RFID · $count',
                style: _text.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.controller, required this.onClose});

  final MockRfidController controller;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final hint = controller.hint;
    final opEpcs = (hint?.operationEpcs.toList() ?? <String>[])..sort();
    final others = controller.otherEpcs;
    final moveLabel = switch (hint?.move) {
      MockRfidMove.place => 'İşlem ilaçlarını kabine koy',
      MockRfidMove.remove => 'İşlem ilaçlarını kabinden çıkar',
      _ => null,
    };

    return Material(
      color: Colors.white,
      elevation: 8,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Container(
        width: 360,
        constraints: const BoxConstraints(maxHeight: 520),
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: _line),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: _accent,
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              child: Row(
                children: [
                  const Icon(Icons.sensors, size: 18, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sahte RFID · ${controller.present.length} etiket okunuyor',
                          style: _text.copyWith(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        Text(
                          hint == null ? 'Henüz tarama yapan bir işlem yok' : 'Son işlem: ${hint.title}',
                          style: _text.copyWith(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: onClose,
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.close, size: 18, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: Text(
                'Çekmece açıkken etiket koyun / çıkarın, sonra çekmeceyi kapatın. '
                'Kapanış taraması bu listeyi okur.',
                style: _text.copyWith(color: _muted, fontSize: 11),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (moveLabel != null) _Chip(label: moveLabel, primary: true, onTap: controller.applyExpectedMove),
                  _Chip(label: 'Yabancı etiket koy', onTap: controller.addForeignTag),
                  _Chip(label: 'Kabin listesine sıfırla', onTap: controller.resetToCabinList),
                ],
              ),
            ),
            const Divider(height: 1, color: _line),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: 8),
                children: [
                  if (opEpcs.isNotEmpty) ...[
                    const _Section('Bu işlemin etiketleri'),
                    for (final epc in opEpcs) _TagRow(controller: controller, epc: epc),
                  ],
                  _Section(others.isEmpty ? 'Kabinde başka etiket yok' : 'Kabindeki diğer etiketler'),
                  for (final epc in others) _TagRow(controller: controller, epc: epc),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: Text(
        title.toUpperCase(),
        style: _text.copyWith(color: _muted, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.4),
      ),
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({required this.controller, required this.epc});

  final MockRfidController controller;
  final String epc;

  @override
  Widget build(BuildContext context) {
    final inside = controller.isPresent(epc);
    final short = epc.length > 8 ? '…${epc.substring(epc.length - 8)}' : epc;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: inside ? _ok : _line, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.labelOf(epc) ?? 'Bilinmeyen etiket',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _text.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  '$short · ${inside ? 'kabinde' : 'kabinde değil'}',
                  style: _text.copyWith(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
          _Chip(label: inside ? 'Çıkar' : 'Koy', onTap: () => controller.toggle(epc)),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.onTap, this.primary = false});

  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: primary ? _accent : const Color(0xFFF3F5F7),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            label,
            style: _text.copyWith(color: primary ? Colors.white : _ink, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
