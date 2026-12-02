import 'package:flutter/material.dart';

/// Par de campos numéricos (mínimo / máximo) usado na tela de configurações
/// para editar os limiares de alerta de uma variável.
class ThresholdField extends StatelessWidget {
  const ThresholdField({
    super.key,
    required this.label,
    required this.unit,
    required this.minController,
    required this.maxController,
  });

  final String label;
  final String unit;
  final TextEditingController minController;
  final TextEditingController maxController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: minController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: InputDecoration(labelText: 'Mínimo ($unit)'),
                  validator: (v) =>
                      double.tryParse((v ?? '').replaceAll(',', '.')) == null
                          ? 'Valor inválido'
                          : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: maxController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: InputDecoration(labelText: 'Máximo ($unit)'),
                  validator: (v) =>
                      double.tryParse((v ?? '').replaceAll(',', '.')) == null
                          ? 'Valor inválido'
                          : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
