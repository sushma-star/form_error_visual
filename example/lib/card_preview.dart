// ignore_for_file: deprecated_member_use
import 'dart:math';

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_strings.dart';
import 'card_rules.dart';

class CardPreview extends StatelessWidget {
  const CardPreview({
    super.key,
    required this.number,
    required this.holder,
    required this.expiry,
    required this.cvvLength,
    required this.showBack,
    required this.invalidIds,
  });

  final String number;
  final String holder;
  final String expiry;
  final int cvvLength;
  final bool showBack;
  final Set<String> invalidIds;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: showBack ? 1 : 0),
      duration: still ? Duration.zero : const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
      builder: (context, turn, _) {
        final back = turn > 0.5;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(pi * (back ? turn - 1 : turn)),
          child: _surface(back ? _back() : _front()),
        );
      },
    );
  }

  Widget _surface(Widget child) {
    final colors = invalidIds.isEmpty ? AppColors.card : AppColors.cardError;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: AspectRatio(
        aspectRatio: 1.586,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.last.withAlpha(90),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: FittedBox(
            child: SizedBox(
              width: 340,
              height: 340 / 1.586,
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  Widget _front() {
    final digits = CardRules.digits(number);
    final shown = digits.padRight(16, '•');
    final grouped = [
      for (var i = 0; i < shown.length; i += 4)
        shown.substring(i, min(i + 4, shown.length)),
    ].join(' ');
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.chip,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: _value('number', grouped, size: 23, spacing: 1.5),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: _labelled(
                  AppStrings.cardHolder,
                  _value('holder', holder.isEmpty ? '—' : holder),
                ),
              ),
              const SizedBox(width: 16),
              _labelled(
                AppStrings.expiry,
                _value(
                  'expiry',
                  expiry.isEmpty ? AppStrings.expiryFormat : expiry,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _back() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 26),
        const ColoredBox(color: AppColors.stripe, child: SizedBox(height: 42)),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _labelled(
                AppStrings.cvv,
                _value('cvv', '•' * max(cvvLength, 3), size: 22, spacing: 4),
              ),
            ],
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _labelled(String label, Widget value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.onCardMuted, fontSize: 11),
          ),
          const SizedBox(height: 2),
          value,
        ],
      );

  Widget _value(
    String id,
    String text, {
    double size = 15,
    double spacing = 0.5,
  }) {
    final invalid = invalidIds.contains(id);
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: invalid ? AppColors.onCardError : AppColors.onCard,
        fontSize: size,
        fontWeight: FontWeight.w600,
        letterSpacing: spacing,
        fontFeatures: const [FontFeature.tabularFigures()],
        decoration: invalid ? TextDecoration.underline : null,
        decorationColor: AppColors.onCardError,
        decorationStyle: TextDecorationStyle.wavy,
      ),
    );
  }
}
