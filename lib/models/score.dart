class Score {
  int current = 0;
  int best = 0;

  void reset() {
    current = 0;
  }

  void increase([int amount = 1]) {
    current += amount;
    if (current > best) best = current;
  }
}
