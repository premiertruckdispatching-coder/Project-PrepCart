import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../nav.dart';
import '../providers/app_state_provider.dart';
import '../screens/favorite_swap_sheet.dart';
import '../screens/recipe_detail_screen.dart';
import '../theme.dart';
import 'package:harvestlist/models/recipe_ingredient.dart';
import 'package:harvestlist/widgets/location_zip_badge.dart';

class WeeklyMealPlannerScreen extends StatefulWidget {
  const WeeklyMealPlannerScreen({super.key});

  @override
  State<WeeklyMealPlannerScreen> createState() => _WeeklyMealPlannerScreenState();
}

class _WeeklyMealPlannerScreenState extends State<WeeklyMealPlannerScreen> with TickerProviderStateMixin {
  static const List<String> _days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  final Set<String> _selectedPreferences = {'High Protein'};
  int _selectedDayIndex = DateTime.now().weekday % 7;
  final Map<String, Map<MealSlot, MealEntry>> _mealOverridesByDay = {};
  bool _isGeneratingPlan = false;

  @override
  void initState() {
    super.initState();
    _selectedDayIndex = _selectedDayIndex.clamp(0, 6);
  }

  @override
  Widget build(BuildContext context) {
    final dayKey = _days[_selectedDayIndex];
    final appState = context.watch<AppStateProvider>();
    final mealPlanJson = appState.currentMealPlan;
    final prefs = appState.dietPreferences;

    final baseMeals = _dayMealsFromMealPlan(mealPlanJson, dayKey) ?? (_buildSamplePlan(preferences: prefs)[dayKey] ?? DayMeals.empty());
    final overrides = _mealOverridesByDay[dayKey];
    final meals = overrides == null
        ? baseMeals
        : DayMeals(
            breakfast: overrides[MealSlot.breakfast] ?? baseMeals.breakfast,
            lunch: overrides[MealSlot.lunch] ?? baseMeals.lunch,
            dinner: overrides[MealSlot.dinner] ?? baseMeals.dinner,
          );
    final ingredientCount = _uniqueIngredientCount(meals);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: MealPlannerHeader(
                isGenerating: _isGeneratingPlan,
                onGenerateNewPlan: _onGenerateNewPlan,
              ),
            ),
            SliverToBoxAdapter(child: const SizedBox(height: AppSpacing.md)),
            SliverToBoxAdapter(
              child: PreferenceChipsBar(
                selected: _selectedPreferences,
                onChanged: (chip, isSelected) => setState(() {
                  if (isSelected) {
                    _selectedPreferences.add(chip);
                  } else {
                    _selectedPreferences.remove(chip);
                  }
                }),
              ),
            ),
            SliverToBoxAdapter(child: const SizedBox(height: AppSpacing.md)),
            SliverToBoxAdapter(
              child: DaySelectorBar(
                days: _days,
                selectedIndex: _selectedDayIndex,
                onSelected: (index) => setState(() => _selectedDayIndex = index),
              ),
            ),
            SliverToBoxAdapter(child: const SizedBox(height: AppSpacing.md)),
            SliverPadding(
              padding: AppSpacing.horizontalMd,
              sliver: SliverToBoxAdapter(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: DailyMealsView(
                    key: ValueKey('day-$dayKey-${mealPlanJson.hashCode}'),
                    meals: meals,
                    onRegenerateMeal: _onRegenerateMeal,
                    onSwapMeal: _onSwapMeal,
                    onOpenMeal: _openMealDetail,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(child: const SizedBox(height: AppSpacing.lg)),
            SliverPadding(
              padding: AppSpacing.horizontalMd,
              sliver: SliverToBoxAdapter(
                child: TrySomethingNewSection(
                  meal: _buildAdventureMealEntry(dayKey: dayKey),
                  onOpenMeal: _openMealDetail,
                ),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: 120 + MediaQuery.of(context).padding.bottom.toDouble())),
          ],
        ),
      ),
      bottomNavigationBar: BottomStickyActionBar(
        totalIngredients: ingredientCount,
        onAddAllToGrocery: _onAddAllToGrocery,
        onViewFullList: _onViewFullList,
      ),
    );
  }

  void _openMealDetail(MealEntry meal) {
    final ingredients = meal.ingredients
        .map((raw) => RecipeIngredient(rawText: raw, cleanedName: AppStateProvider.normalizeIngredientName(raw)))
        .toList();

    final args = RecipeDetailArgs(
      title: meal.title,
      imageUrl: meal.imageUrl,
      ingredients: ingredients,
      recipeSteps: meal.recipeSteps,
    );
    context.push(AppRoutes.recipeDetail, extra: args);
  }

  int _uniqueIngredientCount(DayMeals meals) {
    final set = <String>{};
    for (final meal in meals.all) {
      for (final ingredient in meal.ingredients) {
        final normalized = ingredient.trim();
        if (normalized.isNotEmpty) set.add(normalized);
      }
    }
    return set.length;
  }

  Future<void> _onGenerateNewPlan() async {
    if (_isGeneratingPlan) return;
    debugPrint('Generate new weekly meal plan pressed (local hardcoded plan). Selected prefs: $_selectedPreferences');

    setState(() => _isGeneratingPlan = true);

    try {
      final planArray = _buildHardcodedWeekPlanArray();
      final Map<String, dynamic> mealPlanJson = {'days': planArray};

      if (!mounted) return;

      // Overwrite the old meal plan completely.
      context.read<AppStateProvider>().setCurrentMealPlan(mealPlanJson);

      // Force an immediate rebuild so the meal list refreshes right away.
      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal plan updated!'), behavior: SnackBarBehavior.floating),
      );
    } catch (e) {
      debugPrint('Failed to generate local meal plan: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update meal plan: $e'), behavior: SnackBarBehavior.floating),
      );
    } finally {
      if (mounted) setState(() => _isGeneratingPlan = false);
    }
  }

  void _onRegenerateMeal(MealSlot slot) {
    debugPrint('Regenerate meal pressed for ${slot.label} on ${_days[_selectedDayIndex]}.');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Regenerating ${slot.label}... (UI demo)'), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _onSwapMeal(MealSlot slot) async {
    final dayKey = _days[_selectedDayIndex];

    final favorites = _mockFavoriteRecipes();
    final selected = await FavoriteSwapSheet.show(context, mealSlotLabel: slot.label, favorites: favorites);
    if (selected == null || !mounted) return;

    final newMeal = MealEntry(
      id: 'fav-${dayKey}-${slot.name}-${selected.title.hashCode}',
      slot: slot,
      title: selected.title,
      timeTag: selected.prepTime,
      macroTag: selected.macros,
      imageUrl: selected.imageUrl,
      ingredients: selected.ingredients,
      recipeSteps: selected.recipeSteps,
    );

    setState(() {
      final map = _mealOverridesByDay.putIfAbsent(dayKey, () => {});
      map[slot] = newMeal;
    });
  }

  List<FavoriteRecipeOption> _mockFavoriteRecipes() => const [
        FavoriteRecipeOption(
          title: 'Chicken Caesar Salad (Quick Prep, Big Flavor)',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?caesar,salad,chicken',
          prepTime: '18 min',
          macros: '440 kcal • 38g protein',
          ingredients: ['2 cups romaine', '5 oz cooked chicken', '2 tbsp Caesar dressing', '1 tbsp parmesan', '1/3 cup croutons'],
          recipeSteps: [
            'Chop romaine into bite-size pieces and pat dry; dry lettuce helps the dressing cling instead of pooling.',
            'Toss romaine with dressing first, then add chicken and parmesan; fold gently to keep lettuce crisp.',
            'Top with croutons right before eating; for meal prep, keep dressing/croutons separate until serving.',
          ],
        ),
        FavoriteRecipeOption(
          title: 'Spicy Thai Peanut Zucchini Noodles',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?thai,noodles,spicy',
          prepTime: '22 min',
          macros: '490 kcal • 24g protein',
          ingredients: ['3 medium zucchini (spiralized)', '2 tbsp peanut butter', '1 tbsp soy sauce', '1 tsp sesame oil', '1/2 lime + chili flakes'],
          recipeSteps: [
            'Spiralize the zucchini and pat dry with paper towels; reducing surface moisture helps the noodles stay springy instead of watery.',
            'Whisk peanut butter, soy sauce, a splash of hot water, sesame oil, lime juice, and chili flakes until glossy and pourable; adjust heat to taste.',
            'Heat a nonstick skillet over medium-high, add zucchini noodles, and toss for 90–120 seconds[?25l—just until warmed (don\'t overcook).',
            'Remove from heat, immediately toss with the peanut sauce, and finish with extra lime zest and crushed peanuts if you have them.',
          ],
        ),
        FavoriteRecipeOption(
          title: 'Sheet-Pan Lemon Herb Chicken with Rice & Broccoli',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?roast,chicken,broccoli',
          prepTime: '25 min',
          macros: '610 kcal • 48g protein',
          ingredients: ['1 lb chicken thighs', '1 cup cooked rice', '2 cups broccoli florets', '1 lemon (zest + juice)', '1 tbsp olive oil'],
          recipeSteps: [
            'Preheat oven to 425°F (220°C). Toss chicken with lemon zest/juice, olive oil, garlic, salt, pepper, and dried herbs; rest 5 minutes to absorb flavor.',
            'Spread broccoli on a sheet pan, season lightly, then nestle chicken pieces among the florets so heat circulates evenly.',
            'Roast 18–22 minutes until chicken hits 165°F; serve over rice and spoon pan juices on top for extra flavor.',
            'Optional: broil 1 minute at the end to crisp edges for extra texture.',
          ],
        ),
        FavoriteRecipeOption(
          title: 'Teriyaki Chicken Stir-Fry (Family Size Meal Prep)',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?stirfry,chicken',
          prepTime: '25 min',
          macros: '4 servings • 540 kcal',
          ingredients: ['1 lb chicken breast', '4 cups frozen stir-fry veg', '1/4 cup teriyaki sauce', '2 cups cooked rice', '1 tsp sesame oil'],
          recipeSteps: [
            'Slice chicken into even strips; sauté in a hot pan until lightly browned for better texture.',
            'Add vegetables and cook until crisp-tender; stir in teriyaki sauce and sesame oil at the end so it coats without burning.',
            'Serve over rice and portion into containers; cool completely before sealing to avoid condensation.',
          ],
        ),
        FavoriteRecipeOption(
          title: 'Overnight Oats: Peanut Butter Banana Protein',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?overnight,oats',
          prepTime: '5 min',
          macros: '510 kcal • 28g protein',
          ingredients: ['1/2 cup rolled oats', '3/4 cup milk', '1 tbsp peanut butter', '1 banana (sliced)', '1/2 scoop protein powder'],
          recipeSteps: [
            'In a jar, whisk milk and protein powder until smooth; stir in oats and peanut butter until fully combined.',
            'Top with banana slices; press them lightly into the oats so they don’t brown as quickly.',
            'Seal and refrigerate overnight; stir in the morning and add a splash of milk if you prefer a looser texture.',
          ],
        ),
      ];

  void _onAddAllToGrocery() {
    final appState = context.read<AppStateProvider>();
    final mealPlanJson = appState.currentMealPlan;

    // Aggregate ingredients across the full week (Sun -> Sat), including any per-day overrides.
    final allIngredients = <String>[];
    for (final dayKey in _days) {
      final baseMeals = _dayMealsFromMealPlan(mealPlanJson, dayKey) ?? (_buildSamplePlan()[dayKey] ?? DayMeals.empty());
      final overrides = _mealOverridesByDay[dayKey];
      final meals = overrides == null
          ? baseMeals
          : DayMeals(
              breakfast: overrides[MealSlot.breakfast] ?? baseMeals.breakfast,
              lunch: overrides[MealSlot.lunch] ?? baseMeals.lunch,
              dinner: overrides[MealSlot.dinner] ?? baseMeals.dinner,
            );

      for (final meal in meals.all) {
        allIngredients.addAll(meal.ingredients);
      }
    }

    if (allIngredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No ingredients found in the current meal plan.'), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    final beforeCount = appState.groceryList.length;

    final recipeIngredients = allIngredients
        .map((raw) => RecipeIngredient(rawText: raw, cleanedName: AppStateProvider.normalizeIngredientName(raw)))
        .where((e) => e.cleanedName.trim().isNotEmpty)
        .toList();

    appState.addManyToGroceryListCleanedDedup(recipeIngredients.map((e) => e.cleanedName));
    final afterCount = appState.groceryList.length;
    final added = (afterCount - beforeCount).clamp(0, 99999);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(added == 0 ? 'No new ingredients to add (already in your list).' : 'Added $added ingredients to your PrepCart!'), behavior: SnackBarBehavior.floating),
    );

    context.go(AppRoutes.groceries);
  }

  List<String> _extractIngredientStrings(Object? node) {
    final out = <String>[];

    void walk(Object? value) {
      if (value == null) return;

      if (value is Map) {
        for (final entry in value.entries) {
          final key = entry.key;
          final v = entry.value;
          if (key is String && key.toLowerCase() == 'ingredients' && v is List) {
            for (final i in v) {
              if (i is String) {
                final trimmed = i.trim();
                if (trimmed.isNotEmpty) out.add(trimmed);
              } else if (i != null) {
                final s = i.toString().trim();
                if (s.isNotEmpty) out.add(s);
              }
            }
          } else {
            walk(v);
          }
        }
        return;
      }

      if (value is List) {
        for (final e in value) {
          walk(e);
        }
      }
    }

    walk(node);

    final seen = <String>{};
    return out.where((e) => seen.add(e)).toList();
  }

  void _onViewFullList() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Full ingredient list view isn\'t wired yet (UI ready).'), behavior: SnackBarBehavior.floating),
    );
  }

  MealEntry _buildAdventureMealEntry({required String dayKey}) {
    // Keep the ID stable per day so expansion state feels consistent.
    const imageUrl = 'https://source.unsplash.com/featured/800x600/?thai,noodles,spicy';
    final seed = 4200 + _selectedDayIndex;
    return MealEntry(
      id: 'adventure-$dayKey-$seed',
      slot: MealSlot.dinner,
      title: 'Spicy Thai Peanut Zucchini Noodles',
      timeTag: '22 min',
      macroTag: '490 kcal • 24g protein',
      imageUrl: imageUrl,
      ingredients: const [
        '3 medium zucchini (spiralized)',
        '2 tbsp peanut butter',
        '1 tbsp soy sauce',
        '1 tsp sesame oil',
        '1/2 lime + chili flakes',
      ],
      recipeSteps: const [
        'Spiralize the zucchini and pat dry with paper towels; reducing surface moisture helps the noodles stay springy instead of watery.',
        'Whisk peanut butter, soy sauce, a splash of hot water, sesame oil, lime juice, and chili flakes until glossy and pourable; adjust heat to taste.',
        'Heat a nonstick skillet over medium-high, add zucchini noodles, and toss for 90–120 seconds—just until warmed (don\'t overcook).',
        'Remove from heat, immediately toss with the peanut sauce, and finish with extra lime zest and crushed peanuts if you have them.',
      ],
    );
  }

  DayMeals? _dayMealsFromMealPlan(Map<String, dynamic> plan, String dayKey) {
    if (plan.isEmpty) return null;

    // Common shapes supported:
    // 1) { days: { Mon: { breakfast: {...}, lunch: {...}, dinner: {...} } } }
    // 2) { Mon: { breakfast: {...} ... } }
    // 3) { meal_plan: { Mon: {...} } }
    // 4) { plan: { ... } }
    // 5) { days: [ { day: 'Mon', breakfast: {...}, lunch: {...}, dinner: {...} }, ... ] }  (array-of-days)
    final dynamic root = plan['days'] ?? plan['meal_plan'] ?? plan['mealPlan'] ?? plan['plan'] ?? plan;

    Map<String, dynamic>? dayMap;

    if (root is Map) {
      final dynamic direct = root[dayKey] ?? root[dayKey.toLowerCase()] ?? root[dayKey.toUpperCase()];
      if (direct is Map) dayMap = Map<String, dynamic>.from(direct);
    } else if (root is List) {
      for (final d in root) {
        if (d is Map) {
          final m = Map<String, dynamic>.from(d);
          final label = (m['day'] ?? m['dow'] ?? m['weekday'] ?? m['name'] ?? '').toString();
          if (label.toLowerCase() == dayKey.toLowerCase()) {
            dayMap = m;
            break;
          }
        }
      }
    }

    if (dayMap == null) {
      // Some webhooks might return { meals: [...] } without days; treat as a single-day plan.
      final dynamic maybeMeals = plan['meals'];
      if (maybeMeals is List) dayMap = <String, dynamic>{'meals': maybeMeals};
    }

    if (dayMap == null) return null;

    return DayMeals(
      breakfast: _mealEntryFromDay(dayMap, MealSlot.breakfast, fallbackSeed: 900 + _selectedDayIndex * 10 + 1),
      lunch: _mealEntryFromDay(dayMap, MealSlot.lunch, fallbackSeed: 900 + _selectedDayIndex * 10 + 2),
      dinner: _mealEntryFromDay(dayMap, MealSlot.dinner, fallbackSeed: 900 + _selectedDayIndex * 10 + 3),
    );
  }

  MealEntry _mealEntryFromDay(Map<String, dynamic> dayMap, MealSlot slot, {required int fallbackSeed}) {
    final dynamic byKey = dayMap[slot.name] ?? dayMap[slot.label.toLowerCase()];
    if (byKey is Map) return MealEntry.fromJson(Map<String, dynamic>.from(byKey), slot: slot, seed: fallbackSeed);

    final dynamic mealsList = dayMap['meals'];
    if (mealsList is List) {
      for (final m in mealsList) {
        if (m is Map) {
          final type = (m['slot'] ?? m['meal_type'] ?? m['mealType'] ?? '').toString().toLowerCase();
          if (type == slot.name || type == slot.label.toLowerCase()) {
            return MealEntry.fromJson(Map<String, dynamic>.from(m), slot: slot, seed: fallbackSeed);
          }
        }
      }
    }

    return MealEntry.empty(slot, seed: fallbackSeed);
  }

  List<Map<String, dynamic>> _buildHardcodedWeekPlanArray() {
    Map<String, dynamic> meal({required String title, required String imageUrl, required String prepTime, required String macros, required List<String> ingredients, required List<String> recipeSteps}) => {
          'title': title,
          'imageUrl': imageUrl,
          'prepTime': prepTime,
          'macros': macros,
          'ingredients': ingredients,
          'recipeSteps': recipeSteps,
        };

    // Note: Use stable, working image URLs (Unsplash source endpoints).
    return [
      {
        'day': 'Mon',
        'breakfast': meal(
          title: 'High-Protein Greek Yogurt Parfait with Berries & Crunch',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?yogurt,parfait',
          prepTime: '10 min',
          macros: '420 kcal • 38g protein',
          ingredients: ['2 cups plain Greek yogurt', '1 cup mixed berries', '1/3 cup granola', '1 tbsp chia seeds', '1 tsp honey'],
          recipeSteps: [
            'In a bowl, whisk Greek yogurt with a pinch of salt (optional) to make it extra creamy; set out two jars or meal-prep containers.',
            'Layer yogurt, berries, and granola in alternating layers so the granola stays crisp on top until eating.',
            'Sprinkle chia seeds over the top, drizzle with honey, then seal and refrigerate up to 3 days (add granola right before eating for maximum crunch).',
          ],
        ),
        'lunch': meal(
          title: 'Turkey Avocado Power Wrap (Meal-Prep Friendly)',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?wrap,turkey',
          prepTime: '15 min',
          macros: '520 kcal • 42g protein',
          ingredients: ['1 large whole-wheat tortilla', '5 oz sliced turkey breast', '1/2 avocado (sliced)', '1 cup baby spinach', '1 tbsp mustard'],
          recipeSteps: [
            'Warm the tortilla for 10–15 seconds so it becomes flexible; spread mustard in a thin, even layer as a moisture barrier.',
            'Layer spinach, turkey, and avocado down the center; keep fillings tight to prevent cracking during rolling.',
            'Roll into a snug wrap (tucking sides as you go), slice diagonally, and store wrapped in parchment for up to 2 days.',
          ],
        ),
        'dinner': meal(
          title: 'Sheet-Pan Lemon Herb Chicken with Rice & Broccoli',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?roast,chicken,broccoli',
          prepTime: '25 min',
          macros: '610 kcal • 48g protein',
          ingredients: ['1 lb chicken thighs', '1 cup cooked rice', '2 cups broccoli florets', '1 lemon (zest + juice)', '1 tbsp olive oil'],
          recipeSteps: [
            'Preheat oven to 425°F (220°C). Toss chicken with lemon zest/juice, olive oil, garlic, salt, pepper, and dried herbs; rest 5 minutes to absorb flavor.',
            'Spread broccoli on a sheet pan, season lightly, then nestle chicken pieces among the florets so heat circulates evenly.',
            'Roast 18–22 minutes until chicken hits 165°F; serve over rice and spoon pan juices on top for extra flavor.',
          ],
        ),
      },
      {
        'day': 'Tue',
        'breakfast': meal(
          title: 'Veggie Egg Muffins (Make-Ahead) with Feta',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?egg,muffin,frittata',
          prepTime: '20 min',
          macros: '320 kcal • 26g protein',
          ingredients: ['6 eggs', '1/2 cup bell pepper (diced)', '1 cup spinach', '1/4 cup feta', 'salt + pepper'],
          recipeSteps: [
            'Heat oven to 375°F (190°C). Whisk eggs with salt/pepper until frothy; fold in spinach and bell pepper so veggies distribute evenly.',
            'Grease a muffin tin well, pour egg mixture 3/4 full, and top each cup with a pinch of feta.',
            'Bake 14–16 minutes until set; cool before storing (reheat 30–45 seconds in microwave).',
          ],
        ),
        'lunch': meal(
          title: 'Tuna Crunch Bowl with Brown Rice & Cucumber',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?tuna,rice,bowl',
          prepTime: '12 min',
          macros: '480 kcal • 40g protein',
          ingredients: ['1 pouch tuna', '1 cup cooked brown rice', '1/2 cucumber (sliced)', '1 tbsp soy sauce', '1 tsp sesame seeds'],
          recipeSteps: [
            'Fluff warm rice into a bowl; add tuna on top and break it up with a fork for even bites.',
            'Arrange cucumber slices around the edge; drizzle soy sauce lightly and toss just once to avoid soggy cucumber.',
            'Finish with sesame seeds and optional sriracha; pack cucumbers separately for meal prep.',
          ],
        ),
        'dinner': meal(
          title: 'One-Pot Beef & Bean Chili (Weeknight Meal Prep)',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?chili,stew',
          prepTime: '30 min',
          macros: '650 kcal • 45g protein',
          ingredients: ['1 lb lean ground beef', '1 can kidney beans', '1 can crushed tomatoes', '1 onion (diced)', 'chili powder + cumin'],
          recipeSteps: [
            'Brown beef in a pot over medium-high heat, breaking it into small crumbles; drain excess fat if needed.',
            'Add onion and cook 3–4 minutes until translucent, then stir in spices to bloom for 30 seconds.',
            'Pour in tomatoes and beans; simmer 15 minutes until thick, then adjust salt/acid (a squeeze of lime brightens it).',
          ],
        ),
      },
      {
        'day': 'Wed',
        'breakfast': meal(
          title: 'Overnight Oats: Peanut Butter Banana Protein',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?overnight,oats',
          prepTime: '5 min',
          macros: '510 kcal • 28g protein',
          ingredients: ['1/2 cup rolled oats', '3/4 cup milk', '1 tbsp peanut butter', '1 banana (sliced)', '1/2 scoop protein powder'],
          recipeSteps: [
            'In a jar, whisk milk and protein powder until smooth; stir in oats and peanut butter until fully combined.',
            'Top with banana slices; press them lightly into the oats so they don’t brown as quickly.',
            'Seal and refrigerate overnight; stir in the morning and add a splash of milk if you prefer a looser texture.',
          ],
        ),
        'lunch': meal(
          title: 'Chicken Caesar Salad (Quick Prep, Big Flavor)',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?caesar,salad,chicken',
          prepTime: '18 min',
          macros: '440 kcal • 38g protein',
          ingredients: ['2 cups romaine', '5 oz cooked chicken', '2 tbsp Caesar dressing', '1 tbsp parmesan', '1/3 cup croutons'],
          recipeSteps: [
            'Chop romaine into bite-size pieces and pat dry; dry lettuce helps the dressing cling instead of pooling.',
            'Toss romaine with dressing first, then add chicken and parmesan; fold gently to keep lettuce crisp.',
            'Top with croutons right before eating; for meal prep, keep dressing/croutons separate until serving.',
          ],
        ),
        'dinner': meal(
          title: 'Salmon & Sweet Potato Tray Bake with Dill',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?salmon,sweetpotato',
          prepTime: '28 min',
          macros: '590 kcal • 41g protein',
          ingredients: ['2 salmon fillets', '1 large sweet potato (cubed)', '1 bunch asparagus', '1 lemon', 'fresh dill'],
          recipeSteps: [
            'Roast sweet potato cubes first at 425°F for 12 minutes with olive oil, salt, and pepper so they finish at the same time as salmon.',
            'Add salmon and asparagus to the tray; season with lemon zest/juice and dill, keeping asparagus in a single layer.',
            'Roast 10–12 minutes until salmon flakes easily; let rest 2 minutes, then spoon tray juices over the fish.',
          ],
        ),
      },
      {
        'day': 'Thu',
        'breakfast': meal(
          title: 'Cottage Cheese Bowl with Pineapple & Cinnamon',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?cottage,cheese,fruit',
          prepTime: '6 min',
          macros: '360 kcal • 30g protein',
          ingredients: ['1.5 cups cottage cheese', '1/2 cup pineapple', '1 tbsp walnuts', 'cinnamon', '1 tsp maple syrup'],
          recipeSteps: [
            'Spoon cottage cheese into a bowl and stir briefly to loosen; add a drizzle of maple syrup for balance.',
            'Top with pineapple and walnuts; sprinkle cinnamon evenly so every bite has flavor.',
            'For meal prep, store walnuts separately to keep them crunchy until serving.',
          ],
        ),
        'lunch': meal(
          title: 'Teriyaki Chicken Stir-Fry (Family Size Meal Prep)',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?stirfry,chicken',
          prepTime: '25 min',
          macros: '4 servings • 540 kcal',
          ingredients: ['1 lb chicken breast', '4 cups frozen stir-fry veg', '1/4 cup teriyaki sauce', '2 cups cooked rice', '1 tsp sesame oil'],
          recipeSteps: [
            'Slice chicken into even strips; sauté in a hot pan until lightly browned for better texture.',
            'Add vegetables and cook until crisp-tender; stir in teriyaki sauce and sesame oil at the end so it coats without burning.',
            'Serve over rice and portion into containers; cool completely before sealing to avoid condensation.',
          ],
        ),
        'dinner': meal(
          title: 'Garlic Shrimp Zoodle Skillet with Lemon Butter',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?shrimp,zoodles',
          prepTime: '20 min',
          macros: '390 kcal • 36g protein',
          ingredients: ['1 lb shrimp', '3 cups zucchini noodles', '3 cloves garlic', '1 tbsp butter', '1/2 lemon'],
          recipeSteps: [
            'Pat shrimp dry and season with salt/pepper; sear 1–2 minutes per side until just pink (don’t overcook).',
            'Add butter and garlic, sauté 30 seconds, then toss in zoodles and cook 1–2 minutes until warmed but still firm.',
            'Finish with lemon juice and a pinch of chili flakes; serve immediately to prevent watery zoodles.',
          ],
        ),
      },
      {
        'day': 'Fri',
        'breakfast': meal(
          title: 'Berry Spinach Protein Smoothie (Thick & Creamy)',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?smoothie,berry',
          prepTime: '7 min',
          macros: '450 kcal • 35g protein',
          ingredients: ['1 scoop protein powder', '1 cup spinach', '1 cup frozen berries', '1 cup milk', '1 tbsp peanut butter'],
          recipeSteps: [
            'Add liquids first (milk), then spinach, then frozen berries; this order helps the blender vortex pull everything down smoothly.',
            'Blend 45–60 seconds until fully smooth; add ice only if you want it thicker (frozen berries already chill it).',
            'Taste and adjust sweetness with a small drizzle of honey; pour into a shaker bottle for grab-and-go.',
          ],
        ),
        'lunch': meal(
          title: 'Chickpea Pita with Lemon Yogurt Sauce (Budget Friendly)',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?pita,chickpea',
          prepTime: '14 min',
          macros: '480 kcal • 22g protein',
          ingredients: ['1 cup chickpeas', '1 pita', '1/3 cup Greek yogurt', '1/2 cucumber', '1/2 lemon'],
          recipeSteps: [
            'Mash chickpeas lightly with a fork (leave some whole for texture) and season with salt, pepper, and a pinch of cumin.',
            'Stir yogurt with lemon juice/zest to make a quick sauce; slice cucumber thin for crunch.',
            'Stuff pita with chickpeas and cucumber, drizzle sauce, and wrap tightly in foil for an easy packed lunch.',
          ],
        ),
        'dinner': meal(
          title: 'BBQ Chicken with Tangy Slaw (Air Fryer or Oven)',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?bbq,chicken,slaw',
          prepTime: '22 min',
          macros: '560 kcal • 46g protein',
          ingredients: ['2 chicken breasts', '1/4 cup BBQ sauce', '2 cups slaw mix', '1 tbsp apple cider vinegar', '1 tsp olive oil'],
          recipeSteps: [
            'Coat chicken lightly with oil, season, then cook in air fryer at 380°F for ~10–12 minutes (flip halfway) until 165°F internal.',
            'Brush BBQ sauce on during the last 2 minutes so it caramelizes without burning; rest chicken 3 minutes before slicing.',
            'Toss slaw with vinegar, salt, and pepper; serve chicken over slaw so it stays crisp.',
          ],
        ),
      },
      {
        'day': 'Sat',
        'breakfast': meal(
          title: 'High-Protein Pancake Plate (Family Size)',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?pancakes,protein',
          prepTime: '25 min',
          macros: '4 servings • 520 kcal',
          ingredients: ['protein pancake mix', '2 eggs', '1 cup milk', '1 cup berries', 'maple syrup (optional)'],
          recipeSteps: [
            'Whisk pancake mix with eggs and milk until just combined; over-mixing can make pancakes tough.',
            'Cook on a lightly oiled skillet over medium heat until bubbles form, then flip and finish 1–2 minutes.',
            'Serve with berries and a light drizzle; cool extras on a rack so they don’t steam, then refrigerate for meal prep.',
          ],
        ),
        'lunch': meal(
          title: 'Chicken Burrito Bowl with Salsa & Crunch',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?burrito,bowl',
          prepTime: '20 min',
          macros: '610 kcal • 44g protein',
          ingredients: ['1 cup rice', '1/2 cup black beans', '5 oz chicken', '1/3 cup salsa', '1 cup lettuce'],
          recipeSteps: [
            'Warm rice and beans; season with a squeeze of lime and pinch of salt to wake up the flavors.',
            'Layer rice, beans, chicken, and lettuce in a bowl; keep salsa on top so lettuce doesn’t wilt.',
            'Finish with hot sauce or Greek yogurt; for meal prep, store wet toppings separately until eating.',
          ],
        ),
        'dinner': meal(
          title: 'Steak Fajita Skillet with Peppers & Onions',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?fajitas,steak',
          prepTime: '28 min',
          macros: '680 kcal • 52g protein',
          ingredients: ['flank steak', '2 bell peppers', '1 onion', 'fajita seasoning', 'tortillas'],
          recipeSteps: [
            'Slice steak thinly against the grain; toss with fajita seasoning and a splash of oil so spices stick evenly.',
            'Sear steak quickly in a hot skillet, then remove; sauté peppers/onions until softened with browned edges.',
            'Return steak to the pan for 30 seconds to rewarm; serve in tortillas with any pan juices spooned over the top.',
          ],
        ),
      },
      {
        'day': 'Sun',
        'breakfast': meal(
          title: 'Avocado Toast with Jammy Eggs & Chili Flakes',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?avocado,toast,egg',
          prepTime: '12 min',
          macros: '420 kcal • 22g protein',
          ingredients: ['2 slices sourdough', '1 avocado', '2 eggs', 'chili flakes', 'salt + pepper'],
          recipeSteps: [
            'Toast bread until deeply golden; meanwhile, soft-boil eggs for 7 minutes, then chill in cold water and peel carefully.',
            'Mash avocado with salt/pepper; spread generously on toast and slice eggs on top.',
            'Finish with chili flakes and a squeeze of lemon; eat immediately so the toast stays crisp.',
          ],
        ),
        'lunch': meal(
          title: 'Mediterranean Pasta Salad (Big Batch Meal Prep)',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?pasta,salad,mediterranean',
          prepTime: '25 min',
          macros: '4 servings • 540 kcal',
          ingredients: ['pasta', 'cherry tomatoes', 'cucumber', 'olives', 'feta'],
          recipeSteps: [
            'Cook pasta until al dente, then rinse briefly under cool water to stop cooking; drain well so salad doesn’t get watery.',
            'Chop vegetables evenly; toss pasta with a little olive oil first to prevent sticking before adding veggies and feta.',
            'Season with salt, pepper, and lemon; chill at least 30 minutes so flavors meld before serving.',
          ],
        ),
        'dinner': meal(
          title: 'Turkey Meat Sauce (Slow-Simmer) with Italian Herbs',
          imageUrl: 'https://source.unsplash.com/featured/800x600/?turkey,pasta,sauce',
          prepTime: '30 min',
          macros: '640 kcal • 48g protein',
          ingredients: ['1 lb ground turkey', 'crushed tomatoes', '1 onion', '3 cloves garlic', 'Italian seasoning'],
          recipeSteps: [
            'Brown turkey in a pot over medium heat, breaking it into fine crumbles; cook until no pink remains.',
            'Add onion and garlic; cook until fragrant, then pour in tomatoes and stir in Italian seasoning with a pinch of sugar to balance acidity.',
            'Simmer uncovered 15–20 minutes until thick; taste and adjust salt, then serve over pasta or zucchini noodles for meal prep.',
          ],
        ),
      },
    ];
  }

  Map<String, DayMeals> _buildSamplePlan({Set<String> preferences = const <String>{}}) {
    const defaultSteps = [
      'Prep ingredients and preheat your pan.',
      'Cook using your preferred method until done.',
      'Plate and garnish. Enjoy!',
    ];

    final seedSteps = <int, List<String>>{
      11: [
        'Layer Greek yogurt and berries in a bowl or jar.',
        'Top with granola, chia seeds, and a drizzle of honey.',
        'Serve immediately, or chill 10 minutes for a thicker texture.',
      ],
      12: [
        'Warm the wrap briefly so it’s pliable.',
        'Layer spinach, turkey, and sliced avocado down the center.',
        'Add mustard, roll tightly, slice in half, and serve.',
      ],
      13: [
        'Toss chicken and broccoli with olive oil, lemon, garlic, salt, and pepper.',
        'Roast on a sheet pan until chicken is cooked through and broccoli is crisp-tender.',
        'Serve over warm cooked rice and finish with extra lemon juice.',
      ],
      21: [
        'Whisk eggs with salt and pepper; fold in veggies and feta.',
        'Pour into a greased muffin tin and bake until set.',
        'Cool slightly, then store for grab-and-go breakfasts.',
      ],
      22: [
        'Mix tuna with soy sauce and a squeeze of lemon (optional).',
        'Add rice to a bowl and top with cucumber and tuna.',
        'Finish with sesame seeds and serve.',
      ],
      31: [
        'Blend protein powder, berries, spinach, and milk until smooth.',
        'Add ice to thicken if desired and blend again.',
        'Pour into a glass and top with extra berries.',
      ],
      32: [
        'Toast bread and spread with a thin layer of mayo or mustard.',
        'Layer chicken, lettuce, and tomato; season lightly.',
        'Close, slice, and serve with fruit or chips.',
      ],
      33: [
        'Pat salmon dry; season with salt, pepper, and lemon zest.',
        'Bake or pan-sear until flaky; cook quinoa per package directions.',
        'Serve salmon over quinoa with steamed veggies and lemon.',
      ],
    };

    MealEntry entry({required MealSlot slot, required String title, required String timeTag, required String macroTag, required List<String> ingredients, required int seed, List<String>? recipeSteps}) {
      final imageUrl = 'https://picsum.photos/seed/meal-$seed/240/160';
      return MealEntry(
        id: '${slot.name}-$seed',
        slot: slot,
        title: title,
        timeTag: timeTag,
        macroTag: macroTag,
        imageUrl: imageUrl,
        ingredients: ingredients,
        recipeSteps: (recipeSteps != null && recipeSteps.isNotEmpty) ? recipeSteps : (seedSteps[seed] ?? defaultSteps),
      );
    }

    final base = {
      'Mon': DayMeals(
        breakfast: entry(
          slot: MealSlot.breakfast,
          title: 'Greek Yogurt Protein Parfait',
          timeTag: '10 min',
          macroTag: '38g protein',
          ingredients: ['1 cup plain Greek yogurt', '1 cup frozen mixed berries', '1/3 cup granola', '1 tsp honey', '1 tbsp chia seeds'],

          seed: 11,
        ),
        lunch: entry(
          slot: MealSlot.lunch,
          title: 'Turkey & Avocado Power Wrap',
          timeTag: '15 min',
          macroTag: '520 kcal',
          ingredients: ['1 large whole wheat wrap', '5 oz turkey breast slices', '1/2 avocado (sliced)', '1 cup baby spinach', '1 tbsp mustard'],

          seed: 12,
        ),
        dinner: entry(
          slot: MealSlot.dinner,
          title: 'Sheet Pan Lemon Herb Chicken & Rice',
          timeTag: '25 min',
          macroTag: '48g protein',
          ingredients: ['1 lb chicken thighs', '1 cup basmati rice (cooked)', '1 lemon (zest + juice)', '2 cups broccoli florets', '1 tbsp olive oil', '2 cloves garlic (minced)'],

          seed: 13,
        ),
      ),
      'Tue': DayMeals(
        breakfast: entry(
          slot: MealSlot.breakfast,
          title: 'Veggie Egg Muffins (Make-Ahead)',
          timeTag: '20 min',
          macroTag: '310 kcal',
          ingredients: ['6 large eggs', '1/2 cup bell pepper (diced)', '1 cup spinach', '1/4 cup feta', 'salt & pepper'],

          seed: 21,
        ),
        lunch: entry(
          slot: MealSlot.lunch,
          title: 'Budget-Friendly Tuna Crunch Bowl',
          timeTag: '12 min',
          macroTag: '42g protein',
          ingredients: ['1 pouch tuna (or 1 can)', '1 cup cooked brown rice', '1/2 cucumber (sliced)', '1 tbsp soy sauce', '1 tsp sesame seeds'],

          seed: 22,
        ),
        dinner: entry(
          slot: MealSlot.dinner,
          title: 'One-Pot Beef & Bean Chili',
          timeTag: '30 min',
          macroTag: '610 kcal',
          ingredients: ['1 lb lean ground beef', '1 can kidney beans (drained)', '1 can crushed tomatoes', '1/2 onion (diced)', '2 tbsp chili spices'],

          seed: 23,
        ),
      ),
      'Wed': DayMeals(
        breakfast: entry(
          slot: MealSlot.breakfast,
          title: 'Overnight Oats: Peanut Butter Banana',
          timeTag: '5 min',
          macroTag: '18g protein',
          ingredients: ['1/2 cup rolled oats', '3/4 cup milk', '1 tbsp peanut butter', '1 banana (sliced)', '1/2 tsp cinnamon'],

          seed: 31,
        ),
        lunch: entry(
          slot: MealSlot.lunch,
          title: 'Quick Prep Chicken Caesar Salad',
          timeTag: '18 min',
          macroTag: '440 kcal',
          ingredients: ['2 cups romaine', '5 oz rotisserie chicken (shredded)', '1 tbsp parmesan', '1/3 cup croutons', '2 tbsp Caesar dressing'],

          seed: 32,
        ),
        dinner: entry(
          slot: MealSlot.dinner,
          title: 'Salmon & Sweet Potato Tray Bake',
          timeTag: '28 min',
          macroTag: '560 kcal',
          ingredients: ['2 salmon fillets', '1 large sweet potato (cubed)', '1 bunch asparagus', '1 lemon', '1 tbsp dill (chopped)'],

          seed: 33,
        ),
      ),
      'Thu': DayMeals(
        breakfast: entry(
          slot: MealSlot.breakfast,
          title: 'Cottage Cheese + Fruit Bowl',
          timeTag: '6 min',
          macroTag: '28g protein',
          ingredients: ['1 cup cottage cheese', '1/2 cup pineapple chunks', '1 tbsp walnuts (chopped)', '1/4 tsp cinnamon'],

          seed: 41,
        ),
        lunch: entry(
          slot: MealSlot.lunch,
          title: 'Family-Size Stir-Fry Meal Prep',
          timeTag: '25 min',
          macroTag: '4 servings',
          ingredients: ['1 lb chicken breast (sliced)', '4 cups frozen stir-fry veggies', '1/4 cup teriyaki sauce', '2 cups cooked rice'],

          seed: 42,
        ),
        dinner: entry(
          slot: MealSlot.dinner,
          title: 'Garlic Shrimp Zoodle Skillet',
          timeTag: '20 min',
          macroTag: '390 kcal',
          ingredients: ['1 lb shrimp (peeled)', '3 cups zucchini noodles', '2 cloves garlic (minced)', '1 tbsp butter', '1 tbsp parsley (chopped)'],

          seed: 43,
        ),
      ),
      'Fri': DayMeals(
        breakfast: entry(
          slot: MealSlot.breakfast,
          title: 'Protein Smoothie: Berry Spinach',
          timeTag: '7 min',
          macroTag: '35g protein',
          ingredients: ['1 scoop protein powder', '1 cup spinach', '1 cup frozen berries', '1 cup milk', '1 cup ice'],

          seed: 51,
        ),
        lunch: entry(
          slot: MealSlot.lunch,
          title: 'Budget-Friendly Chickpea Pita',
          timeTag: '14 min',
          macroTag: '480 kcal',
          ingredients: ['1 cup chickpeas (drained)', '1 pita bread', '1/3 cup Greek yogurt', '1/2 cucumber (chopped)', '1/2 lemon (juice)'],

          seed: 52,
        ),
        dinner: entry(
          slot: MealSlot.dinner,
          title: 'Air Fryer BBQ Chicken + Slaw',
          timeTag: '22 min',
          macroTag: '46g protein',
          ingredients: ['1 lb chicken breast', '1/4 cup BBQ sauce', '2 cups cabbage slaw mix', '1 tbsp apple cider vinegar'],

          seed: 53,
        ),
      ),
      'Sat': DayMeals(
        breakfast: entry(
          slot: MealSlot.breakfast,
          title: 'Family Pancake Board (High Protein)',
          timeTag: '25 min',
          macroTag: '4 servings',
          ingredients: ['2 cups protein pancake mix', '2 large eggs', '1 cup berries', '2 tbsp maple syrup'],

          seed: 61,
        ),
        lunch: entry(
          slot: MealSlot.lunch,
          title: 'Quick Prep Burrito Bowl',
          timeTag: '20 min',
          macroTag: '610 kcal',
          ingredients: ['1 cup cooked rice', '1/2 cup black beans', '5 oz chicken', '1/3 cup salsa', '1 cup lettuce', '1/4 cup shredded cheese'],

          seed: 62,
        ),
        dinner: entry(
          slot: MealSlot.dinner,
          title: 'Steak Fajita Skillet (Meal Prep)',
          timeTag: '28 min',
          macroTag: '52g protein',
          ingredients: ['1 lb flank steak (sliced)', '2 bell peppers (sliced)', '1 onion (sliced)', '6 small tortillas', '1 tbsp fajita seasoning'],

          seed: 63,
        ),
      ),
      'Sun': DayMeals(
        breakfast: entry(
          slot: MealSlot.breakfast,
          title: 'Avocado Toast + Egg (Quick)',
          timeTag: '12 min',
          macroTag: '420 kcal',
          ingredients: ['2 slices sourdough bread', '1 avocado', '2 large eggs', '1/4 tsp chili flakes'],

          seed: 71,
        ),
        lunch: entry(
          slot: MealSlot.lunch,
          title: 'Mediterranean Pasta Salad',
          timeTag: '25 min',
          macroTag: '4 servings',
          ingredients: ['8 oz pasta (cooked)', '1 cup cherry tomatoes (halved)', '1/2 cucumber (chopped)', '1/3 cup olives', '1/3 cup feta'],

          seed: 72,
        ),
        dinner: entry(
          slot: MealSlot.dinner,
          title: 'Slow-Simmer Turkey Meat Sauce',
          timeTag: '30 min',
          macroTag: '48g protein',
          ingredients: ['1 lb ground turkey', '1 can crushed tomatoes', '3 cloves garlic (minced)', '1/2 onion (diced)', '1 tbsp Italian herbs'],

          seed: 73,
        ),
      ),
    };

    if (preferences.contains('Dairy-Free')) {
      final mon = base['Mon'];
      if (mon != null && mon.breakfast.title.contains('Yogurt')) {
        base['Mon'] = DayMeals(
          breakfast: entry(
            slot: MealSlot.breakfast,
            title: 'Chia Pudding Parfait (Dairy-Free)',
            timeTag: '7 min',
            macroTag: 'High fiber',
            ingredients: [
              '3 tbsp chia seeds',
              '1 cup unsweetened almond milk',
              '1/2 cup mixed berries',
              '1 tbsp maple syrup (optional)',
              '1 tbsp sliced almonds'
            ],
            seed: 9101,
            recipeSteps: [
              'Stir chia seeds and almond milk in a jar until combined.',
              'Rest 5 minutes, stir again to prevent clumps.',
              'Top with berries and almonds (and maple syrup if desired).',
            ],
          ),
          lunch: mon.lunch,
          dinner: mon.dinner,
        );
      }
    }

    if (preferences.contains('Budget-Friendly') || preferences.contains('Big-Batch Prep')) {
      final sun = base['Sun'];
      if (sun != null) {
        base['Sun'] = DayMeals(
          breakfast: sun.breakfast,
          lunch: sun.lunch,
          dinner: entry(
            slot: MealSlot.dinner,
            title: 'Big-Batch Turkey & Bean Chili',
            timeTag: '35 min',
            macroTag: 'Budget-friendly',
            ingredients: [
              '1 lb ground turkey',
              '1 can black beans (drained)',
              '1 can kidney beans (drained)',
              '1 can diced tomatoes',
              '1 tbsp chili powder',
              '1/2 onion (diced)'
            ],
            seed: 9102,
            recipeSteps: [
              'Brown turkey with onion in a pot.',
              'Add beans, tomatoes, and spices; simmer 15–20 minutes.',
              'Taste, adjust seasoning, and serve (save leftovers!).',
            ],
          ),
        );
      }
    }

    if (preferences.contains('One-Pot') || preferences.contains('One-Pot / Sheet Pan')) {
      final thu = base['Thu'];
      if (thu != null) {
        base['Thu'] = DayMeals(
          breakfast: thu.breakfast,
          lunch: thu.lunch,
          dinner: entry(
            slot: MealSlot.dinner,
            title: 'Sheet Pan Lemon Herb Chicken + Veggies',
            timeTag: '30 min',
            macroTag: 'One-pan',
            ingredients: [
              '1 lb chicken thighs',
              '2 cups broccoli florets',
              '1 bell pepper (sliced)',
              '2 tbsp olive oil',
              '1 lemon (zested + juiced)',
              '1 tsp garlic powder'
            ],
            seed: 9103,
            recipeSteps: [
              'Heat oven to 425°F and line a sheet pan.',
              'Toss chicken + veggies with oil, lemon, and seasoning.',
              'Roast 20–25 minutes, flipping once, until cooked through.',
            ],
          ),
        );
      }
    }

    if (preferences.contains('Mexican')) {
      final sat = base['Sat'];
      if (sat != null) {
        base['Sat'] = DayMeals(
          breakfast: sat.breakfast,
          lunch: entry(
            slot: MealSlot.lunch,
            title: 'Mexican Burrito Bowl (Meal Prep)',
            timeTag: '22 min',
            macroTag: 'High flavor',
            ingredients: [
              '1 cup cooked rice',
              '1/2 cup black beans',
              '5 oz chicken (cooked)',
              '1/3 cup salsa',
              '1/2 avocado (sliced)',
              '1/4 cup shredded cheese'
            ],
            seed: 9201,
            recipeSteps: [
              'Warm rice and beans (or use pre-cooked for faster prep).',
              'Assemble bowls: rice, beans, chicken, salsa, and avocado.',
              'Top with cheese (or keep separate for meal prep) and serve.',
            ],
          ),
          dinner: entry(
            slot: MealSlot.dinner,
            title: 'One-Pan Fajita Skillet (Mexican)',
            timeTag: '25 min',
            macroTag: 'Skillet',
            ingredients: [
              '1 lb flank steak or chicken (sliced)',
              '2 bell peppers (sliced)',
              '1 onion (sliced)',
              '1 tbsp fajita seasoning',
              '6 small tortillas',
              '1/2 cup Greek yogurt or sour cream'
            ],
            seed: 9202,
            recipeSteps: [
              'Sear protein in a hot skillet, then remove to a plate.',
              'Sauté peppers + onion, add seasoning, then return protein.',
              'Serve in tortillas with yogurt/sour cream and salsa if you like.',
            ],
          ),
        );
      }
    }

    if (preferences.contains('Mediterranean')) {
      final sun = base['Sun'];
      if (sun != null) {
        base['Sun'] = DayMeals(
          breakfast: sun.breakfast,
          lunch: entry(
            slot: MealSlot.lunch,
            title: 'Mediterranean Chickpea Salad Bowl',
            timeTag: '15 min',
            macroTag: 'Fresh + filling',
            ingredients: [
              '1 can chickpeas (drained)',
              '1/2 cucumber (chopped)',
              '1 cup cherry tomatoes (halved)',
              '1/4 cup olives (sliced)',
              '2 tbsp olive oil',
              '1 lemon (juice)',
              '1/4 cup feta (optional)'
            ],
            seed: 9301,
            recipeSteps: [
              'Rinse chickpeas and pat dry for best texture.',
              'Toss chickpeas, cucumber, tomatoes, and olives with olive oil + lemon.',
              'Finish with feta (optional) and black pepper; serve chilled.',
            ],
          ),
          dinner: sun.dinner,
        );
      }
    }

    for (final day in _days) {
      base.putIfAbsent(day, () => DayMeals.empty());
    }
    return base;
  }
}

