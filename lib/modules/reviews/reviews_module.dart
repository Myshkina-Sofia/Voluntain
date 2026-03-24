import 'package:flutter/material.dart';

import '../../core/permissions/capability.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/module_page.dart';

class ReviewsModule extends StatelessWidget {
  const ReviewsModule({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ModulePage(
      title: 'Репутация',
      role: state.currentUser!.role,
      canItems: const <CapabilityItem>[
        CapabilityItem(
          capability: Capability.leaveReviews,
          note: 'Отзывы после участия в мероприятии.',
        ),
        CapabilityItem(
          capability: Capability.participateAndGetHours,
          note: 'Начисление и отображение подтверждённых часов.',
        ),
        CapabilityItem(
          capability: Capability.moderateEventsAndReviews,
          note: 'Администратор модерирует отзывы и нарушения.',
        ),
      ],
      footer: Column(
        children: [
          for (final review in state.reviews)
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(review.rating.toString())),
                title: Text(review.author),
                subtitle: Text(review.message),
              ),
            ),
        ],
      ),
    );
  }
}
