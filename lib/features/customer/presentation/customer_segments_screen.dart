import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/color/status_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/network/json_reader.dart';
import '../../../core/style/style.dart';
import '../../../core/utils/file_saver.dart';
import '../../../core/utils/formatters.dart';
import '../../promotion/domain/entities/promotion.dart';
import '../../promotion/domain/repositories/promotion_repository.dart';
import '../data/datasources/customer_api.dart';

/// Nhóm khách của cửa hàng (BE `CustomerSegment`), xét theo đơn đã hoàn thành.
enum CustomerSegment {
  vip('VIP', 'VIP', 'Chi từ 5 triệu hoặc từ 5 đơn', 'Ưu tiên chăm sóc, báo trước hàng mới', StatusTone.brand),
  loyal('LOYAL', 'Thân thiết', 'Từ 2 đơn, mới mua gần đây', 'Giữ liên lạc, mời đánh giá sản phẩm', StatusTone.success),
  fresh('NEW', 'Mới', 'Mới mua một đơn gần đây', 'Cảm ơn và gợi ý sản phẩm hợp để mua lần hai', StatusTone.info),
  atRisk('AT_RISK', 'Sắp rời bỏ', 'Hơn 60 ngày chưa mua lại', 'Nhắn hỏi thăm hoặc tặng mã giảm giá', StatusTone.warning),
  lost('LOST', 'Lâu không mua', 'Hơn 180 ngày chưa mua', 'Chiến dịch mời quay lại khi có khuyến mãi lớn', StatusTone.neutral);

  const CustomerSegment(this.code, this.label, this.rule, this.tip, this.tone);

  final String code;
  final String label;

  /// Điều kiện vào nhóm.
  final String rule;

  /// Gợi ý chăm sóc.
  final String tip;
  final StatusTone tone;

  static CustomerSegment? parse(String? code) {
    for (final s in values) {
      if (s.code == code) return s;
    }
    return null;
  }
}

/// Một khách trong danh sách phân nhóm.
class SegmentedCustomer {
  const SegmentedCustomer({
    required this.customerId,
    required this.fullName,
    required this.orders,
    required this.spent,
    required this.daysSinceLastOrder,
    required this.segment,
    this.phone,
    this.email,
    this.hasAccount = false,
  });

  factory SegmentedCustomer.fromJson(Json json) => SegmentedCustomer(
        customerId: json.integer('customerId'),
        fullName: json.str('fullName', 'Khách hàng'),
        phone: json.strOrNull('phone'),
        email: json.strOrNull('email'),
        hasAccount: json.intOrNull('userId') != null,
        orders: json.integer('orders'),
        spent: json.decimal('spent'),
        daysSinceLastOrder: json.integer('daysSinceLastOrder'),
        segment: CustomerSegment.parse(json.strOrNull('segment')) ?? CustomerSegment.fresh,
      );

  final int customerId;
  final String fullName;
  final String? phone;
  final String? email;
  final bool hasAccount;
  final int orders;
  final double spent;
  final int daysSinceLastOrder;
  final CustomerSegment segment;

  String get lastOrderText => daysSinceLastOrder == 0 ? 'mua hôm nay' : 'mua lần cuối $daysSinceLastOrder ngày trước';
}

/// Kết quả phân nhóm: số khách mỗi nhóm và danh sách (đã lọc).
class CustomerSegments {
  const CustomerSegments({this.counts = const {}, this.customers = const []});

  factory CustomerSegments.fromJson(Json json) {
    final raw = json['counts'];
    return CustomerSegments(
      counts: {
        if (raw is Map)
          for (final entry in raw.entries)
            if (CustomerSegment.parse('${entry.key}') case final segment?) segment: (entry.value as num).toInt(),
      },
      customers: json.listOf('customers', SegmentedCustomer.fromJson),
    );
  }

  final Map<CustomerSegment, int> counts;
  final List<SegmentedCustomer> customers;

  int get total => counts.values.fold(0, (a, b) => a + b);
}

