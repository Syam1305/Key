/// The five AI writing capabilities scoped for Phase 9, matching the
/// master plan's phase breakdown ("Rewrite, Grammar, Replies, Summaries,
/// Continue Writing") — the fuller feature list in the plan's FEATURES
/// section (Email Writer, Code Assistant, Homework Assistant, etc.) reuses
/// this same `AIRepository` contract and is additive, not a rewrite of it.
enum AIFeature {
  rewrite,
  grammarFix,
  summarize,
  continueWriting,
  smartReply;

  String get label => switch (this) {
        AIFeature.rewrite => 'Rewrite',
        AIFeature.grammarFix => 'Fix Grammar',
        AIFeature.summarize => 'Summarize',
        AIFeature.continueWriting => 'Continue Writing',
        AIFeature.smartReply => 'Smart Reply',
      };
}
