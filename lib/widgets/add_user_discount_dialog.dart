import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/user_discount.dart';
import '../providers/user_discounts_provider.dart';
import '../config/design_tokens.dart';

class AddUserDiscountDialog extends StatefulWidget {
  const AddUserDiscountDialog({super.key});

  @override
  State<AddUserDiscountDialog> createState() => _AddUserDiscountDialogState();
}

class _AddUserDiscountDialogState extends State<AddUserDiscountDialog> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  bool _isPercentage = false;
  final List<DiscountRule> _rules = [];
  String _operator = 'AND';

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _addRule() {
    setState(() {
      _rules.add(
        DiscountRule(target: 'brand', value: '', logicalOperator: _operator),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: AppDesign.rounded(AppDesign.cardRadius),
      ),
      title: const Text('Add Discount'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title (e.g. Repsol Waylet)',
              ),
            ),
            const SizedBox(height: AppDesign.controlRadius),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Amount'),
                  ),
                ),
                const SizedBox(width: 16),
                DropdownButton<bool>(
                  value: _isPercentage,
                  onChanged: (val) {
                    if (val != null) setState(() => _isPercentage = val);
                  },
                  items: const [
                    DropdownMenuItem(value: false, child: Text('Cents/L')),
                    DropdownMenuItem(
                      value: true,
                      child: Text('% (Percentage)'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppDesign.sectionSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rules',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (_rules.isNotEmpty)
                  DropdownButton<String>(
                    value: _operator,
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _operator = val;
                          for (var r in _rules) {
                            r.logicalOperator = val;
                          }
                        });
                      }
                    },
                    items: const [
                      DropdownMenuItem(
                        value: 'AND',
                        child: Text('Match ALL (AND)'),
                      ),
                      DropdownMenuItem(
                        value: 'OR',
                        child: Text('Match ANY (OR)'),
                      ),
                    ],
                  ),
              ],
            ),
            ..._rules.asMap().entries.map((e) {
              final i = e.key;
              final rule = e.value;
              return Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: rule.target,
                      onChanged: (val) {
                        if (val != null) setState(() => rule.target = val);
                      },
                      items: const [
                        DropdownMenuItem(value: 'brand', child: Text('Brand')),
                        DropdownMenuItem(value: 'name', child: Text('Name')),
                        DropdownMenuItem(
                          value: 'location',
                          child: Text('City/Province'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: TextField(
                      onChanged: (val) => rule.value = val,
                      decoration: const InputDecoration(hintText: 'Value'),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.remove_circle,
                      color: theme.colorScheme.error,
                    ),
                    onPressed: () => setState(() => _rules.removeAt(i)),
                  ),
                ],
              );
            }),
            TextButton.icon(
              onPressed: _addRule,
              icon: const Icon(Icons.add),
              label: const Text('Add Rule'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final title = _titleController.text.trim();
            final amount =
                double.tryParse(_amountController.text.replaceAll(',', '.')) ??
                0.0;
            if (title.isNotEmpty && amount > 0) {
              final discount = UserDiscount(
                title: title,
                amount: amount,
                isPercentage: _isPercentage,
                rules: _rules,
              );
              context.read<UserDiscountsProvider>().addDiscount(discount);
              Navigator.pop(context);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