/// Một lần gửi ưu đãi (BE `SegmentCampaignResponse`).
class SegmentOffer {
  const SegmentOffer({required this.segment, required this.message, required this.recipients, this.couponCode, this.sentAt});

  factory SegmentOffer.fromJson(Json json) => SegmentOffer(
        segment: CustomerSegment.parse(json.strOrNull('segment')) ?? CustomerSegment.fresh,
        message: json.str('message'),
        couponCode: json.strOrNull('couponCode'),
        recipients: json.integer('recipients'),
        sentAt: json.dateTime('sentAt'),
      );

  final CustomerSegment segment;
  final String message;
  final String? couponCode;
  final int recipients;
  final DateTime? sentAt;
}

/// Nội dung ưu đãi người dùng nhập trong form.
typedef OfferDraft = ({String message, int? promotionId});

@injectable
class CustomerSegmentsCubit extends LoadCubit<CustomerSegments> {
  CustomerSegmentsCubit(this._api);

  final CustomerApi _api;

  /// Nhóm đang lọc; null = mọi nhóm.
  CustomerSegment? segment;

  @override
  Future<void> load() => guard(() async => (await _api.segments(segment?.code)).parse(CustomerSegments.fromJson));

  /// Gửi ưu đãi cho nhóm đang chọn; trả số khách đã nhận.
  Future<ActionResult<SegmentOffer>> sendOffer(CustomerSegment segment, OfferDraft draft) => runAction(() async =>
      (await _api.sendOffer(segment.code, {
        'message': draft.message,
        if (draft.promotionId != null) 'promotionId': draft.promotionId,
      }))
          .parse(SegmentOffer.fromJson));

  /// Tải Excel nhóm đang chọn; trả tên tệp đã lưu, null khi người dùng huỷ.
  Future<String?> exportExcel() async {
    final response = await _api.exportSegments(segment?.code);
    final bytes = response.data;
    if (bytes.isEmpty) throw const AppException('Không tạo được tệp danh sách khách');
    final name = 'khach-hang${segment == null ? '' : '-${segment!.code.toLowerCase().replaceAll('_', '-')}'}.xlsx';
    return await FileSaver.save(bytes: bytes, fileName: name) ? name : null;
  }

  Future<List<SegmentOffer>> history() async => (await _api.offerHistory()).parseList(SegmentOffer.fromJson);

  Future<void> select(CustomerSegment? value) {
    if (value == segment) return Future.value();
    segment = value;
    return load();
  }
}

/// Phân nhóm khách (chủ / quản lý): VIP, thân thiết, mới, sắp rời bỏ, lâu không mua — kèm gợi ý nên chăm sóc thế nào.
@RoutePage()
class CustomerSegmentsScreen extends StatelessWidget {
  const CustomerSegmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => getIt<CustomerSegmentsCubit>()..load(), child: const _SegmentsView());
  }
}

class _SegmentsView extends StatelessWidget {
  const _SegmentsView();

  Future<void> _sendOffer(BuildContext context, CustomerSegment segment, int count) async {
    final cubit = context.read<CustomerSegmentsCubit>();
    final draft = await AppDialogs.sheet<OfferDraft>(
      context,
      title: 'Gửi ưu đãi cho nhóm ${segment.label}',
      builder: (_) => SegmentOfferForm(segment: segment, customers: count),
    );
    if (draft == null || !context.mounted) return;
    final result = await AppAction.run(context, () => cubit.sendOffer(segment, draft));
    if (result.isSuccess && context.mounted) {
      AppToast.success(context, 'Đã gửi ưu đãi cho ${result.value!.recipients} khách');
    }
  }

