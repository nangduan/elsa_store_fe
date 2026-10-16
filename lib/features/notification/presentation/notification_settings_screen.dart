import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/style/style.dart';
import '../domain/entities/notification_setting.dart';
import '../domain/repositories/notification_repository.dart';

/// Các nhóm thông báo tài khoản này tắt được; bật / tắt cập nhật ngay, lỗi thì trả lại như cũ.
@injectable
class NotificationSettingsCubit extends LoadCubit<List<NotificationSetting>> {
  NotificationSettingsCubit(this._repository);

  final NotificationRepository _repository;

  @override
  Future<void> load() => guard(_repository.settings);

  Future<ActionResult<List<NotificationSetting>>> toggle(NotificationGroup group, bool enabled) async {
    final before = state.data;
    if (before != null) {
      emit(state.toSuccess([for (final s in before) s.group == group ? s.withEnabled(enabled) : s]));
    }
    final result = await runAction(() => _repository.updateSetting(group, enabled: enabled));
    if (!isClosed) {
      if (result.isSuccess) {
        emit(state.toSuccess(result.value!));
      } else if (before != null) {
        emit(state.toSuccess(before));
      }
    }
    return result;
  }
}

@RoutePage()
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<NotificationSettingsCubit>()..load(),
      child: AppPage(
        title: 'Tuỳ chọn thông báo',
        body: BlocBuilder<NotificationSettingsCubit, LoadState<List<NotificationSetting>>>(
          builder: (context, state) => LoadStateView<List<NotificationSetting>>(
            state: state,
            onRetry: context.read<NotificationSettingsCubit>().load,
            isEmpty: (items) => items.isEmpty,
            empty: const AppEmptyView(
              title: 'Không có tuỳ chọn nào',
              message: 'Tài khoản này luôn nhận đủ thông báo cần thiết.',
              showButton: false,
            ),
            builder: (context, items) => ListView(
              padding: AppSpacing.page,
              children: [
                Text(
                  'Thông báo về đơn hàng, thanh toán và trả hàng luôn được gửi để bạn không bỏ lỡ việc quan trọng.',
                  style: AppTextStyles.bodySmall,
                ),
                const Gap(AppSpacing.sm),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0) const Divider(height: 1, indent: AppSpacing.md),
                        SwitchListTile(
                          value: items[i].enabled,
                          title: Text(items[i].group.label),
                          subtitle: Text(items[i].group.description),
                          onChanged: (on) => AppAction.run(
                            context,
                            () => context.read<NotificationSettingsCubit>().toggle(items[i].group, on),
                            blocking: false,
                          ),
                        ),
                      ],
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
