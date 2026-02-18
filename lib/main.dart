import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/l10n/app_localizations.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/shared/cubit/app_cubit.dart';
import 'features/shared/cubit/cart_cubit.dart';
import 'features/shared/cubit/catalog_cubit.dart';
import 'features/shared/cubit/home_cubit.dart';
import 'features/shared/cubit/orders_cubit.dart';
import 'features/shared/cubit/search_cubit.dart';
import 'features/shared/cubit/wishlist_cubit.dart';
import 'features/shared/repositories/mock_cart_repository.dart';
import 'features/shared/repositories/mock_orders_repository.dart';
import 'features/shared/repositories/mock_product_repository.dart';

void main() {
  runApp(const ShoesMarketplaceApp());
}

class ShoesMarketplaceApp extends StatelessWidget {
  const ShoesMarketplaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => MockProductRepository()),
        RepositoryProvider(create: (_) => MockCartRepository()),
        RepositoryProvider(create: (_) => MockOrdersRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AppCubit()),
          BlocProvider(
            create: (context) => HomeCubit(context.read<MockProductRepository>())..load(),
          ),
          BlocProvider(create: (context) => CatalogCubit(context.read<MockProductRepository>())),
          BlocProvider(create: (context) => SearchCubit(context.read<MockProductRepository>())),
          BlocProvider(
            create: (context) => WishlistCubit(
              context.read<MockCartRepository>(),
              context.read<MockProductRepository>(),
            )..load(),
          ),
          BlocProvider(
            create: (context) => CartCubit(
              context.read<MockCartRepository>(),
              context.read<MockProductRepository>(),
            )..load(),
          ),
          BlocProvider(
            create: (context) => OrdersCubit(context.read<MockOrdersRepository>())..load(),
          ),
        ],
        child: BlocBuilder<AppCubit, AppState>(
          builder: (context, appState) {
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              title: 'Shoes Marketplace',
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: appState.themeMode,
              locale: appState.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: AppRouter.router,
              builder: (context, child) {
                final media = MediaQuery.of(context);
                final clampedScale = media.textScaler.clamp(
                  minScaleFactor: 0.9,
                  maxScaleFactor: 1.25,
                );
                return MediaQuery(
                  data: media.copyWith(textScaler: clampedScale),
                  child: child ?? const SizedBox.shrink(),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
