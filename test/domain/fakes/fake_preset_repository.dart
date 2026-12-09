import 'package:multi_timer/domain/entities/preset.dart';
import 'package:multi_timer/domain/repositories/preset_repository.dart';

class FakePresetRepository implements PresetRepository {
  final List<PresetEntity> presets = [];
  int _nextId = 1;

  // Quando preenchido, insert, update e delete lançam este erro.
  Object? error;

  @override
  Future<List<PresetEntity>> getAll() async {
    return List.of(presets)..sort((a, b) => a.position.compareTo(b.position));
  }

  @override
  Future<PresetEntity?> getById(int id) async {
    for (final preset in presets) {
      if (preset.id == id) return preset;
    }
    return null;
  }

  @override
  Future<PresetEntity> insert(PresetEntity preset) async {
    _throwIfFailing();
    final inserted = preset.copyWith(id: _nextId++);
    presets.add(inserted);
    return inserted;
  }

  @override
  Future<void> update(PresetEntity preset) async {
    _throwIfFailing();
    final index = presets.indexWhere((item) => item.id == preset.id);
    if (index == -1) {
      throw StateError('Preset ${preset.id} não existe no repositório fake.');
    }
    presets[index] = preset;
  }

  @override
  Future<void> delete(int id) async {
    _throwIfFailing();
    presets.removeWhere((preset) => preset.id == id);
  }

  @override
  Future<void> reorder(List<PresetEntity> reordered) async {
    for (var i = 0; i < reordered.length; i++) {
      final index = presets.indexWhere((item) => item.id == reordered[i].id);
      if (index != -1) presets[index] = presets[index].copyWith(position: i);
    }
  }

  void _throwIfFailing() {
    final failure = error;
    if (failure != null) throw failure;
  }
}
