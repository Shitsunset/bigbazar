import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';

class PriceFilterDialog extends StatefulWidget {
  final double? minPrice;
  final double? maxPrice;
  final Function(double?, double?) onApply;
  
  const PriceFilterDialog({
    super.key,
    this.minPrice,
    this.maxPrice,
    required this.onApply,
  });
  
  @override
  State<PriceFilterDialog> createState() => _PriceFilterDialogState();
}

class _PriceFilterDialogState extends State<PriceFilterDialog> {
  late final TextEditingController _minController;
  late final TextEditingController _maxController;
  final _formKey = GlobalKey<FormState>();
  
  @override
  void initState() {
    super.initState();
    _minController = TextEditingController(
      text: widget.minPrice?.toStringAsFixed(0) ?? '',
    );
    _maxController = TextEditingController(
      text: widget.maxPrice?.toStringAsFixed(0) ?? '',
    );
  }
  
  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }
  
  void _apply() {
    if (_formKey.currentState!.validate()) {
      final min = _minController.text.isEmpty
          ? null
          : double.tryParse(_minController.text);
      final max = _maxController.text.isEmpty
          ? null
          : double.tryParse(_maxController.text);
      
      widget.onApply(min, max);
      Navigator.of(context).pop();
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Фильтр по цене'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _minController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Мин. цена',
                border: OutlineInputBorder(),
                prefixText: '₽ ',
              ),
              validator: Validators.price,
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            TextFormField(
              controller: _maxController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Макс. цена',
                border: OutlineInputBorder(),
                prefixText: '₽ ',
              ),
              validator: Validators.price,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            _minController.clear();
            _maxController.clear();
            widget.onApply(null, null);
            Navigator.of(context).pop();
          },
          child: const Text('Сбросить'),
        ),
        FilledButton(
          onPressed: _apply,
          child: const Text('Применить'),
        ),
      ],
    );
  }
}










