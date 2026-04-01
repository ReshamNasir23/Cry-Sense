import 'package:cry_sense/features/history/domain/entities/history_item.dart';
import 'package:cry_sense/features/history/domain/usecases/delete_history_item_usecase.dart';
import 'package:cry_sense/features/history/domain/usecases/fetch_history_items_usecase.dart';
import 'package:flutter/foundation.dart';

class HistoryProvider extends ChangeNotifier {
  HistoryProvider(this._fetchUseCase, this._deleteUseCase);

  final FetchHistoryItemsUseCase _fetchUseCase;
  final DeleteHistoryItemUseCase _deleteUseCase;

  List<HistoryItem> _items = const [];
  bool _isLoading = false;
  String _query = '';

  List<HistoryItem> get items {
    if (_query.isEmpty) {
      return _items;
    }
    return _items
        .where((e) => e.category.toLowerCase().contains(_query.toLowerCase()))
        .toList(growable: false);
  }

  bool get isLoading => _isLoading;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      _items = await _fetchUseCase();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> delete(String id) async {
    await _deleteUseCase(id);
    await load();
  }

  void setFilter(String query) {
    _query = query;
    notifyListeners();
  }
}
