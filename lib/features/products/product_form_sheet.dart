import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'product.dart';
import 'product_repository.dart';

Future<ProductFormPayload?> showProductFormSheet(
  BuildContext context, {
  Product? initial,
}) {
  return showModalBottomSheet<ProductFormPayload>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ProductFormSheet(initial: initial),
  );
}

class _ProductFormSheet extends StatefulWidget {
  const _ProductFormSheet({this.initial});

  final Product? initial;

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _brandController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _imageUrlController;
  final _currencyFormatter = _BrlCurrencyFormatter();

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name ?? '');
    _brandController = TextEditingController(text: widget.initial?.brand ?? '');
    _descriptionController = TextEditingController(
      text: widget.initial?.description ?? '',
    );
    _imageUrlController = TextEditingController(
      text: widget.initial?.imageUrl ?? '',
    );
    final initialPrice = widget.initial?.price;
    if (initialPrice != null) {
      final str = initialPrice.toStringAsFixed(2);
      final newValue = TextEditingValue(text: str.replaceAll('.', ''));
      final formatted = _currencyFormatter.formatEditUpdate(
        TextEditingValue.empty,
        newValue,
      );
      _priceController = TextEditingController(text: formatted.text);
    } else {
      _priceController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final parsedPrice = _parsePrice(_priceController.text);
    if (parsedPrice == null || parsedPrice <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe um preco valido maior que zero.'),
        ),
      );
      return;
    }

    Navigator.of(context).pop(
      ProductFormPayload(
        name: _nameController.text.trim(),
        brand: _brandController.text.trim(),
        description: _descriptionController.text.trim(),
        price: parsedPrice,
        imageUrl: _normalizeImageUrl(_imageUrlController.text),
      ),
    );
  }

  String? _normalizeImageUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }

  double? _parsePrice(String value) {
    if (value.trim().isEmpty) return null;
    try {
      final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.isEmpty) return null;
      return double.parse(digits) / 100;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 8,
          bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isEditing ? 'Editar produto' : 'Novo produto',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nome do produto',
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Informe o nome do produto';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _brandController,
                  decoration: const InputDecoration(labelText: 'Marca'),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Informe a marca';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Descricao'),
                  maxLines: 3,
                  minLines: 2,
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return 'Informe a descricao';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [_currencyFormatter],
                  decoration: const InputDecoration(labelText: 'Preco (R\$)'),
                  validator: (value) {
                    final parsed = _parsePrice(value ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Informe um preco valido';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _imageUrlController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'URL da imagem (qualquer link HTTP)',
                  ),
                  validator: (value) {
                    final raw = (value ?? '').trim();
                    if (raw.isEmpty) {
                      return null;
                    }
                    final uri = Uri.tryParse(raw);
                    final valid =
                        uri != null && uri.hasScheme && uri.host.isNotEmpty;
                    if (!valid) {
                      return 'Informe uma URL valida';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Salvar produto'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrlCurrencyFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) {
      return newValue.copyWith(text: '');
    }

    final double value = double.parse(digitsOnly) / 100;
    final String strValue = value.toStringAsFixed(2);
    final List<String> parts = strValue.split('.');
    final String intPart = parts[0];
    final String decPart = parts.length > 1 ? parts[1] : '00';

    String parsedIntPart = '';
    for (int i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) {
        parsedIntPart += '.';
      }
      parsedIntPart += intPart[i];
    }

    final String finalString = 'R\$ $parsedIntPart,$decPart';

    return newValue.copyWith(
      text: finalString,
      selection: TextSelection.collapsed(offset: finalString.length),
    );
  }
}
