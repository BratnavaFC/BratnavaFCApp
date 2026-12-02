import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

enum PresenceResponseState { pending, accepted, declined, waiting }

/// Identifica a resposta registrada e oferece a alteração enquanto possível.
class PresenceResponseButtons extends StatelessWidget {
  const PresenceResponseButtons({
    super.key,
    required this.state,
    required this.responding,
    required this.onAccept,
    required this.onDecline,
  });

  final PresenceResponseState state;
  final bool responding;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  @override
  Widget build(BuildContext context) {
    final accepted = state == PresenceResponseState.accepted;
    final declined = state == PresenceResponseState.declined;
    final waiting = state == PresenceResponseState.waiting;
    final brightness = Theme.of(context).brightness;
    final textColor = context.appTextPrimary;
    final neutralBackground = brightness == Brightness.dark
        ? AppColors.darkSubtle
        : AppColors.lightCard;
    final neutralBorder = Theme.of(context).colorScheme.outline;

    ButtonStyle style({required bool selected, required Color selectedColor}) =>
        OutlinedButton.styleFrom(
          backgroundColor: selected ? selectedColor : neutralBackground,
          foregroundColor: selected ? AppColors.onDark : textColor,
          side: BorderSide(color: selected ? selectedColor : neutralBorder),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        );

    final status = switch (state) {
      PresenceResponseState.accepted => 'Você confirmou presença',
      PresenceResponseState.declined => 'Você informou que não vai',
      PresenceResponseState.waiting => 'Você está na lista de espera',
      PresenceResponseState.pending => 'Confirme sua presença',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(status,
            style: TextStyle(
                color: textColor, fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Semantics(
                selected: accepted,
                child: OutlinedButton(
                  onPressed: responding || waiting ? null : onAccept,
                  style: style(
                    selected: accepted,
                    selectedColor: AppColors.successOf(brightness),
                  ),
                  child: Text(accepted ? '✓ Vou' : 'Vou',
                      textAlign: TextAlign.center),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                selected: declined,
                child: OutlinedButton(
                  onPressed: responding ? null : onDecline,
                  style: style(
                    selected: declined,
                    selectedColor: AppColors.dangerOf(brightness),
                  ),
                  child: Text(
                    waiting
                        ? 'Sair da fila'
                        : declined
                            ? '✓ Não vou'
                            : 'Não vou',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
