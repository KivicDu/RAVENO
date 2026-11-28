import 'package:material_ui/material_ui.dart';

import '../data/vehicle.dart';
import '../state/app_state.dart';
import '../theme/raveno_theme.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import '../widgets/vehicle_card.dart';
import 'forms.dart';
import 'shell.dart';

const _searchIcon = Padding(
  padding: EdgeInsets.only(left: Gap.xl - 2, right: Gap.m),
  child: RIcon(RIconType.search, color: RavenoColors.muted),
);

const _searchIconBox = BoxConstraints(minWidth: 56, minHeight: 22);

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final results = vehicles.where(state.filters.matches).toList();

    return ListView(
      padding: const EdgeInsets.only(top: Gap.xl, bottom: Gap.s),
      children: [
        const ScreenTitle(
          eyebrow: 'THE CURATED VAULT',
          title: 'The collection',
        ),
        const SizedBox(height: Gap.xl),
        Gutter(
          child: TextField(
            readOnly: true,
            onTap: () => openScreen(context, const SearchScreen()),
            decoration: const InputDecoration(
              hintText: 'Search marque or model',
              prefixIcon: _searchIcon,
              prefixIconConstraints: _searchIconBox,
            ),
          ),
        ),
        const SizedBox(height: Gap.m),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.gutter, 0, Gap.l, 0),
          child: Row(
            children: [
              Expanded(
                child: Text('Selected for distinction', style: RavenoText.body),
              ),
              CircleIconButton(
                icon: RIconType.sliders,
                semanticLabel: 'Filters',
                background: Colors.transparent,
                color: RavenoColors.gold,
                onPressed: () => openScreen(context, const FiltersScreen()),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.l),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: Gap.gutter),
          child: Row(
            spacing: Gap.s,
            children: [
              for (final category in categories)
                CategoryChip(
                  label: category,
                  selected: state.filters.category == category,
                  onTap: () => state.applyFilters(Filters(category: category)),
                ),
            ],
          ),
        ),
        const SizedBox(height: Gap.l),
        Gutter(
          child: Text(
            'Design preview · illustrative inventory',
            style: RavenoText.caption,
          ),
        ),
        const SizedBox(height: Gap.xl),
        for (final vehicle in results) VehicleCard(vehicle),
        if (results.isEmpty) const _NoMatch(),
      ],
    );
  }
}

class _NoMatch extends StatelessWidget {
  const _NoMatch();

  @override
  Widget build(BuildContext context) {
    return Gutter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Nothing in this selection yet.', style: RavenoText.title),
          const SizedBox(height: Gap.l),
          SecondaryButton(
            'Request Bespoke Sourcing',
            onPressed: () => openScreen(
              context,
              const EnquiryFormScreen(kind: FormKind.sourcing),
            ),
          ),
          const SizedBox(height: Gap.xl),
        ],
      ),
    );
  }
}

class FiltersScreen extends StatefulWidget {
  const FiltersScreen({super.key});

