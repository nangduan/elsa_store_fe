import 'package:auto_route/auto_route.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/color/app_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/style/style.dart';
import '../../../core/text/ai_strings.dart';
import '../../chat/presentation/chat/message_bubble.dart';
import '../domain/entities/ai.dart';
import '../domain/usecases/ai_usecases.dart';

class ShoppingAssistantState extends Equatable {
  const ShoppingAssistantState({this.turns = const [], this.sending = false});

  /// Cũ nhất trước. Giữ trên máy: máy chủ không lưu cuộc trò chuyện với trợ lý mua sắm.
  final List<AiTurn> turns;
  final bool sending;

  @override
  List<Object?> get props => [turns, sending];
}

/// Trợ lý mua sắm Elsa: gửi câu hỏi kèm vài lượt gần nhất, nhận lời tư vấn và thẻ sản phẩm thật.
@injectable
class ShoppingAssistantCubit extends Cubit<ShoppingAssistantState> {
  ShoppingAssistantCubit(this._ask) : super(const ShoppingAssistantState());

  final AskShoppingAssistant _ask;

  Future<void> ask(String text) async {
    final question = text.trim();
    if (question.isEmpty || state.sending) return;
    // Lịch sử gửi lên là các lượt đã có, chưa gồm câu hỏi mới (máy chủ ghép câu hỏi vào cuối).
    final history = state.turns;
    emit(ShoppingAssistantState(
      turns: [...history, AiTurn(fromUser: true, content: question)],
      sending: true,
    ));
    try {
      final answer = await _ask(question, history);
      if (isClosed) return;
      emit(ShoppingAssistantState(
        turns: [...state.turns, AiTurn(fromUser: false, content: answer.content, products: answer.products)],
      ));
    } catch (error) {
      if (isClosed) return;
      emit(ShoppingAssistantState(
        turns: [
          ...state.turns,
          AiTurn(fromUser: false, content: AppException.from(error).message, failed: true),
        ],
      ));
    }
  }

  void reset() => emit(const ShoppingAssistantState());
}

@RoutePage()
class ShoppingAssistantScreen extends StatelessWidget {
  const ShoppingAssistantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ShoppingAssistantCubit>(),
      child: const _AssistantView(),
    );
  }
}

class _AssistantView extends StatefulWidget {
  const _AssistantView();

  @override
  State<_AssistantView> createState() => _AssistantViewState();
}

class _AssistantViewState extends State<_AssistantView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send([String? text]) {
    final value = (text ?? _controller.text).trim();
    if (value.isEmpty) return;
    context.read<ShoppingAssistantCubit>().ask(value);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShoppingAssistantCubit, ShoppingAssistantState>(
      builder: (context, state) => AppPage(
        title: AiStrings.shoppingTitle,
        actions: [
          if (state.turns.isNotEmpty)
            IconButton(
              tooltip: AiStrings.newChat,
              onPressed: context.read<ShoppingAssistantCubit>().reset,
              icon: const Icon(Icons.add_comment_outlined),
            ),
        ],
        body: Column(
          children: [
            Expanded(child: state.turns.isEmpty ? _Intro(onPick: _send) : _Turns(state: state)),
            _Composer(controller: _controller, enabled: !state.sending, onSend: _send),
          ],
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.page,
      children: [
        const Gap(AppSpacing.lg),
        const Center(child: Icon(Icons.auto_awesome_rounded, size: 44, color: AppColors.accent)),
        const Gap(AppSpacing.md),
        Text(AiStrings.shoppingTitle, textAlign: TextAlign.center, style: AppTextStyles.title),
        const Gap(AppSpacing.xs),
        Text(AiStrings.shoppingIntro, textAlign: TextAlign.center, style: AppTextStyles.bodySmall),
        const Gap(AppSpacing.lg),
        Text(AiStrings.examplesTitle, textAlign: TextAlign.center, style: AppTextStyles.captionStrong),
        const Gap(AppSpacing.xs),
        for (final example in AiStrings.examples) ...[
          Center(
            child: ActionChip(
              label: Text(example),
              avatar: const Icon(Icons.auto_awesome_rounded, size: 16, color: AppColors.accent),
              onPressed: () => onPick(example),
            ),
          ),
          const Gap(AppSpacing.xs),
        ],
        const Gap(AppSpacing.md),
        Text(AiStrings.disclaimer, textAlign: TextAlign.center, style: AppTextStyles.caption),
      ],
    );
  }
}

class _Turns extends StatelessWidget {
  const _Turns({required this.state});

  final ShoppingAssistantState state;

  @override
  Widget build(BuildContext context) {
    final turns = state.turns.reversed.toList();
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      itemCount: turns.length + (state.sending ? 1 : 0),
      itemBuilder: (context, index) {
        if (state.sending && index == 0) return const _Thinking();
        final turn = turns[index - (state.sending ? 1 : 0)];
        return MessageBubble(
          content: turn.content,
          mine: turn.fromUser,
          products: turn.products,
          aiGenerated: !turn.fromUser && !turn.failed,
          failed: turn.failed,
          senderLabel: !turn.fromUser && !turn.failed ? AiStrings.assistantName : null,
        );
      },
    );
  }
}

class _Thinking extends StatelessWidget {
  const _Thinking();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.accentSoft,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 1.8, color: AppColors.accent),
              ),
              const SizedBox(width: 8),
              Text(AiStrings.thinking, style: AppTextStyles.bodySmall.colored(AppColors.accent)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({required this.controller, required this.enabled, required this.onSend});

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.lineSoft)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    enabled: enabled,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 500,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => onSend(),
                    style: AppTextStyles.body,
                    decoration: const InputDecoration(
                      hintText: AiStrings.shoppingHint,
                      isDense: true,
                      counterText: '',
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                  ),
                ),
                const Gap(AppSpacing.xs),
                IconButton.filled(
                  tooltip: 'Gửi',
                  onPressed: !enabled || value.text.trim().isEmpty ? null : onSend,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
