/// Supported Auth Gate Mode values.
enum AuthGateMode {
  optional('optional'),
  rewardsOnly('rewards_only'),
  required('required');

  const AuthGateMode(this.value);

  final String value;

  static AuthGateMode fromString(String input) {
    switch (input.toLowerCase().trim()) {
      case 'optional':
      case 'none':
      case 'off':
        return AuthGateMode.optional;
      case 'rewards_only':
      case 'reward':
      case 'rewards':
      case 'claim_only':
        return AuthGateMode.rewardsOnly;
      case 'required':
      case 'all':
      case 'force':
        return AuthGateMode.required;
    }

    return AuthGateMode.rewardsOnly;
  }
}
