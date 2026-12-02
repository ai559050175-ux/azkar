import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

class AyahSheet extends StatelessWidget {
  const AyahSheet({
    super.key,
    required this.bookmarked,
    required this.onToggleBookmark,
    required this.copyText,
  });
  final bool bookmarked;
  final VoidCallback onToggleBookmark;
  final String copyText;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(
              bookmarked ? Icons.bookmark_remove : Icons.bookmark_add,
            ),
            title: Text(bookmarked ? l.bookmarkRemove : l.bookmarkAdd),
            onTap: () {
              onToggleBookmark();
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.copy_rounded),
            title: Text(l.copyAyah),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              Navigator.pop(context);
              await Clipboard.setData(ClipboardData(text: copyText));
              messenger.showSnackBar(
                SnackBar(
                  content: Text(l.copied),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
