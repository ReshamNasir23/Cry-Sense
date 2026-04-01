import 'package:cry_sense/features/parenting_tips/domain/entities/parenting_tip.dart';
import 'package:cry_sense/features/parenting_tips/domain/usecases/fetch_parenting_tips_usecase.dart';
import 'package:flutter/foundation.dart';

class TipsProvider extends ChangeNotifier {
  TipsProvider(this._fetchUseCase);

  final FetchParentingTipsUseCase _fetchUseCase;

  List<ParentingTip> _tips = const [];
  bool _isLoading = false;

  List<ParentingTip> get tips => _tips;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      _tips = await _fetchUseCase();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
