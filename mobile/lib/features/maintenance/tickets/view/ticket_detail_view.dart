import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/uploads/media_picker.dart';
import '../../../../core/uploads/restored_photo_note.dart';
import '../../../../core/uploads/upload_queue.dart';
import '../../../../core/uploads/upload_state_label.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/maintenance_tickets.dart';
import '../viewmodel/ticket_detail_view_model.dart';
import 'ticket_labels.dart';

/// Ticket detail (MT-05, MT-06, US-19): the ticket, the actions its state allows (start;
/// send for external repair with a note; resolve with a repair note and photos) and every
/// move of the ticket.
class TicketDetailView extends ConsumerWidget {
  const TicketDetailView({
    super.key,
    required this.ticketId,
    required this.chairId,
  });

  final int ticketId;
  final int chairId;

  TicketRef get _ref => (ticketId: ticketId, chairId: chairId);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = ticketDetailViewModelProvider(_ref);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    final value = state.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          value == null
              ? l10n.mtTicketsNumber(ticketId)
              : l10n.ticketTitle(
                  ticketId,
                  value.names.category(value.detail.ticket.categoryId),
                ),
        ),
      ),
      body: switch (state) {
        AsyncError(:final error) when value == null || !state.isLoading =>
          ErrorState(
            key: const ValueKey('mtTicket.error'),
            message: error is ApiError
                ? error.localizedMessage(l10n)
                : l10n.mtTicketsDetailLoadFailed,
            onRetry: () => viewModel.refresh().ignore(),
          ),
        _ when value != null => RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
            children: [
              _Summary(state: value),
              if (value.detail.allows(TicketAction.start) ||
                  value.detail.allows(TicketAction.external))
                _Actions(state: value, viewModel: viewModel),
              if (value.detail.allows(TicketAction.resolve))
                _RepairForm(
                  key: ValueKey('mtTicket.repair.$ticketId'),
                  state: value,
                  viewModel: viewModel,
                ),
              _History(state: value),
            ],
          ),
        ),
        _ => const LoadingState(),
      },
    );
  }
}

