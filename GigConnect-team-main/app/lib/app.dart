import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/app_dependencies.dart';
import 'features/admin/queue/review_queue_repository.dart';
import 'core/auth/auth_repository.dart';
import 'core/auth/session_cubit.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/jobs/browse_repository.dart';
import 'core/jobs/jobs_repository.dart';
import 'core/location/location_service.dart';
import 'core/media/photo_picker.dart';
import 'core/profile/profile_repository.dart';
import 'core/verification/verification_repository.dart';

class GigConnectApp extends StatefulWidget {
  const GigConnectApp({super.key, this.theme, this.dependencies});

  /// Overrides the theme; tests pass one without Google Fonts.
  final ThemeData? theme;

  /// Overrides the API and the device; tests pass fakes.
  final AppDependencies? dependencies;

  @override
  State<GigConnectApp> createState() => _GigConnectAppState();
}

class _GigConnectAppState extends State<GigConnectApp> {
  late final AppDependencies _dependencies =
      widget.dependencies ?? AppDependencies.live();
  late final SessionCubit _session = SessionCubit(_dependencies.auth)
    ..restore();
  late final GoRouter _router = buildRouter(_session);
  final _origin = BrowseOriginHolder();

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: _dependencies.auth),
        RepositoryProvider<VerificationRepository>.value(
          value: _dependencies.verification,
        ),
        RepositoryProvider<ProfileRepository>.value(
          value: _dependencies.profile,
        ),
        RepositoryProvider<JobsRepository>.value(value: _dependencies.jobs),
        RepositoryProvider<BrowseRepository>.value(value: _dependencies.browse),
        RepositoryProvider<LocationService>.value(
          value: _dependencies.location,
        ),
        RepositoryProvider<BrowseOriginHolder>.value(value: _origin),
        RepositoryProvider<PhotoPicker>.value(value: _dependencies.photoPicker),
        RepositoryProvider<ReviewQueueRepository>.value(
          value: _dependencies.reviewQueue,
        ),
      ],
      child: BlocProvider.value(
        value: _session,
        child: MaterialApp.router(
          title: 'GigConnect',
          debugShowCheckedModeBanner: false,
          theme: widget.theme ?? AppTheme.light(),
          routerConfig: _router,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _session.close();
    super.dispose();
  }
}
