import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/app_cubit.dart';
import '../../app/services.dart';
import '../../core/day.dart';
import '../../core/format.dart';
import '../../data/repositories/backup_repository.dart';
import '../../ui/theme.dart';
import '../../ui/widgets/parts.dart';
import 'backup_cubit.dart';

class BackupPage extends StatelessWidget {
  const BackupPage({super.key});

  /// [exportNow] runs the JSON export as soon as the screen opens, for the
  /// 14-day reminder's "Export now".
  static Route<void> route({bool exportNow = false}) => MaterialPageRoute(
    builder: (context) {
      final services = context.read<Services>();
      final app = context.read<AppCubit>();
      return BlocProvider(
        create: (_) {
          final cubit = BackupCubit(
            backups: services.backups,
            settings: services.settings,
            pickFile: _pickJson,
            onDataReplaced: () async {
              services.dataReplaced();
              await app.reload();
            },
          );
          cubit.load().then((_) {
            if (exportNow) cubit.exportJson();
          });
          return cubit;
        },
        child: const BackupPage(),
      );
    },
  );

  static Future<PickedFile?> _pickJson() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (file == null) return null;
    return (name: file.name, bytes: await file.readAsBytes());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Backup')),
    body: BlocConsumer<BackupCubit, BackupState>(
      listenWhen: (a, b) => b is BackupPreviewing && a is! BackupPreviewing,
      listener: (context, state) =>
          _showPreview(context, state as BackupPreviewing),
      builder: (context, state) {
        final info = switch (state) {
          BackupIdle(:final info) ||
          BackupWorking(:final info) ||
          BackupPreviewing(:final info) => info,
          BackupError(:final info) => info,
          BackupLoading() => null,
        };
        final busy = state is BackupWorking || state is BackupLoading;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 48),
          children: [
            if (state case BackupError(:final message))
              _Banner(text: message, error: true),
            if (state case BackupIdle(:final notice?))
              _Banner(text: notice, error: false),
            if (state case BackupWorking(:final what))
              _Banner(text: '$what…', error: false),
            if (info != null) ...[
              Section(
                title: 'Where backups go',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.location.inICloud
                          ? 'iCloud Drive › Diet & Exercise'
                          : 'On My iPhone › Diet & Exercise',
                      style: lora(18, weight: FontWeight.w600),
                    ),
                    if (!info.location.inICloud)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'iCloud Drive isn\'t available, so backups stay on this phone. Sign in to iCloud and '
                          'turn on iCloud Drive to keep them off the phone.',
                          style: lora(15, italic: true, color: Palette.rust),
                        ),
                      ),
                    const SizedBox(height: 10),
                    _Line(label: 'Last export', value: _when(info.lastManual)),
                    _Line(
                      label: 'Last automatic backup',
                      value: _when(info.lastAuto),
                    ),
                    if (info.autoError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'The last automatic backup failed: ${info.autoError}',
                          style: lora(15, color: Palette.rust),
                        ),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      'An automatic backup is written on launch when anything changed; the newest '
                      '${context.read<Services>().backups.autoBackupsKept} are kept.',
                      style: lora(14, italic: true, color: Palette.muted),
                    ),
                  ],
                ),
              ),
              Section(
                title: 'Export',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: tapSize,
                      child: FilledButton(
                        onPressed: busy
                            ? null
                            : context.read<BackupCubit>().exportJson,
                        child: const Text('Export backup (JSON)'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: tapSize,
                      child: OutlinedButton(
                        onPressed: busy
                            ? null
                            : context.read<BackupCubit>().exportEverything,
                        child: const Text('Export everything (JSON + photos)'),
                      ),
                    ),
                  ],
                ),
              ),
              Section(
                title: 'Import',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: tapSize,
                      child: OutlinedButton(
                        onPressed: busy
                            ? null
                            : context.read<BackupCubit>().pickAndPreview,
                        child: const Text('Choose a file in Files…'),
                      ),
                    ),
                    if (info.canUndo) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        height: tapSize,
                        child: TextButton(
                          onPressed: busy ? null : () => _confirmUndo(context),
                          child: const Text('Undo the last import'),
                        ),
                      ),
                    ],
                    if (info.files.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        'Or restore one of these',
                        style: lora(15, color: Palette.muted),
                      ),
                      for (final f in info.files.take(20))
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          minTileHeight: tapSize,
                          title: Text(
                            '${f.kind} · ${_when(f.modified)}',
                            style: lora(17),
                          ),
                          subtitle: Text(
                            f.label,
                            style: lora(13, color: Palette.muted),
                          ),
                          onTap: busy
                              ? null
                              : () => context.read<BackupCubit>().previewFile(
                                  f.file,
                                ),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    ),
  );

  static String _when(DateTime? t) {
    if (t == null) return 'never';
    final l = t.toLocal();
    return '${shortDate(Day.of(l))}, ${clockTime(l.hour * 60 + l.minute)}';
  }

  Future<void> _showPreview(
    BuildContext context,
    BackupPreviewing state,
  ) async {
    final cubit = context.read<BackupCubit>();
    final mode = await showModalBottomSheet<ImportMode>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _PreviewSheet(state: state),
    );
    if (!context.mounted) return;
    if (mode == null) {
      cubit.cancelPreview();
      return;
    }
    if (mode == ImportMode.replace) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Replace everything?'),
          content: const Text(
            'Every record on this phone is deleted and replaced with the file\'s. '
            'A snapshot is saved first, so “Undo the last import” can put it back.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Replace'),
            ),
          ],
        ),
      );
      if (ok != true) {
        cubit.cancelPreview();
        return;
      }
    }
    await cubit.import(mode);
  }

  Future<void> _confirmUndo(BuildContext context) async {
    final cubit = context.read<BackupCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Undo the last import?'),
        content: const Text(
          'The data goes back to the snapshot taken just before it. Anything logged since is lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Undo'),
          ),
        ],
      ),
    );
    if (ok == true) await cubit.undoLastImport();
  }
}

class _PreviewSheet extends StatelessWidget {
  const _PreviewSheet({required this.state});

  final BackupPreviewing state;

  @override
  Widget build(BuildContext context) {
    final preview = state.preview;
    final counts = preview.data.counts;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(state.fileName.toUpperCase(), style: kicker),
            const SizedBox(height: 6),
            Text(preview.summary, style: lora(20, weight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(
              [
                for (final e in counts.entries)
                  if (e.value > 0) '${e.key} ${thousands(e.value)}',
              ].join(' · '),
              style: lora(14, color: Palette.muted),
            ),
            if (preview.exportedAt != null)
              Text(
                'Exported ${shortDate(Day.of(preview.exportedAt!.toLocal()))}'
                '${preview.appVersion == null ? '' : ' by version ${preview.appVersion}'}',
                style: lora(14, color: Palette.muted),
              ),
            const SizedBox(height: 18),
            SizedBox(
              height: tapSize,
              child: FilledButton(
                onPressed: () => Navigator.pop(context, ImportMode.merge),
                child: const Text('Merge: the newer copy of each record wins'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: tapSize,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, ImportMode.replace),
                child: const Text('Replace everything on this phone'),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.error});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: error ? Palette.rust.withValues(alpha: 0.12) : Palette.paperDeep,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: error ? Palette.rust : Palette.rule),
    ),
    child: Text(
      text,
      style: lora(16, color: error ? Palette.rust : Palette.ink),
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: lora(16, color: Palette.muted)),
        ),
        Text(value, style: lora(16, features: tabular)),
      ],
    ),
  );
}