  @override
  State<FiltersScreen> createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<FiltersScreen> {
  late final Filters _initial = AppScope.read(context).filters;
  late String _category = _initial.category;
  late String? _marque = _initial.marque;
  late int? _year = _initial.year;
  late int? _maxKm = _initial.maxKm;

  void _apply() {
    final filters = Filters(
      category: _category,
      marque: _marque,
      year: _year,
      maxKm: _maxKm,
    );
    AppScope.read(context).applyFilters(filters);
    openScreen(context, ResultsScreen(filters));
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      bottom: [
        PrimaryButton('Apply Filters', onPressed: _apply),
        const SizedBox(height: Gap.m),
        Text(
          'Preview filters · illustrative inventory',
          style: RavenoText.caption,
        ),
      ],
      children: [
        const SizedBox(height: Gap.l),
        Gutter(
          child: Text('Refine the collection', style: RavenoText.headline),
        ),
        const SizedBox(height: Gap.m),
        Gutter(
          child: Text('A more personal selection.', style: RavenoText.body),
        ),
        const SizedBox(height: Gap.xxl),
        Gutter(child: Text('VEHICLE CATEGORY', style: RavenoText.eyebrow)),
        const SizedBox(height: Gap.l),
        Gutter(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - Gap.s * 2) / 3;
              return Wrap(
                spacing: Gap.s,
                runSpacing: Gap.l,
                children: [
                  for (final category in categories)
                    SizedBox(
                      width: width,
                      child: CategoryChip(
                        label: category,
                        selected: _category == category,
                        onTap: () => setState(() => _category = category),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: Gap.xxl),
        Gutter(child: Text('MARQUE', style: RavenoText.eyebrow)),
        const SizedBox(height: Gap.l),
        _Picker<String>(
          label: 'Choose a marque',
          value: _marque,
          options: {
            null: 'Any marque',
            for (final v in vehicles) v.marque: v.marque,
          },
          onChanged: (value) => setState(() => _marque = value),
        ),
        _Picker<int>(
          label: 'Model year',
          value: _year,
          options: {
            null: 'Any year',
            for (final v in vehicles) v.year: '${v.year}',
          },
          onChanged: (value) => setState(() => _year = value),
        ),
        _Picker<int>(
          label: 'Mileage',
          value: _maxKm,
          options: const {
            null: 'Any mileage',
            5000: 'Up to 5,000 km',
            20000: 'Up to 20,000 km',
          },
          onChanged: (value) => setState(() => _maxKm = value),
        ),
      ],
    );
  }
}

class _Picker<T> extends StatelessWidget {
  const _Picker({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final Map<T?, String> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.gutter, 0, Gap.gutter, Gap.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: RavenoText.caption),
          const SizedBox(height: Gap.s),
          DropdownButtonFormField<T?>(
            initialValue: value,
            isExpanded: true,
            dropdownColor: RavenoColors.elevated,
            style: RavenoText.body,
            items: [
              for (final entry in options.entries)
                DropdownMenuItem<T?>(
                  value: entry.key,
                  child: Text(entry.value),
                ),
            ],
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final matches = query.isEmpty
        ? const <Vehicle>[]
        : vehicles
              .where((v) => v.fullName.toLowerCase().contains(query))
              .toList();

    return DetailScaffold(
      children: [
        const SizedBox(height: Gap.l),
        Gutter(
          child: Text('Find the exceptional.', style: RavenoText.headline),
        ),
        const SizedBox(height: Gap.xl),
        Gutter(
          child: TextField(
            autofocus: true,
            style: RavenoText.body.copyWith(color: RavenoColors.ivory),
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              hintText: 'Search marque or model',
              prefixIcon: _searchIcon,
              prefixIconConstraints: _searchIconBox,
            ),
          ),
        ),
        const SizedBox(height: Gap.xxl),
        if (query.isEmpty) ...[
          Gutter(child: Text('SUGGESTED MARQUES', style: RavenoText.eyebrow)),
          const SizedBox(height: Gap.s),
          for (final vehicle in vehicles)
            Gutter(
              child: ChevronRow(
                title: vehicle.marque,
                onTap: () => openScreen(
                  context,
                  ResultsScreen(Filters(marque: vehicle.marque)),
                ),
              ),
            ),
        ] else ...[
          for (final vehicle in matches) VehicleCard(vehicle),
          if (matches.isEmpty)
            Gutter(
              child: Text(
                'No automobile matches this search.',
                style: RavenoText.body,
              ),
            ),
        ],
        const SizedBox(height: Gap.xxl),
        Gutter(
          child: SecondaryButton(
            'Request Bespoke Sourcing',
            onPressed: () => openScreen(
              context,
              const EnquiryFormScreen(kind: FormKind.sourcing),
            ),
          ),
        ),
        const SizedBox(height: Gap.l),
        Gutter(
          child: SecondaryButton(
            'Enquire Privately',
            onPressed: () => openScreen(
              context,
              const EnquiryFormScreen(kind: FormKind.enquiry),
            ),
          ),
        ),
        const SizedBox(height: Gap.xxl),
        Gutter(
          child: Text(
            'Prototype search · illustrative inventory only.',
            style: RavenoText.caption,
          ),
        ),
      ],
    );
  }
}

class ResultsScreen extends StatelessWidget {
  const ResultsScreen(this.filters, {super.key});

  final Filters filters;

  @override
  Widget build(BuildContext context) {
    final results = vehicles.where(filters.matches).toList();
    final summary = [
      filters.marque ?? 'All marques',
      filters.category,
    ].join(' / ');

    return DetailScaffold(
      children: [
        const SizedBox(height: Gap.l),
        Gutter(
          child: Text('A considered selection.', style: RavenoText.headline),
        ),
        const SizedBox(height: Gap.l),
        Gutter(child: Text(summary.toUpperCase(), style: RavenoText.eyebrow)),
        const SizedBox(height: Gap.xxxl),
        for (final vehicle in results) VehicleCard(vehicle),
        if (results.isEmpty) const _NoMatch(),
        Gutter(
          child: Text(
            'Illustrative result · not live inventory',
            style: RavenoText.caption,
          ),
        ),
        const SizedBox(height: Gap.xxxl),
        Gutter(
          child: SecondaryButton(
            'View All Vehicles',
            onPressed: () {
              AppScope.read(context).applyFilters(const Filters());
              goToTab(context, Tabs.collection);
            },
          ),
        ),
      ],
    );
  }
}
