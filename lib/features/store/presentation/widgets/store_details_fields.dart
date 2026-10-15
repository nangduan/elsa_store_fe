import 'package:flutter/material.dart';

import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/store.dart';

/// Bộ controller cho form thông tin cửa hàng (đăng ký, gửi lại hồ sơ).
class StoreDetailsControllers {
  StoreDetailsControllers([Store? store])
      : storeName = TextEditingController(text: store?.name),
        ownerName = TextEditingController(text: store?.ownerName),
        email = TextEditingController(text: store?.email),
        phone = TextEditingController(text: store?.phone),
        address = TextEditingController(text: store?.address),
        description = TextEditingController(text: store?.description);

  final TextEditingController storeName;
  final TextEditingController ownerName;
  final TextEditingController email;
  final TextEditingController phone;
  final TextEditingController address;
  final TextEditingController description;

  StoreDetails toDetails() => StoreDetails(
        storeName: storeName.text,
        ownerName: ownerName.text,
        email: email.text,
        phone: phone.text,
        address: address.text,
        description: description.text,
      );

  void dispose() {
    storeName.dispose();
    ownerName.dispose();
    email.dispose();
    phone.dispose();
    address.dispose();
    description.dispose();
  }
}

/// Các ô nhập thông tin cửa hàng — dùng trong `Form` của màn cha (cha gọi `validate`).
class StoreDetailsFields extends StatelessWidget {
  const StoreDetailsFields({super.key, required this.controllers});

  final StoreDetailsControllers controllers;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppTextField(
          label: 'Tên cửa hàng',
          controller: controllers.storeName,
          prefixIcon: Icons.storefront_outlined,
          textInputAction: TextInputAction.next,
          validator: (v) => Validators.required(v, 'Tên cửa hàng'),
        ),
        const Gap(AppSpacing.sm),
        AppTextField(
          label: 'Họ tên người đại diện',
          controller: controllers.ownerName,
          prefixIcon: Icons.person_outline_rounded,
          textInputAction: TextInputAction.next,
          validator: (v) => Validators.required(v, 'Họ tên người đại diện'),
        ),
        const Gap(AppSpacing.sm),
        AppTextField(
          label: 'Email liên hệ',
          hint: 'Kết quả xét duyệt sẽ được gửi về email này',
          controller: controllers.email,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.mail_outline_rounded,
          textInputAction: TextInputAction.next,
          validator: Validators.email,
        ),
        const Gap(AppSpacing.sm),
        AppTextField(
          label: 'Số điện thoại',
          controller: controllers.phone,
          keyboardType: TextInputType.phone,
          prefixIcon: Icons.phone_outlined,
          textInputAction: TextInputAction.next,
          validator: Validators.phone,
        ),
        const Gap(AppSpacing.sm),
        AppTextField(
          label: 'Địa chỉ cửa hàng',
          controller: controllers.address,
          prefixIcon: Icons.place_outlined,
          textInputAction: TextInputAction.next,
          validator: (v) => Validators.required(v, 'Địa chỉ'),
        ),
        const Gap(AppSpacing.sm),
        AppTextField(
          label: 'Giới thiệu (không bắt buộc)',
          controller: controllers.description,
          maxLines: 3,
        ),
      ],
    );
  }
}
