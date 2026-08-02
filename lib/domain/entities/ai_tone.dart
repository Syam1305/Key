/// Tone options for the Rewrite feature, matching the reference mockup's
/// chip row (Professional / Friendly / Shorten / Improve).
enum AITone {
  professional,
  friendly,
  shorten,
  improve;

  String get label => switch (this) {
        AITone.professional => 'Professional',
        AITone.friendly => 'Friendly',
        AITone.shorten => 'Shorten',
        AITone.improve => 'Improve',
      };
}
