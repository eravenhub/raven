import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:raven/hive/boxes.dart';

final blockedWordsProvider = NotifierProvider<ItemsNotifier, List<String>>(() {
  return ItemsNotifier();
});

class ItemsNotifier extends Notifier<List<String>> {
  late Box<String> _box;

  @override
  List<String> build() {
    _initializeBox();
    return [];
  }

  Future<void> _initializeBox() async {
    _box = Hive.box<String>(MyBox.blockedWords);
    state = _box.values.toList();
  }

  Future<void> addItem(String item) async {
    if (item.isEmpty) return;
    await _box.add(item);
    state = [...state, item];
  }

  Future<void> deleteItem(int index) async {
    final key = _box.keyAt(index);
    await _box.delete(key);
    state = [...state]..removeAt(index);
  }

  Future<void> deleteMultipleItems(List<int> indices) async {
    final sortedIndices = indices.toList()..sort((a, b) => b.compareTo(a));

    for (int index in sortedIndices) {
      final key = _box.keyAt(index);
      await _box.delete(key);
    }

    state = [
      for (int i = 0; i < state.length; i++)
        if (!indices.contains(i)) state[i],
    ];
  }

  Future<void> clearAll() async {
    await _box.clear();
    state = [];
  }
}
