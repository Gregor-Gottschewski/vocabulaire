enum License {
  // ignore: constant_identifier_names
  cc_by_20_fr(name: "CC BY 2.0 FR"),
  cc0_10(name: "CC0 1.0"),
  problem(name: "PROBLEM");

  final String name;

  const License({required this.name});

  factory License.fromString(String s) {
    return License.values.firstWhere(
      (e) => e.name == s,
      orElse: () => License.problem,
    );
  }
}
