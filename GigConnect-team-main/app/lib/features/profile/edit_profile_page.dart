import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/auth/session_cubit.dart';
import '../../core/jobs/jobs_repository.dart';
import '../../core/media/choose_photo.dart';
import '../../core/media/photo_picker.dart';
import '../../core/profile/profile_repository.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.g.dart';
import '../../core/verification/verification_repository.dart';
import '../../core/widgets/gc_avatar.dart';
import '../../core/widgets/gc_button.dart';
import '../../core/widgets/gc_chip.dart';
import '../../core/widgets/gc_error_card.dart';
import '../../core/widgets/gc_header_scaffold.dart';
import '../../core/widgets/gc_text_field.dart';
import '../../core/widgets/place_search_field.dart';
import '../auth/validators.dart';
import 'profile_cubit.dart';

/// Edit profile (FR-06): photo, name, phone, and skills and "About me" for a student or
/// business details for a poster. Reached from "Edit" on screen 38; that settings screen
/// is not built yet, so the Me tab links here directly.
class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  static const maxSkills = 10;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfileCubit(
        context.read<ProfileRepository>(),
        context.read<VerificationRepository>(),
      )..load(forEditing: true),
      child: BlocBuilder<ProfileCubit, ProfileState>(
        buildWhen: (before, after) =>
            (before.profile == null) != (after.profile == null) ||
            before.failure != after.failure,
        builder: (context, state) {
          final profile = state.profile;
          return GcHeaderScaffold(
            title: 'Edit profile',
            onBack: () =>
                context.canPop() ? context.pop() : context.go(Routes.me),
            child: profile == null
                ? state.failure == null
                      ? const Padding(
                          padding: EdgeInsets.all(GcSpace.s32),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: GcColors.action,
                            ),
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            GcErrorCard(message: state.failure!.message),
                            const SizedBox(height: GcSpace.s16),
                            GcButton(
                              label: 'Try again',
                              onPressed: () => context
                                  .read<ProfileCubit>()
                                  .load(forEditing: true),
                            ),
                          ],
                        )
                : _Form(profile: profile, skills: state.skills),
          );
        },
      ),
    );
  }
}

class _Form extends StatefulWidget {
  const _Form({required this.profile, required this.skills});
  final ProfileDto profile;
  final List<SkillDto> skills;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.fullName);
  late final _phone = TextEditingController(text: widget.profile.phone);
  late final _about = TextEditingController(text: widget.profile.about ?? '');
  late final _business = TextEditingController(
    text: widget.profile.businessName ?? '',
  );
  late final Set<String> _skillIds = {
    for (final skill in widget.profile.skills) skill.id,
  };

  /// A poster's usual work address, offered as "Use my address" when posting a job.
  late ChosenPlace? _address = _savedAddress;
  bool _addressChanged = false;

  ChosenPlace? get _savedAddress {
    final p = widget.profile;
    final (name, lat, lng) = (p.addressName, p.latitude, p.longitude);
    return name == null || lat == null || lng == null
        ? null
        : (
            name: name,
            latitude: lat.toDouble(),
            longitude: lng.toDouble(),
            area: p.addressArea,
          );
  }

  bool get _student => widget.profile.universityName != null;

  @override
  void dispose() {
    for (final c in [_name, _phone, _about, _business]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _changePhoto() async {
    final cubit = context.read<ProfileCubit>();
    final picker = context.read<PhotoPicker>();
    final source = await choosePhotoSource(context);
    if (source == null) return;
    final photo = await picker.pick(source, selfie: true);
    if (photo != null) await cubit.setPhoto(photo);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<ProfileCubit>();
    final session = context.read<SessionCubit>();
    final router = GoRouter.of(context);
    final saved = await cubit.save(
      // A verified name is read-only (the API refuses a change).
      fullName: widget.profile.fullNameLocked ? null : _name.text.trim(),
      phone: _phone.text,
      about: _about.text.trim(),
      skillIds: _student ? _skillIds.toList() : null,
      businessName: _student ? null : _business.text.trim(),
      // Sent only when changed. A place that was edited but not picked again clears it.
      address: _student || !_addressChanged
          ? null
          : AddressDto(
              name: _address?.name ?? '',
              latitude: _address?.latitude ?? 0,
              longitude: _address?.longitude ?? 0,
              area: _address?.area,
            ),
    );
    if (!saved) return;
    // The name, or a poster's account type, may have changed.
    await session.refresh();
    router.canPop() ? router.pop() : router.go(Routes.me);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final profile = state.profile ?? widget.profile;
        final cubit = context.read<ProfileCubit>();
        return Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.failure != null) ...[
                GcErrorCard(message: state.failure!.message),
                const SizedBox(height: GcSpace.s16),
              ],
              Center(
                child: GcAvatar(
                  name: profile.businessName ?? profile.fullName,
                  photoUrl: profile.photoUrl,
                ),
              ),
              const SizedBox(height: GcSpace.s8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: state.busy ? null : _changePhoto,
                    child: Text(
                      profile.photoUrl == null ? 'Add a photo' : 'Change photo',
                      style: context.text.button.copyWith(color: GcColors.link),
                    ),
                  ),
                  if (profile.photoUrl != null)
                    TextButton(
                      onPressed: state.busy ? null : cubit.removePhoto,
                      child: Text(
                        'Remove',
                        style: context.text.button.copyWith(
                          color: GcColors.danger,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: GcSpace.s8),
              GcTextField(
                label: 'Full name',
                controller: _name,
                enabled: !profile.fullNameLocked,
                helper: profile.fullNameLocked
                    ? 'Checked against your ID, so it cannot be changed.'
                    : null,
                validator: Validators.fullName,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: GcSpace.s16),
              GcTextField(
                label: 'Phone',
                controller: _phone,
                validator: Validators.phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: GcSpace.s16),
              if (_student) ...[
                Text(
                  'Skills (${_skillIds.length} of ${EditProfilePage.maxSkills})',
                  style: context.text.label.copyWith(color: GcColors.textMuted),
                ),
                const SizedBox(height: GcSpace.s8),
                Wrap(
                  spacing: GcSpace.s8,
                  runSpacing: GcSpace.s8,
                  children: [
                    for (final skill in widget.skills)
                      GcChip(
                        label: skill.name,
                        selected: _skillIds.contains(skill.id),
                        onTap: () => setState(() {
                          if (!_skillIds.remove(skill.id) &&
                              _skillIds.length < EditProfilePage.maxSkills) {
                            _skillIds.add(skill.id);
                          }
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: GcSpace.s16),
                GcTextField(
                  label: 'About me',
                  controller: _about,
                  hint: 'What you study and the work you have done',
                  maxLines: 4,
                  maxLength: 300,
                ),
              ] else ...[
                GcTextField(
                  label: 'Business name (optional)',
                  controller: _business,
                  helper: 'A business name makes this a business account.',
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: GcSpace.s16),
                PlaceSearchField(
                  label: 'Address (optional)',
                  search: context.read<JobsRepository>().searchPlaces,
                  value: _address,
                  onChanged: (place) => setState(() {
                    _address = place;
                    _addressChanged = true;
                  }),
                ),
                const SizedBox(height: GcSpace.s16),
                GcTextField(
                  label: 'About',
                  controller: _about,
                  hint: 'What you do and the kind of help you look for',
                  maxLines: 4,
                  maxLength: 500,
                ),
              ],
              const SizedBox(height: GcSpace.s16),
              GcButton(label: 'Save', busy: state.busy, onPressed: _save),
            ],
          ),
        );
      },
    );
  }
}
