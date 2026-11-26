import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../providers/task_provider.dart';
import '../widgets/priority_badge.dart';
import '../widgets/activity_chart.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key, required this.provider});
  final TaskProvider provider;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        'Cada tarea cuenta',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 8),
      const Text(
        'Resumen de todas tus tareas locales.',
        style: TextStyle(color: AppColors.muted),
      ),
      const SizedBox(height: 24),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Semantics(
                label:
                    'Cumplimiento ${(provider.progress * 100).round()} por ciento',
                child: SizedBox(
                  width: 160,
                  height: 160,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: provider.progress,
                          strokeWidth: 12,
                          backgroundColor: AppColors.border,
                          strokeCap: StrokeCap.round,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(provider.progress * 100).round()}%',
                            style: const TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Cumplimiento',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 28,
                runSpacing: 20,
                children: [
                  _Count('${provider.total}', 'Total', AppColors.blue),
                  _Count(
                    '${provider.completed}',
                    'Completadas',
                    AppColors.green,
                  ),
                  _Count('${provider.pending}', 'Pendientes', AppColors.amber),
                ],
              ),
              if (provider.total == 0)
                const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: Text(
                    'Las estadísticas aparecerán a medida que crees tareas.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted),
                  ),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 22),
      ActivityChart(tasks: provider.tasks),
      const SizedBox(height: 22),
      _Distribution(
        title: 'Tareas por categoría',
        values: provider.categories,
        total: provider.total,
        colors: const [
          AppColors.blue,
          Color(0xFF7068FF),
          AppColors.green,
          AppColors.amber,
          AppColors.muted,
        ],
      ),
      const SizedBox(height: 22),
      _Distribution(
        title: 'Tareas por prioridad',
        values: provider.priorities,
        total: provider.total,
        colors: provider.priorities.keys.map(priorityColor).toList(),
      ),
      const SizedBox(height: 26),
      const Text(
        'Calculado con los registros guardados. Se actualiza al crear, completar, editar o eliminar una tarea.',
        style: TextStyle(fontSize: 12, color: AppColors.muted),
      ),
      const SizedBox(height: 30),
    ],
  );
}

class _Count extends StatelessWidget {
  const _Count(this.value, this.label, this.color);
  final String value, label;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        value,
        style: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
      Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
    ],
  );
}

class _Distribution extends StatelessWidget {
  const _Distribution({
    required this.title,
    required this.values,
    required this.total,
    required this.colors,
  });
  final String title;
  final Map<String, int> values;
  final int total;
  final List<Color> colors;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 22),
          ...values.entries.indexed.map((entry) {
            final value = entry.$2;
            final fraction = total == 0 ? 0.0 : value.value / total;
            return Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(value.key)),
                      Text(
                        '${value.value} · ${(fraction * 100).round()}%',
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: fraction,
                    minHeight: 7,
                    color: colors[entry.$1],
                    backgroundColor: AppColors.border,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    ),
  );
}
