/// This is the only ruleset that should be picked this round, used by admins and should not be on rulesets in code.
#define ONLY_RULESET (1 << 0)

/// Only one ruleset with this flag will be picked.
#define HIGH_IMPACT_RULESET (1 << 1)

/// This ruleset can only be picked once. Anything that does not have a scaling_cost MUST have this.
#define LONE_RULESET (1 << 2)

/// Roundstart scale_up stops adding antags once they would reach this share of ready players.
#define DYNAMIC_SCALE_UP_ANTAG_FRACTION 0.25

/// A ruleset can opt into a different preference without changing its role ban.
#define DYNAMIC_ANTAG_PREFERENCE(RULESET) (RULESET.antag_preference_override || RULESET.antag_flag_override || RULESET.antag_flag)
