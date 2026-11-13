import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/color/status_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/network/json_reader.dart';
import '../../../core/style/style.dart';
import '../../../core/utils/formatters.dart';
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

@injectable
class CustomerSegmentsCubit extends LoadCubit<CustomerSegments> {
  CustomerSegmentsCubit(this._api);

  final CustomerApi _api;

  /// Nhóm đang lọc; null = mọi nhóm.
  CustomerSegment? segment;

  @override
  Future<void> load() => guard(() async => (await _api.segments(segment?.code)).parse(CustomerSegments.fromJson));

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

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CustomerSegmentsCubit>();
    return AppPage(
      title: 'Phân nhóm khách',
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
