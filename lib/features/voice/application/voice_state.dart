import '../domain/voice_draft.dart';

enum VoiceStage {
  /// Recording the command.
  listening,

  /// Showing "هذا ما فهمته".
  confirming,
  saving,
  saved,

  /// Nothing understood, or the microphone is not available.
  failed,

  /// The owner cancelled: nothing was saved.
  cancelled,
}

class VoiceState {
  const VoiceState({
    required this.stage,
    this.partialText = '',
    this.draft,
    this.message,
    this.editing = false,
    this.awaitingAnswer = false,
  });

  final VoiceStage stage;

  /// Words heard so far while recording.
  final String partialText;
  final VoiceDraft? draft;

  /// Error text ([VoiceStage.failed]) or "تم الحفظ: …" ([VoiceStage.saved]).
  final String? message;

  /// The owner is editing the draft by hand.
  final bool editing;

  /// Listening for a spoken "نعم" / "لا".
  final bool awaitingAnswer;

  VoiceState copyWith({
    VoiceStage? stage,
    String? partialText,
    VoiceDraft? draft,
    String? message,
    bool? editing,
    bool? awaitingAnswer,
  }) => VoiceState(
    stage: stage ?? this.stage,
    partialText: partialText ?? this.partialText,
    draft: draft ?? this.draft,
    message: message ?? this.message,
    editing: editing ?? this.editing,
    awaitingAnswer: awaitingAnswer ?? this.awaitingAnswer,
  );
}
