import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:harvestlist/nav.dart';
import 'package:harvestlist/providers/app_state_provider.dart';
import 'package:harvestlist/providers/grocery_provider.dart';
import 'package:harvestlist/theme.dart';
import 'package:provider/provider.dart';

class OnboardingQuizScreen extends StatefulWidget {
  const OnboardingQuizScreen({super.key});

  @override
  State<OnboardingQuizScreen> createState() => _OnboardingQuizScreenState();
}

class _OnboardingQuizScreenState extends State<OnboardingQuizScreen> {
  final PageController _controller = PageController();

  int _pageIndex = 0;
  int _householdSize = 4;
  late final TextEditingController _zipController;
  late final TextEditingController _spendController;
  late final Set<String> _selectedPreferences;
  final Set<String> _selectedWholesaleClubs = <String>{};
  String _goal = 'Eat Healthier';

  static const List<String> _preferenceOptions = <String>[
    'High Protein',
    'Gluten-Free',
    'Vegetarian',
    'Toddler-Friendly',
    'Quick Prep',
    'Pasta',
    'Asian',
    'Mexican',
    'Mediterranean',
    'Budget-Friendly',
    'Big-Batch Prep',
    'Dairy-Free',
    'Low-Carb',
    'One-Pot',
  ];

  @override
  void initState() {
    super.initState();
    final appState = context.read<AppStateProvider>();
    final zip = appState.zipCode;
    _zipController = TextEditingController(text: zip.isEmpty ? '34711' : zip);
    _spendController = TextEditingController(text: appState.weeklyGrocerySpendDollars.toString());
    _selectedWholesaleClubs.addAll(appState.wholesaleClubMemberships);
    final persistedPrefs = appState.dietPreferences;
    final Set<String> normalizedPrefs;
    if (persistedPrefs.contains('One-Pot / Sheet Pan')) {
      final next = {...persistedPrefs};
      next.remove('One-Pot / Sheet Pan');
      next.add('One-Pot');
      normalizedPrefs = next;
    } else {
      normalizedPrefs = {...persistedPrefs};
    }
    _selectedPreferences = normalizedPrefs.isEmpty ? {'Toddler-Friendly', 'Quick Prep'} : normalizedPrefs;
  }

  @override
  void dispose() {
    _zipController.dispose();
    _spendController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      body: SafeArea(
        child: Column(
          children: [
            _OnboardingHeader(
              title: 'Onboarding Quiz',
              subtitle: 'Tell PrepCart what you like so plans feel personal.',
              onBack: () => context.pop(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _StepIndicator(current: _pageIndex, total: 3),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _pageIndex = i),
                children: [
                  HouseholdStep(
                    householdSize: _householdSize,
                    zipController: _zipController,
                    spendController: _spendController,
                    selectedWholesaleClubs: _selectedWholesaleClubs,
                    onZipChanged: (zip) {
                      context.read<AppStateProvider>().setZipCode(zip);
                      context.read<GroceryProvider>().setZipCode(zip);
                    },
                    onSpendChanged: (value) {
                      final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
                      final dollars = int.tryParse(cleaned) ?? 0;
                      context.read<AppStateProvider>().setWeeklyGrocerySpendDollars(dollars);
                    },
                    onToggleWholesaleClub: (club) {
                      setState(() {
                        if (_selectedWholesaleClubs.contains(club)) _selectedWholesaleClubs.remove(club);
                        else _selectedWholesaleClubs.add(club);
                      });
                      context.read<AppStateProvider>().setWholesaleClubMemberships(_selectedWholesaleClubs);
                    },
                    onIncrement: () => setState(() => _householdSize = (_householdSize + 1).clamp(1, 12)),
                    onDecrement: () => setState(() => _householdSize = (_householdSize - 1).clamp(1, 12)),
                    onNext: _next,
                  ),
                  PreferencesStep(
                    options: _preferenceOptions,
                    selected: _selectedPreferences,
                    onToggle: _togglePreference,
                    onNext: _next,
                  ),
                  GoalsStep(
                    selectedGoal: _goal,
                    onSelectGoal: (v) => setState(() => _goal = v),
                    onGenerate: () => context.go(AppRoutes.mealPlanner),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _togglePreference(String pref) {
    setState(() {
      if (_selectedPreferences.contains(pref)) {
        _selectedPreferences.remove(pref);
      } else {
        _selectedPreferences.add(pref);
      }
    });
    context.read<AppStateProvider>().setDietPreferences(_selectedPreferences);
  }

  Future<void> _next() async {
    if (_pageIndex >= 2) return;
    await _controller.nextPage(duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
  }
}

class _OnboardingHeader extends StatelessWidget {
  const _OnboardingHeader({required this.title, required this.subtitle, required this.onBack});

  final String title;
  final String subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(AppRadius.xl), bottomRight: Radius.circular(AppRadius.xl)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            color: cs.onPrimaryContainer,
            tooltip: 'Back',
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: cs.onPrimaryContainer)),
                const SizedBox(height: 4),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onPrimaryContainer.withValues(alpha: 0.78))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 6,
              margin: EdgeInsets.only(right: i == total - 1 ? 0 : 8),
              decoration: BoxDecoration(
                color: i <= current ? cs.primary : cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
      ],
    );
  }
}

class HouseholdStep extends StatelessWidget {
  const HouseholdStep({required this.householdSize, required this.zipController, required this.spendController, required this.selectedWholesaleClubs, required this.onZipChanged, required this.onSpendChanged, required this.onToggleWholesaleClub, required this.onIncrement, required this.onDecrement, required this.onNext});

  final int householdSize;
  final TextEditingController zipController;
  final TextEditingController spendController;
  final Set<String> selectedWholesaleClubs;
  final ValueChanged<String> onZipChanged;
  final ValueChanged<String> onSpendChanged;
  final ValueChanged<String> onToggleWholesaleClub;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 18, offset: const Offset(0, 12))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Who are we cooking for?', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text('Set your household size so portions scale automatically.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.35)),
            const SizedBox(height: 16),
            _StepperRow(value: householdSize, onIncrement: onIncrement, onDecrement: onDecrement, caption: 'e.g., 2 Adults, 2 Children'),
            const SizedBox(height: 14),
            Text('What is your ZIP code for local store pricing?', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            TextField(
              controller: zipController,
              keyboardType: TextInputType.number,
              onChanged: onZipChanged,
              decoration: InputDecoration(
                hintText: 'e.g., 34711',
                prefixIcon: const Icon(Icons.location_on_rounded),
                filled: true,
                fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.55),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 14),
            Text('Approximate weekly grocery spend?', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            TextField(
              controller: spendController,
              keyboardType: TextInputType.number,
              onChanged: onSpendChanged,
              decoration: InputDecoration(
                hintText: 'e.g., \$150',
                prefixIcon: const Icon(Icons.attach_money_rounded),
                filled: true,
                fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.55),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 18),
            Text('Wholesale Club Memberships', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text('We\’ll include bulk club pricing in your store comparisons.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.35)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final club in const <String>['Costco', 'Sam\'s Club', 'BJ\'s Wholesale'])
                  FilterChip(
                    label: Text(club),
                    selected: selectedWholesaleClubs.contains(club),
                    onSelected: (_) => onToggleWholesaleClub(club),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    showCheckmark: false,
                    selectedColor: cs.primaryContainer,
                    side: BorderSide(color: selectedWholesaleClubs.contains(club) ? cs.primary : cs.outline.withValues(alpha: 0.35)),
                    labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: selectedWholesaleClubs.contains(club) ? cs.onPrimaryContainer : cs.onSurface),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onNext,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Next'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({required this.value, required this.onIncrement, required this.onDecrement, required this.caption});

  final int value;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Household size', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(caption, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              ],
            ),
          ),
          _MiniIconButton(icon: Icons.remove_rounded, onTap: onDecrement),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('$value', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          ),
          _MiniIconButton(icon: Icons.add_rounded, onTap: onIncrement),
        ],
      ),
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  const _MiniIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return IconButton(
      onPressed: onTap,
      icon: Icon(icon),
      iconSize: 20,
      color: cs.primary,
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
      style: IconButton.styleFrom(backgroundColor: cs.surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      tooltip: '',
    );
  }
}

