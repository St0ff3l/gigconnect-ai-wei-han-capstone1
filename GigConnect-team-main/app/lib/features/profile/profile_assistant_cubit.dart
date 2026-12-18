import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../api/generated/gig_connect_api.dart';
import '../../core/api/api_failure.dart';
import '../../core/profile/profile_repository.dart';

class ChatLine extends Equatable {
  const ChatLine({required this.fromStudent, required this.text});
  final bool fromStudent;
  final String text;

  @override
  List<Object?> get props => [fromStudent, text];
}

class ProfileAssistantState extends Equatable {
  const ProfileAssistantState({
    this.lines = const [],
    this.proposal,
    this.busy = false,
    this.failure,
  });

  /// What was said, oldest first. The greeting is not part of it.
  final List<ChatLine> lines;

  /// The latest suggestion, kept while the student goes on chatting.
  final ProfileProposalDto? proposal;
  final bool busy;
  final ApiFailure? failure;

  /// The API takes up to 20 messages in one conversation.
  static const maxMessages = 20;
  bool get isFull => lines.length >= maxMessages;

  /// True when the last message got no answer: "Try again" sends the conversation again.
  bool get awaitingReply => lines.isNotEmpty && lines.last.fromStudent;

  ProfileAssistantState copyWith({
    List<ChatLine>? lines,
    ProfileProposalDto? proposal,
    bool? busy,
    ApiFailure? Function()? failure,
  }) => ProfileAssistantState(
    lines: lines ?? this.lines,
    proposal: proposal ?? this.proposal,
    busy: busy ?? this.busy,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    lines,
    proposal,
    busy,
    failure?.code,
    failure?.message,
  ];
}

/// The AI profile chat for students (FR-06; leader decisions D7 to D9, 16 Nov 2026). The
/// assistant only suggests; [useProposal] saves through the normal profile update.
class ProfileAssistantCubit extends Cubit<ProfileAssistantState> {
  ProfileAssistantCubit(this._repository)
    : super(const ProfileAssistantState());

  final ProfileRepository _repository;

  Future<void> send(String text) async {
    final message = text.trim();
    if (message.isEmpty || state.busy || state.isFull || state.awaitingReply) {
      return;
    }
    emit(
      state.copyWith(
        lines: [
          ...state.lines,
          ChatLine(fromStudent: true, text: message),
        ],
      ),
    );
    await _ask();
  }

  /// After a failure: asks again with the same conversation.
  Future<void> retry() async {
    if (!state.busy && state.awaitingReply) await _ask();
  }

  void startAgain() => emit(const ProfileAssistantState());

  /// Saves the suggestion as the student's skills and "About me". True when saved.
  Future<bool> useProposal() async {
    final proposal = state.proposal;
    if (proposal == null || state.busy) return false;
    emit(state.copyWith(busy: true, failure: () => null));
    try {
      await _repository.update(
        skillIds: [for (final skill in proposal.skills) skill.id],
        about: proposal.about,
      );
      if (!isClosed) emit(state.copyWith(busy: false));
      return true;
    } on ApiFailure catch (failure) {
      if (!isClosed) emit(state.copyWith(busy: false, failure: () => failure));
      return false;
    }
  }

  Future<void> _ask() async {
    emit(state.copyWith(busy: true, failure: () => null));
    try {
      final reply = await _repository.askAssistant([
        for (final line in state.lines)
          AssistantMessageDto(
            role: line.fromStudent
                ? AssistantRole.user
                : AssistantRole.assistant,
            content: line.text,
          ),
      ]);
      if (isClosed) return;
      emit(
        state.copyWith(
          busy: false,
          lines: [
            ...state.lines,
            ChatLine(fromStudent: false, text: reply.reply),
          ],
          proposal: reply.proposal,
        ),
      );
    } on ApiFailure catch (failure) {
      if (!isClosed) emit(state.copyWith(busy: false, failure: () => failure));
    }
  }
}
