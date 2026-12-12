import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/statistics_cubit.dart';
import '../cubit/statistics_state.dart';

/// يفتح اختيار تاريخ البداية ثم النهاية، ويطبق الفترة.
Future<void> pickStatsRange(BuildContext context) async {
  final cubit = context.read<StatisticsCubit>();
  final current = cubit.state;
  final now = DateTime.now();

  final from = await showDatePicker(
    context: context,
    initialDate: current.from,
    firstDate: DateTime(2000),
    lastDate: DateTime(now.year + 5),
    helpText: AppStrings.statsPickStart,
    confirmText: AppStrings.statsNext,
    cancelText: AppStrings.cancel,
  );

  if (from == null || !context.mounted) return;

  final to = await showDatePicker(
    context: context,
    initialDate: current.to.isBefore(from) ? from : current.to,
    firstDate: from,
    lastDate: DateTime(now.year + 5),
    helpText: AppStrings.statsPickEnd,
    confirmText: AppStrings.statsApplyRange,
    cancelText: AppStrings.cancel,
  );

  if (to == null) return;

  await cubit.selectRange(from, to);
}

class StatsPeriodSelector extends StatelessWidget {
  const StatsPeriodSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StatisticsCubit, StatisticsState>(
      buildWhen: (a, b) => a.period != b.period,
      builder: (context, state) {
        final cubit = context.read<StatisticsCubit>();

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _PeriodChip(
              label: AppStrings.statsToday,
              selected: state.period == StatsPeriod.today,
              onTap: cubit.selectToday,
            ),
            _PeriodChip(
              label: AppStrings.statsMonth,
              selected: state.period == StatsPeriod.month,
              onTap: cubit.selectMonth,
            ),
            _PeriodChip(
              label: AppStrings.statsCustom,
              selected: state.period == StatsPeriod.custom,
              onTap: () => pickStatsRange(context),
            ),
          ],
        );
      },
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary.withValues(alpha: 0.13),
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: selected
            ? AppColors.primary.withValues(alpha: 0.4)
            : AppColors.border,
      ),
      labelStyle: TextStyle(
        color: selected ? AppColors.primary : AppColors.textSecondary,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}

class StatsRangeBar extends StatelessWidget {
  const StatsRangeBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StatisticsCubit, StatisticsState>(
      buildWhen: (a, b) =>
      a.from != b.from || a.to != b.to || a.period != b.period,
      builder: (context, state) {
        final text = state.isSingleDay
            ? AppStrings.statsDateLabel(Formatters.date(state.from))
            : AppStrings.statsRange(
          Formatters.date(state.from),
          Formatters.date(state.to),
        );

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (state.period == StatsPeriod.custom)
                TextButton.icon(
                  onPressed: () => pickStatsRange(context),
                  icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                  label: const Text(AppStrings.edit),
                ),
            ],
          ),
        );
      },
    );
  }
}