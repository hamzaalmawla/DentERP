import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../sensor/viewmodel/sensor_providers.dart';
import '../viewmodel/clinic_today_view_model.dart';
import 'clinic_day_panel.dart';

/// Clinic today (SV-11, US-21): the chair × session grid of a chosen clinic and date with
/// the students on each chair. The supervisor marks attendance in bulk and moves a student
/// to another chair for a session. The top bar offers "Chairs now" and "Report a fault",
/// each only when its callback is set.
class ClinicTodayView extends ConsumerWidget {
  const ClinicTodayView({
    super.key,
    this.onOpenChairsNow,
    this.onOpenSensorImages,
    this.onReportFault,
  });

  /// Opens Chairs now (SV-15).
  final VoidCallback? onOpenChairsNow;

  /// Opens the X-ray sensor images (SV-16).
  final VoidCallback? onOpenSensorImages;

  /// Opens Report a fault (SV-13).
  final VoidCallback? onReportFault;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(clinicTodayViewModelProvider);
    final viewModel = ref.read(clinicTodayViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.clinicTodayTitle),
        actions: [
          if (onOpenChairsNow case final open?)
            IconButton(
              key: const ValueKey('clinicToday.chairsNow'),
              icon: const Icon(Icons.chair_alt_outlined),
              tooltip: l10n.chairsNowTitle,
              onPressed: open,
            ),
          if (onOpenSensorImages case final open?
              when ref.watch(sensorSupportedProvider))
            IconButton(
              key: const ValueKey('clinicToday.sensorImages'),
              icon: const Icon(Icons.sensors),
              tooltip: l10n.sensorTitle,
              onPressed: open,
            ),
          if (onReportFault case final report?)
            IconButton(
              key: const ValueKey('clinicToday.reportFault'),
              icon: const Icon(Icons.report_problem_outlined),
              tooltip: l10n.reportFaultTitle,
              onPressed: report,
            ),
        ],
      ),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('clinicToday.clinics.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.clinicTodayClinicsLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        AsyncData(:final value) when value.clinics.isEmpty => EmptyState(
          key: const ValueKey('clinicToday.clinics.empty'),
          message: l10n.clinicTodayClinicsEmpty,
          icon: Icons.domain_disabled_outlined,
        ),
        AsyncData(:final value) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ClinicChips(choice: value, onSelect: viewModel.selectClinic),
            _DateRow(
              choice: value,
              onShift: viewModel.shiftDay,
              onPick: viewModel.selectDay,
            ),
            const Divider(height: 1),
            Expanded(
              child: switch (value.clinicId) {
                null => EmptyState(
                  key: const ValueKey('clinicToday.chooseClinic'),
                  message: l10n.clinicTodayChooseClinic,
                  icon: Icons.event_seat_outlined,
                ),
                final clinicId => ClinicDayPanel(
                  key: ValueKey('clinicToday.panel.$clinicId.${value.day}'),
                  clinicId: clinicId,
                  day: value.day,
                ),
              },
            ),
          ],
        ),
        _ => const LoadingState(),
      },
    );
  }
}

class _ClinicChips extends StatelessWidget {
  const _ClinicChips({required this.choice, required this.onSelect});

  final ClinicTodayChoice choice;
  final void Function(int clinicId) onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        0,
      ),
      child: Row(
        children: [
          for (final clinic in choice.clinics)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: ChoiceChip(
                key: ValueKey('clinicToday.clinic.${clinic.id}'),
                label: Text(
                  l10n.clinicTodayClinicLabel(clinic.number, clinic.name),
                ),
                selected: clinic.id == choice.clinicId,
                onSelected: (_) => onSelect(clinic.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({
    required this.choice,
    required this.onShift,
    required this.onPick,
  });

  final ClinicTodayChoice choice;
  final void Function(int days) onShift;
  final void Function(DateTime day) onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = DateFormat.yMMMMEEEEd(l10n.localeName).format(choice.day);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('clinicToday.previousDay'),
            tooltip: l10n.clinicTodayPreviousDay,
            icon: const Icon(Icons.chevron_left),
            onPressed: () => onShift(-1),
          ),
          Expanded(
            child: TextButton.icon(
              key: const ValueKey('clinicToday.date'),
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                choice.isToday ? '${l10n.clinicTodayToday} · $date' : date,
                textAlign: TextAlign.center,
              ),
              onPressed: () => _pick(context),
            ),
          ),
          IconButton(
            key: const ValueKey('clinicToday.nextDay'),
            tooltip: l10n.clinicTodayNextDay,
            icon: const Icon(Icons.chevron_right),
            onPressed: () => onShift(1),
          ),
        ],
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final today = choice.today;
    final first = DateTime(today.year - 1, today.month, today.day);
    final last = DateTime(today.year + 1, today.month, today.day);
    final initial = choice.day.isBefore(first)
        ? first
        : choice.day.isAfter(last)
        ? last
        : choice.day;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      helpText: AppLocalizations.of(context).clinicTodayChooseDate,
    );
    if (picked != null) onPick(picked);
  }
}
