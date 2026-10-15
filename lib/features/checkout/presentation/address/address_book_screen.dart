import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/color/color.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../../../core/text/text.dart';
import '../../domain/entities/checkout.dart';
import '../../domain/usecases/checkout_usecases.dart';

@injectable
class AddressBookCubit extends LoadCubit<List<ShippingAddress>> {
  AddressBookCubit(this._get, this._save, this._delete);

  final GetAddresses _get;
  final SaveAddress _save;
  final DeleteAddress _delete;

  @override
  Future<void> load() => guard(_get.call);

  Future<ActionResult<ShippingAddress>> makeDefault(ShippingAddress address) async {
    final result = await runAction(() => _save(address.copyWith(isDefault: true)));
    if (result.isSuccess) await load();
    return result;
  }

  Future<ActionResult<void>> delete(ShippingAddress address) async {
    final result = await runAction(() => _delete(address.id!));
    if (result.isSuccess) await load();
    return result;
  }
}

/// Sổ địa chỉ giao hàng. Ở chế độ chọn ([selecting]) chạm một địa chỉ để trả về màn đặt hàng.
@RoutePage()
class AddressBookScreen extends StatelessWidget {
  const AddressBookScreen({super.key, this.selecting = false, this.selectedId});

  final bool selecting;
  final int? selectedId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AddressBookCubit>()..load(),
      child: _AddressBookView(selecting: selecting, selectedId: selectedId),
    );
  }
}

class _AddressBookView extends StatelessWidget {
  const _AddressBookView({required this.selecting, this.selectedId});

  final bool selecting;
  final int? selectedId;

  Future<void> _edit(BuildContext context, [ShippingAddress? address]) async {
    final saved = await context.router.push<ShippingAddress>(AddressFormRoute(initial: address));
    if (saved == null || !context.mounted) return;
    await context.read<AddressBookCubit>().load();
    // Vừa thêm địa chỉ trong lúc chọn: dùng luôn địa chỉ đó.
    if (selecting && address == null && context.mounted) await context.router.maybePop(saved);
  }

  Future<void> _actions(BuildContext context, ShippingAddress address) async {
    final cubit = context.read<AddressBookCubit>();
    final choice = await AppDialogs.choose<String>(
      context,
      title: address.fullName,
      choices: [
        AppChoice(value: 'edit', label: CheckoutStrings.editAddress, icon: Icons.edit_outlined),
        if (!address.isDefault)
          AppChoice(value: 'default', label: CheckoutStrings.setDefault, icon: Icons.star_outline_rounded),
        AppChoice(
          value: 'delete',
          label: CheckoutStrings.deleteAddress,
          icon: Icons.delete_outline_rounded,
          destructive: true,
        ),
      ],
    );
    if (!context.mounted || choice == null) return;
    switch (choice) {
      case 'edit':
        await _edit(context, address);
      case 'default':
        await AppAction.run(context, () => cubit.makeDefault(address));
      case 'delete':
        final ok = await AppDialogs.confirm(
          context,
          title: CheckoutStrings.deleteAddress,
          message: CheckoutStrings.deleteAddressConfirm,
          confirmLabel: AppStrings.delete,
          destructive: true,
          icon: Icons.delete_outline_rounded,
        );
        if (ok && context.mounted) {
          await AppAction.run(context, () => cubit.delete(address), successMessage: CheckoutStrings.addressDeleted);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddressBookCubit>();
    return AppPage(
      title: CheckoutStrings.addressBook,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text(CheckoutStrings.addAddress),
      ),
      body: BlocBuilder<AddressBookCubit, LoadState<List<ShippingAddress>>>(
        builder: (context, state) => LoadStateView<List<ShippingAddress>>(
          state: state,
          onRetry: cubit.load,
          isEmpty: (list) => list.isEmpty,
          empty: AppEmptyView(
            icon: Icons.location_off_outlined,
            title: CheckoutStrings.emptyAddressBook,
            message: CheckoutStrings.emptyAddressBookHint,
            onAdd: () => _edit(context),
            addLabel: CheckoutStrings.addAddress,
          ),
          builder: (context, list) => RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 96),
              itemCount: list.length,
              separatorBuilder: (_, __) => const Gap(AppSpacing.sm),
              itemBuilder: (context, i) {
                final address = list[i];
                return AddressTile(
                  address: address,
                  selected: selecting && address.id == selectedId,
                  onTap: selecting ? () => context.router.maybePop(address) : () => _actions(context, address),
                  onMore: () => _actions(context, address),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Một địa chỉ trong sổ (dùng ở sổ địa chỉ và thẻ "Giao tới" của màn đặt hàng).
class AddressTile extends StatelessWidget {
  const AddressTile({super.key, required this.address, this.selected = false, this.onTap, this.onMore});

  final ShippingAddress address;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      borderColor: selected ? AppColors.primary : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            selected ? Icons.radio_button_checked_rounded : Icons.place_outlined,
            color: selected ? AppColors.primary : AppColors.inkSecondary,
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(address.fullName, style: AppTextStyles.bodyStrong),
                    Text(address.phone, style: AppTextStyles.bodySmall),
                    if (address.isDefault)
                      const StatusBadge(label: CheckoutStrings.defaultLabel, tone: StatusTone.brand),
                  ],
                ),
                const Gap(2),
                Text(address.fullAddress, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          if (onMore != null)
            IconButton(
              onPressed: onMore,
              icon: const Icon(Icons.more_vert_rounded, color: AppColors.inkTertiary),
              tooltip: CheckoutStrings.editAddress,
            ),
        ],
      ),
    );
  }
}
