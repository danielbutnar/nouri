import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// A member's round avatar with their initials, tinted by role: paprika for
/// the owner, olive for an adult, sky for an eater card.
class MemberAvatar extends StatelessWidget {
  const MemberAvatar({super.key, required this.member, this.size = 40});

  final Member member;

  /// 40 in lists, 56 on Me's profile card.
  final double size;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (member.role) {
      MemberRole.owner => (NouriColors.paprikaTint, NouriColors.paprikaDeep),
      MemberRole.adult => (NouriColors.oliveTint, NouriColors.oliveDeep),
      MemberRole.eaterCard => (NouriColors.skyTint, NouriColors.skyDeep),
    };
    final style = size > 40 ? NouriText.title : NouriText.initials;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Text(member.initials, style: style.copyWith(color: foreground)),
      ),
    );
  }
}
