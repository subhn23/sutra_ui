import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../display.dart';
import '../inputs.dart';
import '../tokens.dart';
import '../widgets.dart';

/// A file in a [SuFileUpload].
@immutable
class SuUploadFile {
  const SuUploadFile({
    required this.id,
    required this.name,
    required this.bytes,
    this.progress,
    this.error,
  });

  final String id;
  final String name;
  final int bytes;

  /// From 0 to 1 while uploading. 1 is done and null is waiting.
  final double? progress;
  final String? error;
}

/// `1.5 MB`.
String suFormatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  var size = bytes / 1024;
  var unit = 'KB';
  for (final next in const ['MB', 'GB']) {
    if (size < 1024) break;
    size /= 1024;
    unit = next;
  }
  return '${size.toStringAsFixed(size < 10 ? 1 : 0)} $unit';
}

/// Why a file is not acceptable, or null if it is. [extensions] are lower
/// case and without the dot. This is a convenience for the person; the server
/// must check again.
String? suCheckFile(
  String name,
  int bytes, {
  Set<String> extensions = const {},
  int? maxBytes,
}) {
  final dot = name.lastIndexOf('.');
  final extension = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  if (extensions.isNotEmpty && !extensions.contains(extension)) {
    return 'Only ${extensions.join(', ')} files are accepted';
  }
  if (maxBytes != null && bytes > maxBytes) {
    return 'Larger than ${suFormatBytes(maxBytes)}';
  }
  return null;
}

/// A drop zone and the list of chosen files with their progress.
///
/// Flutter has no file dialog or operating-system drag and drop of its own, so
/// the app supplies them: open a dialog in [onBrowse], and set [dragging] from
/// a drop plugin to highlight the zone.
class SuFileUpload extends StatelessWidget {
  const SuFileUpload({
    super.key,
    required this.label,
    required this.files,
    required this.onBrowse,
    this.onRemove,
    this.onRetry,
    this.hint,
    this.dragging = false,
  });

  final String label;
  final List<SuUploadFile> files;
  final VoidCallback? onBrowse;
  final ValueChanged<SuUploadFile>? onRemove;
  final ValueChanged<SuUploadFile>? onRetry;

  /// Such as the accepted types and size limit.
  final String? hint;
  final bool dragging;

  @override
  Widget build(BuildContext context) {
    final c = SuTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: SuType.caption(c)),
        const SizedBox(height: SuSpace.s1),
        Container(
          key: const Key('su-drop-zone'),
          padding: const EdgeInsets.all(SuSpace.s5),
          decoration: BoxDecoration(
            color: dragging ? c.layerRaised : c.layer,
            border: Border.all(
              color: dragging ? c.accent : c.borderStrong,
              width: dragging ? 2 : SuTheme.styleOf(context).line,
            ),
            borderRadius: SuTheme.styleOf(context)
                .corners(SuTheme.styleOf(context).radius),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.upload, size: 24, color: c.textSubtle),
              const SizedBox(height: SuSpace.s2),
              Text(
                dragging ? 'Release to add' : 'Drop files here, or',
                textAlign: TextAlign.center,
                style: SuType.subtle(c),
              ),
              const SizedBox(height: SuSpace.s2),
              SuButton(
                label: 'Choose files',
                kind: SuButtonKind.tertiary,
                onPressed: onBrowse,
              ),
              if (hint != null)
                Padding(
                  padding: const EdgeInsets.only(top: SuSpace.s2),
                  child: Text(
                    hint!,
                    textAlign: TextAlign.center,
                    style: SuType.caption(c),
                  ),
                ),
            ],
          ),
        ),
        for (final f in files) _row(c, f),
      ],
    );
  }

  Widget _row(SuColors c, SuUploadFile f) {
    final uploading = f.error == null && f.progress != null && f.progress! < 1;
    final state =
        f.error ??
        (f.progress == null
            ? 'Waiting'
            : f.progress! >= 1
            ? 'Uploaded'
            : '${(f.progress! * 100).round()}%');
    return Container(
      key: ValueKey(f.id),
      padding: const EdgeInsets.only(left: SuSpace.s3),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SuType.body(c),
                    ),
                    Text(
                      '${suFormatBytes(f.bytes)} · $state',
                      style: SuType.caption(c).copyWith(
                        color: f.error != null ? c.negative : c.textSubtle,
                      ),
                    ),
                  ],
                ),
              ),
              if (f.error != null && onRetry != null)
                SuIconButton(
                  icon: LucideIcons.rotateCw,
                  semanticLabel: 'Retry ${f.name}',
                  onPressed: () => onRetry!(f),
                ),
              if (onRemove != null)
                SuIconButton(
                  icon: LucideIcons.x,
                  semanticLabel: 'Remove ${f.name}',
                  onPressed: () => onRemove!(f),
                ),
            ],
          ),
          if (uploading) SuProgressBar(value: f.progress),
        ],
      ),
    );
  }
}