class PreferencesStep extends StatelessWidget {
  const PreferencesStep({required this.options, required this.selected, required this.onToggle, required this.onNext});

  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 18, offset: const Offset(0, 12))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Any specific preferences?', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text('Pick a few so your plan feels effortless and realistic.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.35)),
            const SizedBox(height: 14),
             Wrap(
               spacing: 10,
               runSpacing: 10,
               children: [
                 for (final o in options)
                   FilterChip(
                     label: Text(o),
                     selected: selected.contains(o),
                     onSelected: (_) => onToggle(o),
                     padding: const EdgeInsets.symmetric(horizontal: 12),
                     showCheckmark: false,
                     selectedColor: cs.primaryContainer,
                     side: BorderSide(color: selected.contains(o) ? cs.primary : cs.outline.withValues(alpha: 0.35)),
                     labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: selected.contains(o) ? cs.onPrimaryContainer : cs.onSurface),
                   ),
               ],
             ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onNext,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Next'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GoalsStep extends StatelessWidget {
  const GoalsStep({required this.selectedGoal, required this.onSelectGoal, required this.onGenerate});

  final String selectedGoal;
  final ValueChanged<String> onSelectGoal;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 18, offset: const Offset(0, 12))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('What is your primary goal?', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text('We’ll optimize your plan and store split around this.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.35)),
            const SizedBox(height: 10),
            _GoalRadio(title: 'Save Money', value: 'Save Money', groupValue: selectedGoal, onChanged: onSelectGoal),
            _GoalRadio(title: 'Eat Healthier', value: 'Eat Healthier', groupValue: selectedGoal, onChanged: onSelectGoal),
            _GoalRadio(title: 'Save Time', value: 'Save Time', groupValue: selectedGoal, onChanged: onSelectGoal),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onGenerate,
                icon: const Icon(Icons.auto_awesome_rounded),
                label: const Text('Generate My First Meal Plan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalRadio extends StatelessWidget {
  const _GoalRadio({required this.title, required this.value, required this.groupValue, required this.onChanged});

  final String title;
  final String value;
  final String groupValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: cs.outline.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Radio<String>(
            value: value,
            groupValue: groupValue,
            onChanged: (v) {
              if (v == null) return;
              onChanged(v);
            },
          ),
          Expanded(child: Text(title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800))),
        ],
      ),
    );
  }
}