class MealPlannerHeader extends StatelessWidget {
  final VoidCallback onGenerateNewPlan;
  final bool isGenerating;

  const MealPlannerHeader({super.key, required this.onGenerateNewPlan, required this.isGenerating});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(AppRadius.xl),
          bottomRight: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Weekly Meal Plan', style: context.textStyles.headlineMedium!.bold.withColor(scheme.onPrimaryContainer)),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'AI-Powered Meal Prep & Grocery Sync',
                  style: context.textStyles.bodyMedium!.withColor(scheme.onPrimaryContainer.withValues(alpha: 0.75)),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          LocationZipBadge(
            foregroundColor: scheme.onPrimaryContainer,
            backgroundColor: scheme.surface.withValues(alpha: 0.28),
          ),
          const SizedBox(width: AppSpacing.sm),
          FilledButton.icon(
            onPressed: isGenerating ? null : onGenerateNewPlan,
            icon: isGenerating
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation<Color>(scheme.onPrimary)),
                  )
                : Icon(Icons.auto_awesome, color: scheme.onPrimary),
            label: Text(isGenerating ? 'Generating…' : 'Generate New Plan', style: context.textStyles.labelLarge!.withColor(scheme.onPrimary)),
            style: FilledButton.styleFrom(
              backgroundColor: scheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
            ),
          ),
        ],
      ),
    );
  }
}

