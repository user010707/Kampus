import 'package:material_ui/material_ui.dart';

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    required this.label,
    super.key,
    this.selected = false,
    this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
    );
  }
}
