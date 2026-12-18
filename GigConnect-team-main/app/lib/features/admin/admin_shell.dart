import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/tokens.g.dart';
import 'admin_sidebar.dart';
import 'queue/review_queue_cubit.dart';
import 'queue/review_queue_repository.dart';

/// The frame of every admin screen: the sidebar on the left, the page on the right. It also
/// owns the queue's cubit, so the count on the sidebar and the queue page read one list.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ReviewQueueCubit(context.read<ReviewQueueRepository>())..load(),
      child: Scaffold(
        backgroundColor: GcColors.background,
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdminSidebar(location: location),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
