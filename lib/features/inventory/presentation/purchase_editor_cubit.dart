import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/network/app_exception.dart';
import '../domain/entities/inventory.dart';
import '../domain/usecases/inventory_usecases.dart';

class PurchaseEditorState extends Equatable {
  const PurchaseEditorState({
    this.status = ViewStatus.initial,
    this.error,
    this.suppliers = const [],
    this.supplierId,
    this.note = '',
    this.lines = const [],
    this.saving = false,
  });

  final ViewStatus status;
  final String? error;
  final List<SupplierOption> suppliers;
  final int? supplierId;
  final String note;
  final List<PurchaseLine> lines;
  final bool saving;

  PurchaseDraft get draft => PurchaseDraft(supplierId: supplierId, note: note, lines: lines);

  SupplierOption? get supplier => suppliers.where((s) => s.id == supplierId).firstOrNull;

  bool get canSave => lines.isNotEmpty && lines.every((l) => l.quantity > 0 && l.unitPrice >= 0) && !saving;

  PurchaseEditorState copyWith({
    ViewStatus? status,
    String? error,
    List<SupplierOption>? suppliers,
    int? Function()? supplierId,
    String? note,
    List<PurchaseLine>? lines,
    bool? saving,
  }) =>
      PurchaseEditorState(
        status: status ?? this.status,
        error: error ?? this.error,
        suppliers: suppliers ?? this.suppliers,
        supplierId: supplierId == null ? this.supplierId : supplierId(),
        note: note ?? this.note,
        lines: lines ?? this.lines,
        saving: saving ?? this.saving,
      );

  @override
  List<Object?> get props => [status, error, suppliers, supplierId, note, lines, saving];
}

/// Soạn phiếu nhập nháp: chọn nhà cung cấp, thêm biến thể từ kho, sửa số lượng / giá nhập rồi lưu.
@injectable
class PurchaseEditorCubit extends Cubit<PurchaseEditorState> {
  PurchaseEditorCubit(this._suppliers, this._get, this._save) : super(const PurchaseEditorState());

  final GetSupplierOptions _suppliers;
  final GetPurchaseOrder _get;
  final SavePurchaseOrder _save;

  /// Phiếu đang sửa; `null` = tạo mới.
  int? id;

  PurchaseEditorCubit init({int? id}) {
    this.id = id;
    return this;
  }

  bool get editing => id != null;

  Future<void> load() async {
    emit(state.copyWith(status: ViewStatus.loading));
    try {
      final suppliers = await _suppliers();
      final existing = id == null ? null : await _get(id!);
      if (isClosed) return;
      emit(state.copyWith(
        status: ViewStatus.success,
        suppliers: suppliers,
        supplierId: () => existing?.supplierId,
        note: existing?.note ?? '',
        lines: existing?.lines ?? const [],
      ));
    } catch (error) {
      if (!isClosed) emit(state.copyWith(status: ViewStatus.failure, error: AppException.from(error).message));
    }
  }

  void selectSupplier(int? supplierId) => emit(state.copyWith(supplierId: () => supplierId));

  void setNote(String note) => emit(state.copyWith(note: note));

  /// Thêm biến thể; đã có trong phiếu thì tăng số lượng thêm 1.
  void addItem(StockItem item) {
    final exists = state.lines.any((l) => l.variantId == item.variantId);
    emit(state.copyWith(
      lines: exists
          ? [
              for (final l in state.lines)
                l.variantId == item.variantId ? l.copyWith(quantity: l.quantity + 1) : l,
            ]
          : [...state.lines, PurchaseLine.fromStock(item)],
    ));
  }

  void setQuantity(int variantId, int quantity) => _update(variantId, (l) => l.copyWith(quantity: quantity));

  void setUnitPrice(int variantId, double price) => _update(variantId, (l) => l.copyWith(unitPrice: price));

  void remove(int variantId) =>
      emit(state.copyWith(lines: state.lines.where((l) => l.variantId != variantId).toList()));

  void _update(int variantId, PurchaseLine Function(PurchaseLine) change) => emit(state.copyWith(
        lines: [for (final l in state.lines) l.variantId == variantId ? change(l) : l],
      ));

  Future<ActionResult<PurchaseOrder>> save() async {
    if (!state.canSave) return const ActionResult.failure('Thêm ít nhất một sản phẩm với số lượng lớn hơn 0');
    emit(state.copyWith(saving: true));
    final result = await runAction(() => _save(state.draft, id: id));
    if (!isClosed) emit(state.copyWith(saving: false));
    return result;
  }
}
