import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/load_status.dart';
import '../../../core/widgets/core_widgets.dart';
import '../../shared/cubit/search_cubit.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<SearchCubit>().loadInitial());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: const Text('Search')),
      body: BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                SearchField(
                  controller: _controller,
                  hint: 'Search products',
                  onChanged: context.read<SearchCubit>().onQueryChanged,
                  onSubmitted: context.read<SearchCubit>().search,
                  suffix: IconButton(onPressed: () {}, icon: const Icon(Icons.mic_none_rounded)),
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: _buildBody(context, state),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, SearchState state) {
    if (state.status == LoadStatus.loading && state.trending.isEmpty) {
      return ListView(
        children: const [
          LoadingSkeleton(height: 18, width: 120),
          SizedBox(height: 8),
          LoadingSkeleton(height: 44),
          SizedBox(height: 8),
          LoadingSkeleton(height: 44),
        ],
      );
    }
    if (state.status == LoadStatus.error) {
      return ErrorState(
        message: state.errorMessage ?? 'Could not search now',
        onRetry: () => context.read<SearchCubit>().loadInitial(),
      );
    }

    if (state.query.isEmpty) {
      return ListView(
        children: [
          if (state.recent.isNotEmpty) ...[
            Text('Recent searches', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: state.recent
                  .map(
                    (term) => ActionChip(
                      label: Text(term),
                      onPressed: () {
                        _controller.text = term;
                        context.read<SearchCubit>().search(term);
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Text('Trending', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          ...state.trending.map(
            (term) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.trending_up_rounded),
              title: Text(term),
              onTap: () {
                _controller.text = term;
                context.read<SearchCubit>().search(term);
              },
            ),
          ),
        ],
      );
    }

    if (state.status == LoadStatus.empty) {
      return EmptyState(
        title: 'No matches found',
        subtitle: 'Try a different keyword.',
        ctaText: 'Clear',
        onTap: () {
          _controller.clear();
          context.read<SearchCubit>().onQueryChanged('');
        },
      );
    }

    return ListView(
      children: [
        if (state.suggestions.isNotEmpty) ...[
          Text('Suggestions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          ...state.suggestions.map(
            (suggestion) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: _highlightText(suggestion, state.query, context),
              trailing: const Icon(Icons.north_west_rounded, size: 16),
              onTap: () {
                _controller.text = suggestion;
                context.read<SearchCubit>().search(suggestion);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Text('Results (${state.results.length})', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.results.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: .62,
          ),
          itemBuilder: (context, i) {
            final product = state.results[i];
            return ProductCard(
              product: product,
              onTap: () => context.push('/product/${product.id}'),
            );
          },
        ),
      ],
    );
  }

  Widget _highlightText(String source, String query, BuildContext context) {
    final lowerSource = source.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final start = lowerSource.indexOf(lowerQuery);
    if (start < 0 || query.isEmpty) return Text(source);
    final end = start + query.length;
    return RichText(
      text: TextSpan(
        style: Theme.of(context).textTheme.bodyMedium,
        children: [
          TextSpan(text: source.substring(0, start)),
          TextSpan(
            text: source.substring(start, end),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          TextSpan(text: source.substring(end)),
        ],
      ),
    );
  }
}
