import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/color/app_colors.dart';
import '../../../../core/color/status_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/network/app_exception.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/file_saver.dart';
import '../../data/product_import.dart';

/// Nhập sản phẩm hàng loạt từ Excel (chủ / quản lý): tải tệp mẫu → chọn tệp (tự xem trước, báo lỗi theo dòng) → nhập.
/// Trả `true` khi đã nhập để màn quản lý sản phẩm tải lại.
@RoutePage()
class ProductImportScreen extends StatefulWidget {
  const ProductImportScreen({super.key});

  @override
  State<ProductImportScreen> createState() => _ProductImportScreenState();
}

class _ProductImportScreenState extends State<ProductImportScreen> {
  final _repository = getIt<ProductImportRepository>();
  PickedSpreadsheet? _file;
  ProductImportResult? _preview;
  bool _busy = false;

  Future<void> _downloadTemplate() async {
    setState(() => _busy = true);
    try {
      final bytes = await _repository.template();
      final saved = await FileSaver.save(bytes: bytes, fileName: 'mau-nhap-san-pham.xlsx');
      if (!mounted) return;
      saved ? AppToast.success(context, 'Đã lưu mau-nhap-san-pham.xlsx') : AppToast.info(context, 'Đã huỷ lưu tệp');
    } catch (error) {
      if (mounted) AppToast.error(context, AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pick() async {
    final file = await getIt<SpreadsheetPicker>().pick();
    if (file == null || !mounted) return;
    setState(() {
      _file = file;
      _preview = null;
      _busy = true;
    });
    try {
      final preview = await _repository.upload(bytes: file.bytes, fileName: file.name, dryRun: true);
      if (mounted) setState(() => _preview = preview);
    } catch (error) {
      if (mounted) AppToast.error(context, AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _apply() async {
    final file = _file;
    if (file == null) return;
    final result = await AppAction.run(
      context,
      () => runAction(() => _repository.upload(bytes: file.bytes, fileName: file.name, dryRun: false)),
    );
    final done = result.value;
    if (!mounted || done == null) return;
    if (done.applied) {
      AppToast.success(context, 'Đã nhập ${done.productsCreated} sản phẩm mới, ${done.variantsCreated} phân loại');
      // Navigator thay vì context.router: auto_route vẫn nhận kết quả của push<bool>, mở được cả ngoài router (test).
      await Navigator.of(context).maybePop(true);
    } else {
      // Dữ liệu đổi giữa lúc xem trước và lúc nhập (ví dụ SKU vừa được tạo ở máy khác).
      setState(() => _preview = done);
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    return AppPage(
      title: 'Nhập sản phẩm từ Excel',
      body: ListView(
        padding: AppSpacing.page,
        children: [
          _StepCard(
            number: 1,
            title: 'Tải tệp mẫu',
            text: 'Mỗi dòng là một phân loại; các dòng cùng tên gộp thành một sản phẩm. Sheet "Hướng dẫn" ghi ý nghĩa từng '
                'cột và danh mục đang có.',
            action: AppButton.secondary(
              label: 'Tải tệp mẫu',
              icon: Icons.download_rounded,
              onPressed: _busy ? null : _downloadTemplate,
            ),
          ),
          const Gap(AppSpacing.sm),
          _StepCard(
            number: 2,
            title: 'Chọn tệp đã điền',
            text: _file == null ? 'Tệp .xlsx, tối đa 500 dòng. App kiểm tra trước, chưa ghi gì.' : 'Đã chọn: ${_file!.name}',
            action: AppButton.secondary(
              label: _file == null ? 'Chọn tệp Excel' : 'Chọn tệp khác',
              icon: Icons.upload_file_rounded,
              loading: _busy && _file != null && preview == null,
              onPressed: _busy ? null : _pick,
            ),
          ),
          if (preview != null) ...[
            const Gap(AppSpacing.sm),
            if (preview.ok) _Summary(result: preview) else _Errors(result: preview),
          ],
          if (preview != null && preview.ok) ...[
            const Gap(AppSpacing.md),
            AppButton(
              label: 'Nhập vào cửa hàng',
              icon: Icons.playlist_add_check_rounded,
              expand: true,
              onPressed: _busy ? null : _apply,
            ),
          ],
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.number, required this.title, required this.text, required this.action});

  final int number;
  final String title;
  final String text;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: AppColors.primarySoft,
                child: Text('$number', style: AppTextStyles.captionStrong.colored(AppColors.primary)),
              ),
              const Gap(AppSpacing.xs),
              Expanded(child: Text(title, style: AppTextStyles.subtitle)),
            ],
          ),
          const Gap(AppSpacing.xs),
          Text(text, style: AppTextStyles.bodySmall),
          const Gap(AppSpacing.sm),
          action,
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.result});

  final ProductImportResult result;

  @override
  Widget build(BuildContext context) {
    return NoticeBanner(
      tone: StatusTone.success,
      icon: Icons.check_circle_outline_rounded,
      text: [
        'Tệp hợp lệ (${result.rows} dòng). Khi nhập sẽ:',
        '• Tạo ${result.productsCreated} sản phẩm mới',
        if (result.productsExtended > 0) '• Thêm phân loại cho ${result.productsExtended} sản phẩm đã có',
        '• Thêm ${result.variantsCreated} phân loại',
        if (result.stockTracked > 0) '• Bắt đầu theo dõi kho cho ${result.stockTracked} phân loại',
      ].join('\n'),
    );
  }
}

class _Errors extends StatelessWidget {
  const _Errors({required this.result});

  final ProductImportResult result;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NoticeBanner(
            tone: StatusTone.danger,
            icon: Icons.error_outline_rounded,
            text: 'Có ${result.errors.length} dòng cần sửa — chưa nhập gì. Sửa trong Excel rồi chọn lại tệp.',
          ),
          const Gap(AppSpacing.sm),
          for (final (row, message) in result.errors.take(50))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 64, child: Text('Dòng $row', style: AppTextStyles.captionStrong)),
                  Expanded(child: Text(message, style: AppTextStyles.bodySmall)),
                ],
              ),
            ),
          if (result.errors.length > 50)
            Text('… và ${result.errors.length - 50} dòng khác', style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
