import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/gherza_widgets.dart';
import '../../cubits/stash_cubit.dart';
import '../../l10n.dart';
import '../auth/login_page.dart';
import 'add_yarn_page.dart';
import 'stash_models.dart';
import '../../widgets.dart' show PageHeader;
import '../page_parts.dart' show HeaderButtons;


/// Stash tab: the user's yarns and tools (kept by the StashCubit and
/// saved in the local database). It brings its own title and + button.
class StashPage extends StatefulWidget {
  const StashPage({super.key});

  @override
  State<StashPage> createState() => _StashPageState();
}

class _StashPageState extends State<StashPage> {
  StashCubit get _stash => context.read<StashCubit>();
  int _tab = 0; // 0 = Yarn, 1 = Hooks & Tools

  Future<void> _addYarn() async {
    // Adding to the stash needs an account: guests go through Log in first.
    if (!await ensureSignedIn(context) || !mounted) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddYarnPage()),
    );
    if (saved == true && mounted) {
      showGherzaSnack(context, context.tr('yarn_saved'));
    }
  }

  Future<void> _addTool() async {
    if (!await ensureSignedIn(context) || !mounted) return;
    final item = await showModalBottomSheet<ToolItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: GherzaColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AddToolSheet(),
    );
    if (item != null && mounted) {
      _stash.saveTool(item);
      showGherzaSnack(context, context.tr('tool_added'));
    }
  }

  /// Undo saves the same item again; it goes back to its old place
  /// because the lists are ordered by when items were added.
  void _removeYarn(YarnItem item) {
    final stash = _stash;
    stash.removeYarn(item.id);
    showGherzaSnack(
      context,
      context.tr('x_removed').replaceAll('{x}', item.name),
      action: SnackBarAction(
        label: context.tr('undo'),
        textColor: GherzaColors.blush,
        onPressed: () => stash.saveYarn(item),
      ),
    );
  }

  void _removeTool(ToolItem item) {
    final stash = _stash;
    stash.removeTool(item.id);
    showGherzaSnack(
      context,
      context.tr('x_removed').replaceAll('{x}', item.name),
      action: SnackBarAction(
        label: context.tr('undo'),
        textColor: GherzaColors.blush,
        onPressed: () => stash.saveTool(item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GherzaColors.cream,
      floatingActionButton: FloatingActionButton(
        onPressed: _tab == 0 ? _addYarn : _addTool,
        tooltip: context.tr(_tab == 0 ? 'add_yarn' : 'add_tool'),
        backgroundColor: GherzaColors.primary,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 28),
      ),
      body: SafeArea(
  child: Column(
    children: [
      PageHeader(
        title: context.tr('stash'),
        actions: const [HeaderButtons()],
      ),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // the old title Text and its SizedBox are DELETED
              _Segmented(
                index: _tab,
                labels: [context.tr('yarn_tab'), context.tr('tools_tab')],
                onChanged: (i) => setState(() => _tab = i),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<StashCubit, StashState>(
                  builder: (context, stash) => _tab == 0
                      ? _yarnList(stash.yarns)
                      : _toolList(stash.tools),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  ),
),
    );
  }

  Widget _yarnList(List<YarnItem> yarns) {
    if (yarns.isEmpty) {
      return _EmptyState(
        icon: Icons.inventory_2_outlined,
        title: context.tr('no_yarn'),
        message: context.tr('no_yarn_msg'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: yarns.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final y = yarns[i];
        return _Swipe(
          itemKey: ValueKey(y.id),
          onDismissed: () => _removeYarn(y),
          child: GherzaCard(
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: y.color,
                    shape: BoxShape.circle,
                    border: Border.all(color: GherzaColors.border),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(y.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: GherzaColors.ink)),
                      const SizedBox(height: 2),
                      Text(
                          '${trStash(context, y.colorName)} · '
                          '${trStash(context, y.weight)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12, color: GherzaColors.inkSoft)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(y.quantityText(context),
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: GherzaColors.ink)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _toolList(List<ToolItem> tools) {
    if (tools.isEmpty) {
      return _EmptyState(
        icon: Icons.handyman_outlined,
        title: context.tr('no_tools'),
        message: context.tr('no_tools_msg'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: tools.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final t = tools[i];
        return _Swipe(
          itemKey: ValueKey(t.id),
          onDismissed: () => _removeTool(t),
          child: GherzaCard(
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                      color: GherzaColors.blush, shape: BoxShape.circle),
                  child: const Icon(Icons.edit_outlined,
                      size: 20, color: GherzaColors.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.name,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: GherzaColors.ink)),
                      if (t.detail.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(t.detail,
                            style: const TextStyle(
                                fontSize: 12, color: GherzaColors.inkSoft)),
                      ],
                    ],
                  ),
                ),
                Text('×${t.quantity}',
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: GherzaColors.inkSoft)),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Swipe left to delete, with an Undo snackbar handled by the page.
class _Swipe extends StatelessWidget {
  const _Swipe(
      {required this.itemKey, required this.onDismissed, required this.child});
  final Key itemKey;
  final VoidCallback onDismissed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: itemKey,
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      // "End" side, so the bin is on the correct side in Arabic too.
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 20),
        decoration: BoxDecoration(
          color: GherzaColors.danger,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: child,
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented(
      {required this.index, required this.labels, required this.onChanged});
  final int index;
  final List<String> labels;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: GherzaColors.blush,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == index
                          ? GherzaColors.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(labels[i],
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: i == index
                                ? Colors.white
                                : GherzaColors.primary)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState(
      {required this.icon, required this.title, required this.message});
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: GherzaColors.rose),
          const SizedBox(height: 12),
          Text(title,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: GherzaColors.ink)),
          const SizedBox(height: 4),
          Text(message,
              style: const TextStyle(color: GherzaColors.inkSoft)),
        ],
      ),
    );
  }
}

class _AddToolSheet extends StatefulWidget {
  const _AddToolSheet();

  @override
  State<_AddToolSheet> createState() => _AddToolSheetState();
}

class _AddToolSheetState extends State<_AddToolSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _detail = TextEditingController();
  int _qty = 1;

  @override
  void dispose() {
    _name.dispose();
    _detail.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final now = DateTime.now();
    Navigator.of(context).pop(ToolItem(
      id: now.microsecondsSinceEpoch.toString(),
      addedAt: now,
      name: _name.text.trim(),
      detail: _detail.text.trim(),
      quantity: _qty,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('add_tool_title'),
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: GherzaColors.ink)),
            const SizedBox(height: 16),
            GherzaField(
              label: context.tr('name'),
              controller: _name,
              hint: context.tr('tool_name_hint'),
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? context.tr('enter_name')
                  : null,
            ),
            const SizedBox(height: 14),
            GherzaField(
              label: context.tr('note_optional'),
              controller: _detail,
              hint: context.tr('tool_note_hint'),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(context.tr('quantity'),
                    style:
                        const TextStyle(fontSize: 14, color: GherzaColors.ink)),
                const Spacer(),
                IconButton(
                  tooltip: context.tr('less'),
                  style: IconButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      side: const BorderSide(color: GherzaColors.primary)),
                  icon: const Icon(Icons.remove, color: GherzaColors.primary),
                  onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                ),
                SizedBox(
                  width: 56,
                  child: Text('$_qty',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: GherzaColors.ink)),
                ),
                IconButton(
                  tooltip: context.tr('more'),
                  style: IconButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      backgroundColor: GherzaColors.primary),
                  icon: const Icon(Icons.add, color: Colors.white),
                  onPressed: () => setState(() => _qty++),
                ),
              ],
            ),
            const SizedBox(height: 20),
            GherzaButton(label: context.tr('save'), onPressed: _save),
          ],
        ),
      ),
    );
  }
}
