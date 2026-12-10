extension LevelRules on double {
  int get wholeLevel => floor();
  int get percentage => ((this - floor()) * 100).round();
}
