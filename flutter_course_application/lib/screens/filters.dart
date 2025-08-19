import 'package:flutter/material.dart';
import 'package:flutter_course_application/providers/filters_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FiltersScreen extends ConsumerWidget {
  const FiltersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFilters = ref.watch(filtersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Filters'),
      ),
      body: Column(
        children: activeFilters.entries
            .map(
              (entry) => SwitchListTile(
                key: ValueKey(entry.key),
                value: entry.value,
                onChanged: (isChecked) {
                  ref
                      .read(filtersProvider.notifier)
                      .setFilter(entry.key, isChecked);
                },
                title: Text(
                  entry.key.title,
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
                subtitle: Text(
                  entry.key.subtitle,
                  style: Theme.of(context).textTheme.labelMedium!.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
                contentPadding: const EdgeInsets.only(left: 34, right: 22),
              ),
            )
            .toList(),
      ),
    );
  }
}