/// Shows the message of an action's [outcome], if it has one.
void _report(BuildContext context, TicketActionOutcome outcome, int ticketId) {
  final l10n = AppLocalizations.of(context);
  final message = switch (outcome) {
    TicketActionDone(action: TicketAction.start) => l10n.mtTicketsStarted(
      ticketId,
    ),
    TicketActionDone(action: TicketAction.external) =>
      l10n.mtTicketsSentExternal(ticketId),
    TicketActionDone(action: TicketAction.resolve) =>
      l10n.mtTicketsResolvedMessage(ticketId),
    TicketActionFailed(:final error) => error.localizedMessage(l10n),
    TicketNoteInvalid(:final problem) => l10n.ticketNoteProblem(problem),
    TicketRepairInvalid() ||
    TicketActionNotAllowed() ||
    TicketActionBusy() => null,
  };
  if (message != null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.state});

  final TicketDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ticket = state.detail.ticket;
    final place = l10n.ticketPlace(
      state.names,
      ticket.clinicId,
      ticket.chairId,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusChip(
                  key: const ValueKey('mtTicket.status'),
                  label: l10n.ticketStatusLabel(ticket.status),
                  tone: ticketTone(ticket.status),
                ),
                if (ticket.blocksChair)
                  StatusChip(
                    label: l10n.mtTicketsBlocksChair,
                    tone: StatusTone.warning,
                  ),
                if (ticket.isExternal)
                  StatusChip(
                    label: l10n.mtTicketsRepairedOutside,
                    tone: StatusTone.info,
                  ),
              ],
            ),
            if (place != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
                child: Text(place, style: theme.textTheme.titleSmall),
              ),
            if (ticket.description.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
                child: Text(ticket.description),
              ),
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
              child: Wrap(
                spacing: AppSpacing.md,
                children: [
                  Text(
                    l10n.mtTicketsOpenedOn(l10n.ticketDay(ticket.openedAt)),
                    style: theme.textTheme.bodySmall,
                  ),
                  if (ticket.status != TicketStatus.resolved)
                    Text(
                      l10n.mtTicketsAge(ticket.ageDays),
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            if (ticket.resolution.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
                child: Text(
                  l10n.mtTicketsResolution(ticket.resolution),
                  key: const ValueKey('mtTicket.resolution'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Start (open) and "send for external repair" (in progress).
class _Actions extends StatelessWidget {
  const _Actions({required this.state, required this.viewModel});

  final TicketDetailState state;
  final TicketDetailViewModel viewModel;

  Future<void> _start(BuildContext context) async {
    final outcome = await viewModel.start();
    if (context.mounted) _report(context, outcome, state.detail.ticket.id);
  }

  Future<void> _external(BuildContext context) async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => const _ExternalNoteDialog(),
    );
    if (note == null) return;
    final outcome = await viewModel.markExternal(note);
    if (context.mounted) _report(context, outcome, state.detail.ticket.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = state.busy;
    Widget icon(TicketAction action, IconData data) => busy == action
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(data);
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.detail.allows(TicketAction.start))
              FilledButton.icon(
                key: const ValueKey('mtTicket.start'),
                icon: icon(TicketAction.start, Icons.play_arrow_outlined),
                label: Text(l10n.mtTicketsStart),
                onPressed: busy == null ? () => _start(context).ignore() : null,
              ),
            if (state.detail.allows(TicketAction.external))
              OutlinedButton.icon(
                key: const ValueKey('mtTicket.external'),
                icon: icon(
                  TicketAction.external,
                  Icons.local_shipping_outlined,
                ),
                label: Text(l10n.mtTicketsMarkExternal),
                onPressed: busy == null
                    ? () => _external(context).ignore()
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

/// Asks for the note of an external repair; pops it, or null when cancelled. Send with no
/// note shows "write a note" and stays open.
class _ExternalNoteDialog extends StatefulWidget {
  const _ExternalNoteDialog();

  @override
  State<_ExternalNoteDialog> createState() => _ExternalNoteDialogState();
}

class _ExternalNoteDialogState extends State<_ExternalNoteDialog> {
  final _controller = TextEditingController();
  TicketNoteProblem? _problem;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final problem = ticketNoteProblem(_controller.text);
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.mtTicketsMarkExternal),
      content: TextField(
        key: const ValueKey('mtTicket.externalNote'),
        controller: _controller,
        autofocus: true,
        minLines: 2,
        maxLines: 4,
        maxLength: ticketNoteMaxLength,
        decoration: InputDecoration(
          labelText: l10n.mtTicketsExternalNoteLabel,
          errorText: _problem == null
              ? null
              : l10n.ticketNoteProblem(_problem!),
        ),
        onChanged: (_) {
          if (_problem != null) setState(() => _problem = null);
        },
      ),
      actions: [
        TextButton(
          key: const ValueKey('mtTicket.externalCancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.widgetsCancel),
        ),
        FilledButton(
          key: const ValueKey('mtTicket.externalSend'),
          onPressed: _send,
          child: Text(l10n.mtTicketsSend),
        ),
      ],
    );
  }
}

/// The repair: its note (required), its photos and "Resolve".
class _RepairForm extends StatefulWidget {
  const _RepairForm({super.key, required this.state, required this.viewModel});

  final TicketDetailState state;
  final TicketDetailViewModel viewModel;

  @override
  State<_RepairForm> createState() => _RepairFormState();
}

class _RepairFormState extends State<_RepairForm> {
  late final _note = TextEditingController(text: widget.state.repair.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _addPhoto(MediaSource source) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await widget.viewModel.addPhoto(source);
    final message = switch (result) {
      RepairPhotoPick.cameraDenied => l10n.uploadsCameraPermissionDenied,
      RepairPhotoPick.tooLarge => l10n.uploadsTooLarge,
      RepairPhotoPick.added ||
      RepairPhotoPick.cancelled ||
      RepairPhotoPick.full => null,
    };
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _resolve() async {
    final outcome = await widget.viewModel.resolve();
    if (mounted) _report(context, outcome, widget.state.detail.ticket.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = widget.state;
    final problems = state.shownProblems;
    final noteError = problems.contains(RepairProblem.noteEmpty)
        ? l10n.mtTicketsNoteRequired
        : problems.contains(RepairProblem.noteTooLong)
        ? l10n.mtTicketsNoteTooLong(ticketNoteMaxLength)
        : null;
    Widget problem(String key, String text) => Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
      child: Text(
        text,
        key: ValueKey('mtTicket.problem.$key'),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.mtTicketsRepairHeading,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              key: const ValueKey('mtTicket.repairNote'),
              controller: _note,
              minLines: 2,
              maxLines: 5,
              maxLength: ticketNoteMaxLength,
              decoration: InputDecoration(
                labelText: l10n.mtTicketsRepairNoteLabel,
                errorText: noteError,
              ),
              onChanged: widget.viewModel.setRepairNote,
            ),
            if (state.hasRestoredPhotos)
              const RestoredPhotoNote(key: ValueKey('mtTicket.restored')),
            for (final photo in state.repair.photos)
              _PhotoTile(photo: photo, viewModel: widget.viewModel),
            if (state.repair.canAddPhoto)
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  TextButton.icon(
                    key: const ValueKey('mtTicket.takePhoto'),
                    onPressed: () => _addPhoto(MediaSource.camera).ignore(),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(l10n.uploadsTakePhoto),
                  ),
                  TextButton.icon(
                    key: const ValueKey('mtTicket.choosePhoto'),
                    onPressed: () => _addPhoto(MediaSource.gallery).ignore(),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(l10n.uploadsChooseFromGallery),
                  ),
                ],
              ),
            if (problems.contains(RepairProblem.photoWaiting))
              problem('photoWaiting', l10n.mtTicketsPhotoWaiting),
            if (problems.contains(RepairProblem.photoFailed))
              problem('photoFailed', l10n.mtTicketsPhotoFailed),
            const SizedBox(height: AppSpacing.sm),
            FilledButton.icon(
              key: const ValueKey('mtTicket.resolve'),
              icon: state.busy == TicketAction.resolve
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: Text(l10n.mtTicketsResolve),
              onPressed: state.busy == null ? () => _resolve().ignore() : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.photo, required this.viewModel});

  final UploadItem photo;
  final TicketDetailViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListTile(
      key: ValueKey('mtTicket.photo.${photo.id}'),
      contentPadding: EdgeInsetsDirectional.zero,
      leading: Icon(
        photo.isFailed ? Icons.error_outline : Icons.photo_outlined,
        semanticLabel: l10n.mtTicketsPhoto,
        color: photo.isFailed ? theme.colorScheme.error : null,
      ),
      title: Text(uploadStateLabel(l10n, photo.state)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (photo.isFailed)
            IconButton(
              key: ValueKey('mtTicket.photo.${photo.id}.retry'),
              tooltip: l10n.uploadsRetry,
              icon: const Icon(Icons.refresh),
              onPressed: () => viewModel.retryPhoto(photo.id).ignore(),
            ),
          IconButton(
            key: ValueKey('mtTicket.photo.${photo.id}.remove'),
            tooltip: l10n.uploadsRemove,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => viewModel.removePhoto(photo.id).ignore(),
          ),
        ],
      ),
    );
  }
}

/// Every move of the ticket, oldest first, with its note.
class _History extends StatelessWidget {
  const _History({required this.state});

  final TicketDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      key: const ValueKey('mtTicket.history'),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.mtTicketsHistoryHeading,
              style: theme.textTheme.titleMedium,
            ),
            for (final (index, event) in state.detail.events.indexed)
              Padding(
                key: ValueKey('mtTicket.event.$index'),
                padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.mtTicketsEvent(
                        l10n.ticketMoment(event.at),
                        l10n.ticketStatusLabel(event.toStatus),
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                    if (event.note.isNotEmpty) Text(event.note),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
