import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/gherza_widgets.dart';
import '../../cubits/stash_cubit.dart';
import '../../l10n.dart';
import 'stash_models.dart';

class AddYarnPage extends StatefulWidget {
  const AddYarnPage({super.key});

  @override
  State<AddYarnPage> createState() => _AddYarnPageState();
}

class _SwatchOption {
  const _SwatchOption(this.name, this.color);
  final String name;
  final Color color;
}

class _AddYarnPageState extends State<AddYarnPage> {
  static const _swatches = [
    _SwatchOption('Dusty Pink', Color(0xFFD7A1B8)),
    _SwatchOption('Pink', Color(0xFFE8A7C0)),
    _SwatchOption('Cream', Color(0xFFF5ECDD)),
    _SwatchOption('Sage Green', Color(0xFFA3B59A)),
    _SwatchOption('Lavender', Color(0xFFB9A3D0)),
    _SwatchOption('Sky Blue', Color(0xFF9CC3DA)),
    _SwatchOption('Butter Yellow', Color(0xFFF2D98C)),
    _SwatchOption('Terracotta', Color(0xFFC9805F)),
    _SwatchOption('Charcoal', Color(0xFF5A5560)),
  ];
  static const _weights = [
    'Lace (0)', 'Super fine (1)', 'Fine (2)', 'Light (3)',
    'Medium (4)', 'Bulky (5)', 'Super bulky (6)', 'Jumbo (7)',
  ];
  static const _units = ['g', 'oz', 'skeins'];

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _quantity = TextEditingController();
  int _swatch = 0;
  String _weight = 'Medium (4)';
  String _unit = 'g';

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final s = _swatches[_swatch];
    final now = DateTime.now();
    context.read<StashCubit>().saveYarn(YarnItem(
      id: now.microsecondsSinceEpoch.toString(),
      addedAt: now,
      name: _name.text.trim(),
      colorName: s.name,
      color: s.color,
      weight: _weight,
      quantity: double.parse(_quantity.text.trim().replaceAll(',', '.')),
      unit: _unit,
    ));
    Navigator.of(context).pop(true); // StashPage shows the "Yarn saved" toast
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GherzaColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  const SizedBox(width: 44, child: GherzaBackButton()),
                  Expanded(
                    child: Text(context.tr('add_yarn'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: GherzaColors.ink)),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  children: [
                    GherzaField(
                      label: context.tr('name'),
                      controller: _name,
                      hint: context.tr('yarn_name_hint'),
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? context.tr('yarn_name_required')
                          : null,
                    ),
                    const SizedBox(height: 18),
                    Text(context.tr('color'),
                        style: const TextStyle(
                            fontSize: 12, color: GherzaColors.inkSoft)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (var i = 0; i < _swatches.length; i++)
                          Semantics(
                            button: true,
                            selected: i == _swatch,
                            label: trStash(context, _swatches[i].name),
                            child: GestureDetector(
                              onTap: () => setState(() => _swatch = i),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: _swatches[i].color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: i == _swatch
                                        ? GherzaColors.primary
                                        : GherzaColors.border,
                                    width: i == _swatch ? 3 : 1,
                                  ),
                                ),
                                child: i == _swatch
                                    ? const Icon(Icons.check,
                                        size: 20, color: GherzaColors.ink)
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(trStash(context, _swatches[_swatch].name),
                        style: const TextStyle(
                            fontSize: 14, color: GherzaColors.ink)),
                    const SizedBox(height: 18),
                    Text(context.tr('weight'),
                        style: const TextStyle(
                            fontSize: 12, color: GherzaColors.inkSoft)),
                    const SizedBox(height: 6),
                    _Dropdown(
                      value: _weight,
                      items: _weights,
                      label: (v) => trStash(context, v),
                      onChanged: (v) => setState(() => _weight = v),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: GherzaField(
                            label: context.tr('quantity'),
                            controller: _quantity,
                            hint: '100',
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.,]')),
                            ],
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _save(),
                            validator: (v) {
                              final n = double.tryParse(
                                  (v ?? '').trim().replaceAll(',', '.'));
                              if (n == null || n <= 0) {
                                return context.tr('enter_amount');
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(context.tr('unit'),
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: GherzaColors.inkSoft)),
                              const SizedBox(height: 6),
                              _Dropdown(
                                value: _unit,
                                items: _units,
                                label: (v) => trStash(context, v),
                                onChanged: (v) => setState(() => _unit = v),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: GherzaButton(
                  label: context.tr('save_yarn'), onPressed: _save),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dropdown extends StatelessWidget {
  const _Dropdown({
    required this.value,
    required this.items,
    required this.label,
    required this.onChanged,
  });
  final String value; // stored value (English)
  final List<String> items;
  final String Function(String) label; // what is shown (app language)
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: GherzaColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down,
              color: GherzaColors.inkSoft),
          style: const TextStyle(fontSize: 16, color: GherzaColors.ink),
          dropdownColor: Colors.white,
          items: [
            for (final i in items)
              DropdownMenuItem(value: i, child: Text(label(i))),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}
