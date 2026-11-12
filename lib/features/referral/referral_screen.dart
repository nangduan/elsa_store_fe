import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../core/bloc/load_state.dart';
import '../../core/color/app_colors.dart';
import '../../core/component/component.dart';
import '../../core/di/injector.dart';
import '../../core/style/style.dart';
import '../../core/utils/formatters.dart';
import 'referral.dart';

@injectable
class ReferralCubit extends LoadCubit<Referral> {
  ReferralCubit(this._repository);

  final ReferralRepository _repository;

  @override
  Future<void> load() => guard(_repository.mine);

  Future<ActionResult<Referral>> apply(String code) async {
    final result = await runAction(() => _repository.apply(code));
    if (result.isSuccess && !isClosed) emit(state.toSuccess(result.value!));
    return result;
  }
}

/// "Mời bạn bè": mã giới thiệu, sao chép lời mời, kết quả mời, nhập mã của bạn bè (7 ngày đầu).
@RoutePage()
class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key});

  /// Lời mời dán vào Zalo / Messenger.
  static String invitation(Referral r) =>
      'Mình đang mua sắm ở Elsa Store. Nhập mã ${r.code} khi đăng ký để nhận ${Fmt.number(r.friendReward)} xu '
      'cho đơn đầu tiên nhé!';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ReferralCubit>()..load(),
      child: BlocBuilder<ReferralCubit, LoadState<Referral>>(
        builder: (context, state) => AppPage(
          title: 'Mời bạn bè',
          body: LoadStateView<Referral>(
            state: state,
            onRetry: context.read<ReferralCubit>().load,
            builder: (context, r) => RefreshIndicator(
              onRefresh: context.read<ReferralCubit>().load,
              child: ListView(
                padding: AppSpacing.page,
                children: [
                  _CodeCard(referral: r),
                  const Gap(AppSpacing.sm),
                  AppCard(
                    child: Row(
                      children: [
                        Expanded(child: _Stat(label: 'Đã mời', value: Fmt.number(r.invited))),
                        Expanded(child: _Stat(label: 'Đã mua hàng', value: Fmt.number(r.rewarded))),
                        Expanded(child: _Stat(label: 'Xu đã nhận', value: Fmt.number(r.coinsEarned))),
                      ],
                    ),
                  ),
                  const Gap(AppSpacing.sm),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Cách nhận thưởng', style: AppTextStyles.subtitle),
                        const Gap(AppSpacing.xs),
                        _Step(number: 1, text: 'Gửi mã cho bạn bè chưa có tài khoản Elsa Store.'),
                        _Step(number: 2, text: 'Bạn ấy nhập mã khi đăng ký (hoặc trong 7 ngày đầu).'),
                        _Step(
                          number: 3,
                          text: 'Khi bạn ấy hoàn thành đơn đầu tiên từ ${Fmt.money(r.minOrderValue)}: bạn nhận '
                              '${Fmt.number(r.referrerReward)}\u00A0xu, bạn ấy nhận ${Fmt.number(r.friendReward)}\u00A0xu.',
                        ),
                      ],
                    ),
                  ),
                  if (r.referredBy != null) ...[
                    const Gap(AppSpacing.sm),
                    NoticeBanner(text: 'Bạn được ${r.referredBy} giới thiệu.', icon: Icons.favorite_outline_rounded),
                  ] else if (r.canApply) ...[
                    const Gap(AppSpacing.sm),
                    const _ApplyCard(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.referral});

  final Referral referral;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          const Icon(Icons.card_giftcard_rounded, size: 40, color: AppColors.primary),
          const Gap(AppSpacing.xs),
          Text(
            'Mời bạn bè, cùng nhận xu',
            style: AppTextStyles.title,
            textAlign: TextAlign.center,
          ),
          const Gap(AppSpacing.xxs),
          Text(
            'Mỗi bạn mua hàng thành công, bạn nhận ${Fmt.number(referral.referrerReward)}\u00A0xu.',
            style: AppTextStyles.bodySmall,
            textAlign: TextAlign.center,
          ),
          const Gap(AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: SelectableText(
              referral.code,
              style: AppTextStyles.title.copyWith(letterSpacing: 6, color: AppColors.primaryDark),
            ),
          ),
          const Gap(AppSpacing.md),
          AppButton(
            label: 'Sao chép lời mời',
            icon: Icons.copy_rounded,
            expand: true,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: ReferralScreen.invitation(referral)));
              if (context.mounted) AppToast.success(context, 'Đã sao chép lời mời — dán vào tin nhắn để gửi bạn bè');
            },
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.title),
        Text(label, style: AppTextStyles.caption, textAlign: TextAlign.center),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 11,
            backgroundColor: AppColors.primarySoft,
            child: Text('$number', style: AppTextStyles.captionStrong.colored(AppColors.primary)),
          ),
          const Gap(AppSpacing.xs),
          Expanded(child: Text(text, style: AppTextStyles.bodySmall)),
        ],
      ),
    );
  }
}

/// Nhập mã của bạn bè khi lúc đăng ký quên nhập.
class _ApplyCard extends StatefulWidget {
  const _ApplyCard();

  @override
  State<_ApplyCard> createState() => _ApplyCardState();
}

class _ApplyCardState extends State<_ApplyCard> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final cubit = context.read<ReferralCubit>();
    await AppAction.run(context, () => cubit.apply(_code.text), successMessage: 'Đã nhập mã giới thiệu');
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Có mã của bạn bè?', style: AppTextStyles.subtitle),
          const Gap(AppSpacing.xxs),
          Text('Nhập trong 7 ngày đầu, trước khi có đơn hoàn thành.', style: AppTextStyles.bodySmall),
          const Gap(AppSpacing.sm),
          AppTextField(
            label: 'Mã giới thiệu',
            controller: _code,
            maxLength: 20,
            inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
            onChanged: (_) => setState(() {}),
          ),
          const Gap(AppSpacing.xs),
          AppButton.secondary(
            label: 'Áp dụng mã',
            icon: Icons.check_rounded,
            onPressed: _code.text.trim().isEmpty ? null : _apply,
          ),
        ],
      ),
    );
  }
}