class PreferenceChipsBar extends StatelessWidget {
  final Set<String> selected;
  final void Function(String chip, bool isSelected) onChanged;

  const PreferenceChipsBar({super.key, required this.selected, required this.onChanged});

  static const List<_PlannerChip> _chips = [
    _PlannerChip(label: 'High Protein', icon: Icons.fitness_center),
    _PlannerChip(label: 'Quick Prep (<30 min)', icon: Icons.timer_outlined),
    _PlannerChip(label: 'Budget Friendly', icon: Icons.savings_outlined),
    _PlannerChip(label: 'Family Size (4 Servings)', icon: Icons.groups_2_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: AppSpacing.horizontalMd,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final chip = _chips[index];
          final isSelected = selected.contains(chip.label);

          return FilterChip(
            selected: isSelected,
            onSelected: (value) => onChanged(chip.label, value),
            label: Text(chip.label, overflow: TextOverflow.ellipsis, style: context.textStyles.labelLarge!.withColor(isSelected ? scheme.onPrimaryContainer : scheme.onSurface)),
            avatar: Icon(chip.icon, size: 18, color: isSelected ? scheme.primary : scheme.onSurfaceVariant),
            side: BorderSide(color: scheme.outline.withValues(alpha: 0.4)),
            backgroundColor: scheme.surface,
            selectedColor: scheme.primaryContainer,
            showCheckmark: false,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
          );
        },
        separatorBuilder: (context, _) => const SizedBox(width: AppSpacing.sm),
        itemCount: _chips.length,
      ),
    );
  }
}

