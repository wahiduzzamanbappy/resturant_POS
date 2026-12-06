import 'package:flutter/material.dart';
import 'package:supershop_app/core/theme/app_colors.dart';

class QuickItemEntry extends StatefulWidget {
  const QuickItemEntry({super.key, required this.busy, required this.onAdd});
  final bool busy;
  final Future<bool> Function(String, String, String) onAdd;

  @override
  State<QuickItemEntry> createState() => _QuickItemEntryState();
}

class _QuickItemEntryState extends State<QuickItemEntry> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _qty = TextEditingController(text: '1');
  final _nameFocus = FocusNode();
  final _priceFocus = FocusNode();
  final _qtyFocus = FocusNode();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _qty.dispose();
    _nameFocus.dispose();
    _priceFocus.dispose();
    _qtyFocus.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_saving || widget.busy) return;
    setState(() => _saving = true);
    try {
      final saved = await widget.onAdd(_name.text, _price.text, _qty.text);
      if (!mounted) return;
      if (saved) {
        _name.clear();
        _price.clear();
        _qty.text = '1';
      }
      if (saved) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _nameFocus.requestFocus();
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !_saving && !widget.busy;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.entryBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.entryBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Quick item entry',
              style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          TextField(
            controller: _name,
            focusNode: _nameFocus,
            enabled: enabled,
            decoration: const InputDecoration(labelText: 'Item name'),
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => _priceFocus.requestFocus(),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
                flex: 2,
                child: TextField(
                  controller: _price,
                  focusNode: _priceFocus,
                  enabled: enabled,
                  decoration: const InputDecoration(labelText: 'Price (BDT)'),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _qtyFocus.requestFocus(),
                )),
            const SizedBox(width: 8),
            Expanded(
                child: TextField(
              controller: _qty,
              focusNode: _qtyFocus,
              enabled: enabled,
              decoration: const InputDecoration(labelText: 'Qty'),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _add(),
            )),
          ]),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: enabled ? _add : null,
            icon: const Icon(Icons.add),
            label: Text(_saving ? 'Saving...' : 'Add to bill'),
          ),
        ],
      ),
    );
  }
}