  Future<void> _history(BuildContext context) async {
    final cubit = context.read<CustomerSegmentsCubit>();
    await AppDialogs.sheet<void>(
      context,
      title: 'Ưu đãi đã gửi',
      builder: (_) => FutureBuilder<List<SegmentOffer>>(
        future: cubit.history(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return AppInlineError(message: AppException.from(snapshot.error!).message);
          final list = snapshot.data;
          if (list == null) return const Center(child: CircularProgressIndicator(strokeWidth: 2));
          if (list.isEmpty) return Text('Chưa gửi ưu đãi nào.', style: AppTextStyles.bodySmall);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final o in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${o.segment.label} · ${o.recipients} khách · ${Fmt.dateTime(o.sentAt)}',
                        style: AppTextStyles.captionStrong,
                      ),
                      Text(o.message, style: AppTextStyles.bodySmall),
                      if (o.couponCode != null) Text('Mã ${o.couponCode}', style: AppTextStyles.caption),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CustomerSegmentsCubit>();
    return AppPage(
      title: 'Phân nhóm khách',
      actions: [
        IconButton(
          tooltip: 'Tải Excel',
          icon: const Icon(Icons.download_rounded),
          onPressed: () async {
            final result = await AppAction.run<String?>(context, () => runAction(cubit.exportExcel));
            if (result.isSuccess && result.value != null && context.mounted) {
              AppToast.success(context, 'Đã lưu ${result.value}');
            }
          },
        ),
        IconButton(
          tooltip: 'Ưu đãi đã gửi',
          icon: const Icon(Icons.history_rounded),
          onPressed: () => _history(context),
        ),
      ],
      body: BlocBuilder<CustomerSegmentsCubit, LoadState<CustomerSegments>>(
        builder: (context, state) {
          final data = state.data;
          final selected = cubit.segment;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  children: [
                    for (final s in <CustomerSegment?>[null, ...CustomerSegment.values])
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: ChoiceChip(
                          label: Text(s == null
                              ? 'Tất cả${data == null ? '' : ' (${data.total})'}'
                              : '${s.label}${data == null ? '' : ' (${data.counts[s] ?? 0})'}'),
                          selected: selected == s,
                          onSelected: (_) => cubit.select(s),
                        ),
                      ),
                  ],
                ),
              ),
              if (selected != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: NoticeBanner(
                    tone: selected.tone,
                    icon: Icons.lightbulb_outline_rounded,
                    text: '${selected.rule}. Gợi ý: ${selected.tip}.',
                  ),
                ),
              if (selected != null && (data?.counts[selected] ?? 0) > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: AppButton.tonal(
                    label: 'Gửi ưu đãi cho nhóm này',
                    icon: Icons.local_offer_outlined,
                    size: AppButtonSize.medium,
                    onPressed: () => _sendOffer(context, selected, data!.counts[selected] ?? 0),
                  ),
                ),
              Expanded(
                child: LoadStateView<CustomerSegments>(
                  state: state,
                  onRetry: cubit.load,
                  builder: (context, data) => RefreshIndicator(
                    onRefresh: cubit.load,
                    child: data.customers.isEmpty
                        ? ListView(
                            children: [
                              const Gap(AppSpacing.xxl),
                              AppEmptyView(
                                title: selected == null ? 'Chưa có khách mua hàng' : 'Không có khách nhóm ${selected.label}',
                                message: 'Nhóm tính theo các đơn đã hoàn thành ở cửa hàng.',
                                showButton: false,
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, AppSpacing.xl),
                            itemCount: data.customers.length,
                            separatorBuilder: (_, __) => const Gap(AppSpacing.xs),
                            itemBuilder: (context, index) => SegmentedCustomerTile(customer: data.customers[index]),
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Form gửi ưu đãi: lời nhắn (≤ 300 ký tự) và một mã giảm giá đang chạy của cửa hàng (tuỳ chọn).
class SegmentOfferForm extends StatefulWidget {
  const SegmentOfferForm({super.key, required this.segment, required this.customers, this.loadCoupons});

  final CustomerSegment segment;
  final int customers;

  /// Thay cách tải mã (test); mặc định lấy khuyến mãi của cửa hàng, giữ mã đang chạy.
  final Future<List<Promotion>> Function()? loadCoupons;

  @override
  State<SegmentOfferForm> createState() => _SegmentOfferFormState();
}

class _SegmentOfferFormState extends State<SegmentOfferForm> {
  late final _message = TextEditingController(text: _suggestion(widget.segment));
  late final Future<List<Promotion>> _coupons = _load();
  int? _promotionId;

  static String _suggestion(CustomerSegment s) => switch (s) {
        CustomerSegment.vip => 'Cảm ơn bạn luôn đồng hành cùng shop! Shop gửi bạn ưu đãi riêng cho khách VIP.',
        CustomerSegment.loyal => 'Cảm ơn bạn đã quay lại mua hàng! Shop có ưu đãi nhỏ dành cho bạn.',
        CustomerSegment.fresh => 'Cảm ơn bạn đã mua hàng lần đầu! Ghé shop xem thêm mẫu mới nhé.',
        CustomerSegment.atRisk => 'Lâu rồi shop chưa gặp bạn! Shop có ưu đãi chờ bạn quay lại.',
        CustomerSegment.lost => 'Shop nhớ bạn! Nhiều mẫu mới đã về, kèm ưu đãi dành riêng cho bạn.',
      };

  Future<List<Promotion>> _load() async {
    try {
      final all = await (widget.loadCoupons ?? getIt<PromotionRepository>().promotions)();
      final now = DateTime.now();
      return all.where((p) => p.hasCoupon && p.phase(now) == PromotionPhase.running).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Gửi thông báo trong app (kèm push) tới khách có tài khoản trong nhóm — tối đa ${widget.customers} khách. '
          'Mỗi nhóm gửi được một lần mỗi 24 giờ.',
          style: AppTextStyles.bodySmall,
        ),
        const Gap(AppSpacing.sm),
        AppTextField(label: 'Lời nhắn', controller: _message, maxLines: 3, maxLength: 300),
        FutureBuilder<List<Promotion>>(
          future: _coupons,
          builder: (context, snapshot) {
            final coupons = snapshot.data ?? const <Promotion>[];
            if (coupons.isEmpty) {
              return Text(
                snapshot.connectionState == ConnectionState.done
                    ? 'Chưa có mã giảm giá nào đang chạy — chỉ gửi lời nhắn.'
                    : 'Đang tải mã giảm giá…',
                style: AppTextStyles.caption,
              );
            }
            return DropdownButtonFormField<int?>(
              initialValue: _promotionId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Kèm mã giảm giá'),
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('Không kèm mã')),
                for (final c in coupons)
                  DropdownMenuItem<int?>(
                    value: c.id,
                    child: Text('${c.couponCode} · ${c.valueLabel}', overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _promotionId = v),
            );
          },
        ),
        const Gap(AppSpacing.md),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _message,
          builder: (context, value, _) => AppButton(
            label: 'Gửi ưu đãi',
            icon: Icons.send_rounded,
            expand: true,
            onPressed: value.text.trim().isEmpty
                ? null
                : () => Navigator.of(context).pop<OfferDraft>((message: value.text.trim(), promotionId: _promotionId)),
          ),
        ),
      ],
    );
  }
}

/// Thẻ một khách: tên, liên hệ, nhóm, số đơn · tổng chi · lần mua cuối.
class SegmentedCustomerTile extends StatelessWidget {
  const SegmentedCustomerTile({super.key, required this.customer});

  final SegmentedCustomer customer;

  @override
  Widget build(BuildContext context) {
    final contact = [
      if ((customer.phone ?? '').isNotEmpty) customer.phone!,
      if ((customer.email ?? '').isNotEmpty) customer.email!,
    ].join(' · ');
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primarySoft,
            child: Text(Fmt.initials(customer.fullName), style: AppTextStyles.bodyStrong.colored(AppColors.primary)),
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(customer.fullName,
                          style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    const Gap(AppSpacing.xs),
                    StatusBadge(label: customer.segment.label, tone: customer.segment.tone),
                  ],
                ),
                if (contact.isNotEmpty)
                  Text(contact, style: AppTextStyles.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                const Gap(4),
                Text(
                  '${customer.orders} đơn · ${Fmt.money(customer.spent)} · ${customer.lastOrderText}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
