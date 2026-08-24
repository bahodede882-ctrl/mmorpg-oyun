import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmo/core/data/game_content.dart';
import 'package:mmo/core/domain/item.dart';
import 'package:mmo/core/theme/app_theme.dart';
import 'package:mmo/features/inventory/presentation/screens/inventory_screen.dart';
import 'package:mmo/shared/widgets/game_widgets.dart';

Item _gear(ItemArchetype archetype, int tier) =>
    GameContent.itemsFor(archetype, tier).first;

InventoryEntry _entry(Item item, {int quantity = 1, bool equipped = false}) =>
    InventoryEntry(item: item, quantity: quantity, isEquipped: equipped);

Future<void> _pumpCard(
  WidgetTester tester, {
  required Item item,
  int quantity = 1,
  bool equipped = false,
  bool locked = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 130,
            height: 150,
            child: ItemCard(
              item: item,
              quantity: quantity,
              isEquipped: equipped,
              locked: locked,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  group('the three categories cover everything, without overlapping', () {
    final samples = <InventoryEntry>[
      _entry(_gear(ItemArchetype.oneHandMelee, 1)),
      _entry(_gear(ItemArchetype.heavyArmor, 1)),
      _entry(_gear(ItemArchetype.shield, 1)),
      _entry(GameContent.itemById('river_trout')!, quantity: 9),
      _entry(GameContent.itemById('abyssal_ray')!),
      _entry(GameContent.itemById('health_potion')!, quantity: 3),
    ];

    test('every item lands in exactly one tab', () {
      for (final entry in samples) {
        final hits =
            InventoryTab.values.where((tab) => tab.matches(entry)).toList();
        expect(hits, hasLength(1),
            reason: '${entry.item.id} matched $hits');
      }
    });

    test('gear is what you can wear', () {
      final gear =
          samples.where(InventoryTab.gear.matches).map((e) => e.item).toList();
      expect(gear, isNotEmpty);
      for (final item in gear) {
        expect(item.isEquippable, isTrue);
      }
    });

    test('materials are the crafting stock', () {
      final materials = samples
          .where(InventoryTab.materials.matches)
          .map((e) => e.item.id)
          .toList();
      expect(materials, containsAll(['river_trout', 'abyssal_ray']));
    });

    test('potions are neither gear nor materials', () {
      final other = samples
          .where(InventoryTab.other.matches)
          .map((e) => e.item.id)
          .toList();
      expect(other, ['health_potion']);
    });

    test('three tabs, so the row cannot overflow the way five did', () {
      expect(InventoryTab.values, hasLength(3));
    });
  });

  group('an item card', () {
    testWidgets('shows one number for gear, not a stat string', (tester) async {
      final sword = _gear(ItemArchetype.oneHandMelee, 3);
      await _pumpCard(tester, item: sword);

      expect(find.text('iLvl ${sword.itemLevel}'), findsOneWidget);
      // The dense "ATK +12 · DEF +2 · SPD -1 · HP +9" line is what made the
      // old list unreadable; it belongs in the detail sheet.
      expect(find.textContaining('ATK'), findsNothing);
      expect(find.textContaining(' · '), findsNothing);
    });

    testWidgets('shows a count for a stack', (tester) async {
      await _pumpCard(
        tester,
        item: GameContent.itemById('river_trout')!,
        quantity: 9,
      );
      expect(find.text('9'), findsOneWidget);
    });

    testWidgets('hides the count for a single item', (tester) async {
      await _pumpCard(tester, item: GameContent.itemById('abyssal_ray')!);
      expect(find.text('1'), findsNothing);
    });

    testWidgets('says outright when something is worn', (tester) async {
      final sword = _gear(ItemArchetype.oneHandMelee, 2);
      await _pumpCard(tester, item: sword, equipped: true);

      // A word, not a tick mark buried at the end of a row.
      expect(find.text('Worn'), findsOneWidget);
      expect(find.text('iLvl ${sword.itemLevel}'), findsNothing);
    });

    testWidgets('a locked item is dimmed rather than hidden', (tester) async {
      final sword = _gear(ItemArchetype.oneHandMelee, 9);
      await _pumpCard(tester, item: sword, locked: true);

      final opacity = tester.widget<Opacity>(
        find.ancestor(
          of: find.byType(ItemIcon),
          matching: find.byType(Opacity),
        ).first,
      );
      // Visible, so the player can see what they are working toward.
      expect(opacity.opacity, lessThan(1));
      expect(opacity.opacity, greaterThan(0));
      expect(find.byIcon(Icons.lock), findsOneWidget);
    });
  });
}
