import 'package:flutter_bloc/flutter_bloc.dart';

/// Bỏ qua `emit` sau khi cubit đã đóng, thay vì ném `Bad state: Cannot emit new states after calling close`.
///
/// Gặp khi người dùng rời màn (cubit bị đóng) trong lúc API còn chạy: kết quả về muộn không còn màn nào hiển thị nên
/// bỏ đi là đúng. `LoadCubit` / `PagedCubit` đã tự kiểm tra `isClosed`; cubit viết tay thì thêm `with SafeEmit`.
mixin SafeEmit<S> on BlocBase<S> {
  @override
  void emit(S state) {
    if (isClosed) return;
    super.emit(state);
  }
}
