import 'package:go_router/go_router.dart';

import '../../features/azkar/presentation/azkar_categories_screen.dart';
import '../../features/azkar/presentation/azkar_category_screen.dart';
import '../../features/duas/presentation/dua_category_screen.dart';
import '../../features/duas/presentation/duas_categories_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/qibla/presentation/qibla_screen.dart';
import '../../features/names/presentation/name_detail_screen.dart';
import '../../features/names/presentation/names_index_screen.dart';
import '../../features/quran/presentation/bookmarks_screen.dart';
import '../../features/ruqyah/presentation/ruqyah_categories_screen.dart';
import '../../features/ruqyah/presentation/ruqyah_category_screen.dart';
import '../../features/tasbeeh/presentation/tasbeeh_screen.dart';
import '../../features/worship/presentation/worship_screen.dart';
import '../../features/quran/presentation/quran_index_screen.dart';
import '../../features/quran/presentation/quran_reader_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(
      path: '/quran',
      builder: (c, s) => const QuranIndexScreen(),
      routes: [
        GoRoute(path: 'bookmarks', builder: (c, s) => const BookmarksScreen()),
        GoRoute(
          path: ':surah',
          builder: (c, s) => QuranReaderScreen(
            surah: int.tryParse(s.pathParameters['surah']!) ?? 0,
            initialAyah: int.tryParse(s.uri.queryParameters['ayah'] ?? ''),
          ),
        ),
      ],
    ),
    GoRoute(
      path: '/azkar',
      builder: (c, s) => const AzkarCategoriesScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (c, s) =>
              AzkarCategoryScreen(categoryId: s.pathParameters['id']!),
        ),
      ],
    ),
    GoRoute(
      path: '/duas',
      builder: (c, s) => const DuasCategoriesScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (c, s) =>
              DuaCategoryScreen(categoryId: s.pathParameters['id']!),
        ),
      ],
    ),
    GoRoute(path: '/tasbeeh', builder: (c, s) => const TasbeehScreen()),
    GoRoute(path: '/worship', builder: (c, s) => const WorshipScreen()),
    GoRoute(path: '/qibla', builder: (c, s) => const QiblaScreen()),
    GoRoute(
      path: '/ruqyah',
      builder: (c, s) => const RuqyahCategoriesScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (c, s) =>
              RuqyahCategoryScreen(categoryId: s.pathParameters['id']!),
        ),
      ],
    ),
    GoRoute(
      path: '/names',
      builder: (c, s) => const NamesIndexScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (c, s) =>
              NameDetailScreen(id: int.tryParse(s.pathParameters['id']!) ?? 0),
        ),
      ],
    ),
  ],
);