class DaySelectorBar extends StatelessWidget {
  final List<String> days;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const DaySelectorBar({super.key, required this.days, required this.selectedIndex, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 52,
      child: ListView.separated(
        padding: AppSpacing.horizontalMd,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final isActive = index == selectedIndex;
          return _DayPill(
            label: days[index],
            isActive: isActive,
            onTap: () => onSelected(index),
            activeColor: scheme.primary,
            inactiveColor: scheme.surface,
            activeTextColor: scheme.onPrimary,
            inactiveTextColor: scheme.onSurface,
            outline: scheme.outline.withValues(alpha: 0.4),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemCount: days.length,
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final Color activeColor;
  final Color inactiveColor;
  final Color activeTextColor;
  final Color inactiveTextColor;
  final Color outline;

  const _DayPill({
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.activeColor,
    required this.inactiveColor,
    required this.activeTextColor,
    required this.inactiveTextColor,
    required this.outline,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: isActive ? activeColor : inactiveColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: isActive ? Colors.transparent : outline),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Center(
              child: Text(
                label,
                style: context.textStyles.labelLarge!.semiBold.withColor(isActive ? activeTextColor : inactiveTextColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DailyMealsView extends StatelessWidget {
  final DayMeals meals;
  final ValueChanged<MealSlot> onRegenerateMeal;
  final ValueChanged<MealSlot> onSwapMeal;
  final ValueChanged<MealEntry> onOpenMeal;

  const DailyMealsView({
    super.key,
    required this.meals,
    required this.onRegenerateMeal,
    required this.onSwapMeal,
    required this.onOpenMeal,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        MealCard(
          meal: meals.breakfast,
          onSwap: () => onSwapMeal(MealSlot.breakfast),
          onRegenerate: () => onRegenerateMeal(MealSlot.breakfast),
          onOpen: () => onOpenMeal(meals.breakfast),
        ),
        const SizedBox(height: AppSpacing.md),
        MealCard(
          meal: meals.lunch,
          onSwap: () => onSwapMeal(MealSlot.lunch),
          onRegenerate: () => onRegenerateMeal(MealSlot.lunch),
          onOpen: () => onOpenMeal(meals.lunch),
        ),
        const SizedBox(height: AppSpacing.md),
        MealCard(
          meal: meals.dinner,
          onSwap: () => onSwapMeal(MealSlot.dinner),
          onRegenerate: () => onRegenerateMeal(MealSlot.dinner),
          onOpen: () => onOpenMeal(meals.dinner),
        ),
      ],
    );
  }
}

class MealCard extends StatelessWidget {
  final MealEntry meal;
  final VoidCallback onRegenerate;
  final VoidCallback onSwap;
  final VoidCallback onOpen;

  const MealCard({
    super.key,
    required this.meal,
    required this.onRegenerate,
    required this.onSwap,
    required this.onOpen,
  });

  Future<void> _showOptions(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _MealOptionsSheet(
        title: meal.title,
        onSwap: () {
          ctx.pop();
          onSwap();
        },
        onRegenerate: () {
          ctx.pop();
          onRegenerate();
        },
        onFeedback: () {
          ctx.pop();
          _MealFeedbackSheet.show(context, mealTitle: meal.title);
        },
        onSave: () {
          ctx.pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Saved “${meal.title}” to Favorites (mock).'), behavior: SnackBarBehavior.floating, backgroundColor: scheme.primary),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Padding(
          padding: AppSpacing.paddingMd,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MealThumbnail(url: meal.imageUrl, onTap: onOpen),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(meal.slot.label, style: context.textStyles.labelMedium!.semiBold.withColor(scheme.onSurfaceVariant))),
                        IconButton(
                          onPressed: () => _showOptions(context),
                          icon: Icon(Icons.more_horiz_rounded, color: scheme.onSurfaceVariant),
                          tooltip: 'More options',
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints.tightFor(width: 40, height: 40),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      meal.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleMedium!.semiBold.withColor(scheme.onSurface),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        _TagPill(icon: Icons.timer_outlined, label: meal.timeTag),
                        _TagPill(icon: Icons.local_fire_department_outlined, label: meal.macroTag),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TrySomethingNewSection extends StatelessWidget {
  final MealEntry meal;
  final ValueChanged<MealEntry> onOpenMeal;

  const TrySomethingNewSection({super.key, required this.meal, required this.onOpenMeal});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Try Something New', style: context.textStyles.titleLarge!.bold.withColor(scheme.onSurface)),
        const SizedBox(height: AppSpacing.sm),
        AdventureMealCard(meal: meal, onOpen: () => onOpenMeal(meal)),
      ],
    );
  }
}

class AdventureMealCard extends StatelessWidget {
  final MealEntry meal;
  final VoidCallback onOpen;

  const AdventureMealCard({super.key, required this.meal, required this.onOpen});

  Future<void> _showOptions(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _MealOptionsSheet(
        title: meal.title,
        onSwap: () {
          ctx.pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Swap is only available on daily meals (mock).'), behavior: SnackBarBehavior.floating),
          );
        },
        onRegenerate: () {
          ctx.pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Regenerating… (UI demo)'), behavior: SnackBarBehavior.floating),
          );
        },
        onFeedback: () {
          ctx.pop();
          _MealFeedbackSheet.show(context, mealTitle: meal.title);
        },
        onSave: () {
          ctx.pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Saved “${meal.title}” to Favorites (mock).'), behavior: SnackBarBehavior.floating, backgroundColor: scheme.primary),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = scheme.tertiaryContainer.withValues(alpha: 0.35);
    final border = scheme.tertiary.withValues(alpha: 0.45);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Padding(
            padding: AppSpacing.paddingMd,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MealThumbnail(url: meal.imageUrl, onTap: onOpen),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text('Adventure Pick', style: context.textStyles.labelMedium!.semiBold.withColor(scheme.onSurfaceVariant))),
                          IconButton(
                            onPressed: () => _showOptions(context),
                            icon: Icon(Icons.more_horiz_rounded, color: scheme.onSurfaceVariant),
                            tooltip: 'More options',
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        meal.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.titleMedium!.semiBold.withColor(scheme.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _OutsidePreferenceBadge(),
                          _TagPill(icon: Icons.timer_outlined, label: meal.timeTag),
                          _TagPill(icon: Icons.local_fire_department_outlined, label: meal.macroTag),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OutsidePreferenceBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: scheme.onSurface.withValues(alpha: 0.10)),
      ),
      child: Text(
        'Outside your usual preferences',
        style: context.textStyles.labelSmall!.semiBold.withColor(scheme.onSurfaceVariant),
      ),
    );
  }
}

class _MealOptionsSheet extends StatelessWidget {
  final String title;
  final VoidCallback onSwap;
  final VoidCallback onRegenerate;
  final VoidCallback onFeedback;
  final VoidCallback onSave;

  const _MealOptionsSheet({required this.title, required this.onSwap, required this.onRegenerate, required this.onFeedback, required this.onSave});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: 24, offset: const Offset(0, -10))],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 10, AppSpacing.md, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 44, height: 5, decoration: BoxDecoration(color: scheme.outlineVariant.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(999))),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Options',
                      style: context.textStyles.titleLarge!.bold.withColor(scheme.onSurface),
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: Icon(Icons.close_rounded, color: scheme.onSurfaceVariant),
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.bodyMedium!.withColor(scheme.onSurfaceVariant),
                ),
              ),
              const SizedBox(height: 12),
              _ActionTile(icon: Icons.swap_horiz_rounded, label: 'Swap Recipe', onTap: onSwap),
              const SizedBox(height: 8),
              _ActionTile(icon: Icons.refresh_rounded, label: 'Regenerate Meal', onTap: onRegenerate),
              const SizedBox(height: 8),
              _ActionTile(icon: Icons.favorite_border_rounded, label: 'Favorite Recipe', onTap: onSave),
              const SizedBox(height: 8),
              _ActionTile(icon: Icons.thumb_up_alt_outlined, label: 'Provide Feedback', onTap: onFeedback),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: scheme.primary),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: context.textStyles.titleSmall!.semiBold.withColor(scheme.onSurface))),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _MealFeedbackSheet extends StatelessWidget {
  final String mealTitle;

  const _MealFeedbackSheet({required this.mealTitle});

  static Future<void> show(BuildContext context, {required String mealTitle}) => showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (ctx) => _MealFeedbackSheet(mealTitle: mealTitle),
      );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: 24, offset: const Offset(0, -10))],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 10, AppSpacing.md, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 44, height: 5, decoration: BoxDecoration(color: scheme.outlineVariant.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(999))),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Text('Quick feedback', style: context.textStyles.titleLarge!.bold.withColor(scheme.onSurface))),
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: Icon(Icons.close_rounded, color: scheme.onSurfaceVariant),
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(mealTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.textStyles.bodyMedium!.withColor(scheme.onSurfaceVariant)),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        context.pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Thanks! You liked “$mealTitle”.'), behavior: SnackBarBehavior.floating, backgroundColor: scheme.primary),
                        );
                      },
                      icon: Icon(Icons.thumb_up_alt_outlined, color: scheme.onPrimary),
                      label: Text('Thumbs Up', style: context.textStyles.labelLarge!.withColor(scheme.onPrimary)),
                      style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)), backgroundColor: scheme.primary),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Got it. We’ll avoid meals like “$mealTitle”.'), behavior: SnackBarBehavior.floating),
                        );
                      },
                      icon: Icon(Icons.thumb_down_alt_outlined, color: scheme.onSurface),
                      label: Text('Thumbs Down', style: context.textStyles.labelLarge!.withColor(scheme.onSurface)),
                      style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg))),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MealThumbnail extends StatelessWidget {
  final String url;
  final VoidCallback? onTap;

  const MealThumbnail({super.key, required this.url, this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(
        width: 96,
        height: 72,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('Meal thumbnail failed to load: $error');
                return Container(
                  color: scheme.surfaceContainerHighest,
                  child: Center(child: Icon(Icons.image_not_supported_outlined, color: scheme.onSurfaceVariant)),
                );
              },
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(
                  color: scheme.surfaceContainerHighest,
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        value: progress.expectedTotalBytes == null ? null : progress.cumulativeBytesLoaded / math.max(1, progress.expectedTotalBytes!),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TagPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: scheme.outline.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(label, style: context.textStyles.labelMedium!.semiBold.withColor(scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class BottomStickyActionBar extends StatelessWidget {
  final int totalIngredients;
  final VoidCallback onAddAllToGrocery;
  final VoidCallback onViewFullList;

  const BottomStickyActionBar({super.key, required this.totalIngredients, required this.onAddAllToGrocery, required this.onViewFullList});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(top: BorderSide(color: scheme.outline.withValues(alpha: 0.25))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Total Ingredients: $totalIngredients items',
                    style: context.textStyles.bodyMedium!.semiBold.withColor(scheme.onSurface),
                  ),
                ),
                TextButton(
                  onPressed: onViewFullList,
                  style: TextButton.styleFrom(
                    foregroundColor: scheme.tertiary,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                  child: Text('View Full Ingredient List', style: context.textStyles.labelLarge!.withColor(scheme.tertiary)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: onAddAllToGrocery,
                icon: Icon(Icons.shopping_cart_outlined, color: scheme.onPrimary),
                label: Text('Add All Ingredients to Grocery List', style: context.textStyles.labelLarge!.withColor(scheme.onPrimary)),
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

@immutable
class DayMeals {
  final MealEntry breakfast;
  final MealEntry lunch;
  final MealEntry dinner;

  const DayMeals({required this.breakfast, required this.lunch, required this.dinner});

  factory DayMeals.empty() => DayMeals(breakfast: MealEntry.empty(MealSlot.breakfast, seed: 1), lunch: MealEntry.empty(MealSlot.lunch, seed: 2), dinner: MealEntry.empty(MealSlot.dinner, seed: 3));

  List<MealEntry> get all => [breakfast, lunch, dinner];
}

enum MealSlot {
  breakfast('Breakfast'),
  lunch('Lunch'),
  dinner('Dinner');

  final String label;
  const MealSlot(this.label);
}

@immutable
class MealEntry {
  final String id;
  final MealSlot slot;
  final String title;
  final String timeTag;
  final String macroTag;
  final String imageUrl;
  final List<String> ingredients;
  final List<String> recipeSteps;

  const MealEntry({
    required this.id,
    required this.slot,
    required this.title,
    required this.timeTag,
    required this.macroTag,
    required this.imageUrl,
    required this.ingredients,
    required this.recipeSteps,
  });

  factory MealEntry.empty(MealSlot slot, {required int seed}) => MealEntry(
        id: 'empty-${slot.name}-$seed',
        slot: slot,
        title: 'Tap Generate New Plan to load meals',
        timeTag: '—',
        macroTag: '—',
        imageUrl: 'https://picsum.photos/seed/empty-${slot.name}-$seed/240/160',
        ingredients: const ['—'],
        recipeSteps: const [],
      );

  factory MealEntry.fromJson(Map<String, dynamic> json, {required MealSlot slot, required int seed}) {
    final title = _asString(json['title'] ?? json['name'] ?? json['meal_name'] ?? json['mealName'] ?? json['e']).trim();
    final imageUrl = _asString(json['image_url'] ?? json['imageUrl'] ?? json['image'] ?? json['thumbnail'] ?? json['thumbnail_url'] ?? json['eUrl'] ?? '').trim();

    final prepTime = _asString(
      json['prep_time'] ?? json['prepTime'] ?? json['time'] ?? json['cook_time'] ?? json['cookTime'] ?? json['t'] ?? json['tTag'],
    ).trim();
    final calories = _asString(
      json['calories'] ?? json['kcal'] ?? json['macros'] ?? json['macro_tag'] ?? json['macroTag'] ?? json['m'] ?? json['mTag'],
    ).trim();

    final ingredients = _stringList(json['ingredients'] ?? json['ingredient_list'] ?? json['ingredientList'] ?? json['edients']);
    final steps = _stringList(json['recipe_steps'] ?? json['recipeSteps'] ?? json['steps'] ?? json['instructions'] ?? json['peSteps']);

    return MealEntry(
      id: _asString(json['id']).trim().isNotEmpty ? _asString(json['id']).trim() : '${slot.name}-$seed',
      slot: slot,
      title: title.isNotEmpty ? title : 'Untitled meal',
      timeTag: prepTime.isNotEmpty ? prepTime : '—',
      macroTag: calories.isNotEmpty ? calories : '—',
      imageUrl: imageUrl.isNotEmpty ? imageUrl : 'https://picsum.photos/seed/${slot.name}-$seed/240/160',
      ingredients: ingredients.isNotEmpty ? ingredients : const ['—'],
      recipeSteps: steps,
    );
  }

  static String _asString(Object? v) => v == null ? '' : v.toString();

  static List<String> _stringList(Object? v) {
    if (v is List) {
      return v.map((e) => e == null ? '' : e.toString().trim()).where((e) => e.isNotEmpty).toList();
    }
    if (v is String) {
      final trimmed = v.trim();
      return trimmed.isEmpty ? const [] : [trimmed];
    }
    return const [];
  }
}

@immutable
class _PlannerChip {
  final String label;
  final IconData icon;

  const _PlannerChip({required this.label, required this.icon});
}
