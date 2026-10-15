import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/style/style.dart';
import '../domain/entities/store.dart';
import '../domain/usecases/store_usecases.dart';
import 'widgets/store_details_fields.dart';

/// Chủ cửa hàng sửa hồ sơ (đang chờ duyệt hoặc bị từ chối) rồi gửi lại. Trả về cửa hàng đã cập nhật.
@RoutePage()
class StoreResubmitScreen extends StatefulWidget {
  const StoreResubmitScreen({super.key, required this.store});

  final Store store;

  @override
  State<StoreResubmitScreen> createState() => _StoreResubmitScreenState();
}

class _StoreResubmitScreenState extends State<StoreResubmitScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _details = StoreDetailsControllers(widget.store);
  bool _submitting = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _submitting) return;
    setState(() => _submitting = true);
    try {
      final store = await getIt<ResubmitStore>()(_details.toDetails());
      if (!mounted) return;
      AppToast.success(context, 'Đã gửi lại hồ sơ');
      await context.router.maybePop(store);
    } catch (error) {
      if (mounted) AppToast.error(context, AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rejected = widget.store.isRejected && (widget.store.rejectionReason ?? '').isNotEmpty;
    return AppPage(
      title: 'Cập nhật hồ sơ',
      body: Form(
        key: _formKey,
        child: ListView(
          padding: AppSpacing.page,
          children: [
            if (rejected) ...[
              AppCard(
                color: Colors.red.shade50,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Lý do từ chối', style: AppTextStyles.captionStrong),
                    const Gap(2),
                    Text(widget.store.rejectionReason!, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
              const Gap(AppSpacing.md),
            ],
            StoreDetailsFields(controllers: _details),
            const Gap(AppSpacing.xl),
            AppButton(
              label: 'Gửi lại để xét duyệt',
              icon: Icons.send_rounded,
              loading: _submitting,
              expand: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
