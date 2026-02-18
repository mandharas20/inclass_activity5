// Name: Mandhara Bhushan
// Inclass Activity 5 - Digital Pet App

import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: DigitalPetApp(),
  ));
}

class DigitalPetApp extends StatefulWidget {
  const DigitalPetApp({super.key});

  @override
  State<DigitalPetApp> createState() => _DigitalPetAppState();
}

class _DigitalPetAppState extends State<DigitalPetApp> {
  // Part 1 states
  String petName = "Your Pet";
  int happinessLevel = 50; // 0..100
  int hungerLevel = 50; // 0..100

  // Part 2 (Grad: 3 features)
  int energyLevel = 70; // 0..100
  final List<String> _activities = ["Play", "Run", "Sleep"];
  String _selectedActivity = "Play";

  final TextEditingController _nameCtrl = TextEditingController();

  // Timers
  Timer? _hungerTimer;
  Timer? _winCheckTimer;

  // Win tracking: happiness > 80 for 3 minutes continuously
  DateTime? _winStartTime;

  bool _gameOverShown = false;
  bool _winShown = false;

  @override
  void initState() {
    super.initState();

    // Auto hunger: +5 every 30 seconds
    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _autoIncreaseHunger();
    });

    // Win check each second
    _winCheckTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _checkWinCondition();
    });
  }

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _winCheckTimer?.cancel();
    _nameCtrl.dispose();
    super.dispose();
  }

  // Helpers
  int _clamp(int v) => v.clamp(0, 100);

  Color _moodColor(int happiness) {
    if (happiness > 70) return Colors.green;
    if (happiness >= 30) return Colors.yellow;
    return Colors.red;
  }

  String _moodText(int happiness) {
    if (happiness > 70) return "Happy";
    if (happiness >= 30) return "Neutral";
    return "Unhappy";
  }

  String _moodEmoji(int happiness) {
    if (happiness > 70) return "😄";
    if (happiness >= 30) return "😐";
    return "😢";
  }

  void _resetGame() {
    setState(() {
      petName = "Your Pet";
      happinessLevel = 50;
      hungerLevel = 50;
      energyLevel = 70;
      _selectedActivity = "Play";
      _winStartTime = null;
      _gameOverShown = false;
      _winShown = false;
      _nameCtrl.clear();
    });
  }

  void _restartTimers() {
    _hungerTimer?.cancel();
    _winCheckTimer?.cancel();

    _hungerTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _autoIncreaseHunger();
    });

    _winCheckTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _checkWinCondition();
    });
  }

  // -----------------------------
  // Part 1 Required Features
  // -----------------------------
  void _autoIncreaseHunger() {
    if (_gameOverShown || _winShown) return;

    setState(() {
      hungerLevel = _clamp(hungerLevel + 5);

      // hunger hits 100 => happiness decreases
      if (hungerLevel >= 100) {
        happinessLevel = _clamp(happinessLevel - 10);
      }

      _checkLossCondition();
      _updateWinTracking();
    });
  }

  void _playWithPet() {
    if (_gameOverShown || _winShown) return;

    setState(() {
      happinessLevel = _clamp(happinessLevel + 10);
      hungerLevel = _clamp(hungerLevel + 5);

      // Part 2: energy decreases
      energyLevel = _clamp(energyLevel - 8);

      _applyStarvationPenaltyIfNeeded();
      _checkLossCondition();
      _updateWinTracking();
    });
  }

  void _feedPet() {
    if (_gameOverShown || _winShown) return;

    setState(() {
      hungerLevel = _clamp(hungerLevel - 15);

      if (hungerLevel < 30) {
        happinessLevel = _clamp(happinessLevel - 10);
      } else {
        happinessLevel = _clamp(happinessLevel + 8);
      }

      _checkLossCondition();
      _updateWinTracking();
    });
  }

  void _applyStarvationPenaltyIfNeeded() {
    if (hungerLevel >= 90) {
      happinessLevel = _clamp(happinessLevel - 5);
    }
  }

  // Loss condition
  void _checkLossCondition() {
    if (_gameOverShown || _winShown) return;

    if (hungerLevel >= 100 && happinessLevel <= 10) {
      _gameOverShown = true;
      _hungerTimer?.cancel();
      _winCheckTimer?.cancel();

      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text("Game Over"),
          content: const Text(
              "Your pet is extremely hungry and unhappy.\n\nPress Reset to try again."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _resetGame();
                _restartTimers();
              },
              child: const Text("Reset"),
            ),
          ],
        ),
      );
    }
  }

  // Win tracking
  void _updateWinTracking() {
    if (happinessLevel > 80) {
      _winStartTime ??= DateTime.now();
    } else {
      _winStartTime = null;
    }
  }

  void _checkWinCondition() {
    if (_gameOverShown || _winShown) return;

    _updateWinTracking();

    if (_winStartTime != null) {
      final elapsed = DateTime.now().difference(_winStartTime!);
      if (elapsed >= const Duration(minutes: 3)) {
        _winShown = true;
        _hungerTimer?.cancel();
        _winCheckTimer?.cancel();

        if (!mounted) return;
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text("You Win! 🎉"),
            content: const Text(
                "Your pet stayed very happy (>80) for 3 full minutes.\n\nPress Reset to play again."),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _resetGame();
                  _restartTimers();
                },
                child: const Text("Reset"),
              ),
            ],
          ),
        );
      }
    }
  }

  // -----------------------------
  // Part 2 (Grad): Activity dropdown + energy logic + energy bar
  // -----------------------------
  void _doSelectedActivity() {
    if (_gameOverShown || _winShown) return;

    setState(() {
      switch (_selectedActivity) {
        case "Play":
          happinessLevel = _clamp(happinessLevel + 10);
          hungerLevel = _clamp(hungerLevel + 5);
          energyLevel = _clamp(energyLevel - 8);
          break;

        case "Run":
          happinessLevel = _clamp(happinessLevel + 15);
          hungerLevel = _clamp(hungerLevel + 10);
          energyLevel = _clamp(energyLevel - 15);
          break;

        case "Sleep":
          energyLevel = _clamp(energyLevel + 20);
          happinessLevel = _clamp(happinessLevel + 5);
          hungerLevel = _clamp(hungerLevel + 5);
          break;
      }

      _applyStarvationPenaltyIfNeeded();
      _checkLossCondition();
      _updateWinTracking();
    });
  }

  // UI
  @override
  Widget build(BuildContext context) {
    final moodColor = _moodColor(happinessLevel);
    final moodText = _moodText(happinessLevel);
    final moodEmoji = _moodEmoji(happinessLevel);

    final winProgressSeconds = _winStartTime == null
        ? 0
        : DateTime.now().difference(_winStartTime!).inSeconds;
    final winProgress = (winProgressSeconds / (3 * 60)).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Digital Pet"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            // Name customization (Part 1)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    const Text(
                      "Name Customization",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: "Enter pet name",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          final txt = _nameCtrl.text.trim();
                          if (txt.isEmpty) return;
                          setState(() => petName = txt);
                        },
                        child: const Text("Set Name"),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Pet display + mood + ColorFiltered (Part 1)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      petName,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Mood: $moodText ", style: const TextStyle(fontSize: 18)),
                        Text(moodEmoji, style: const TextStyle(fontSize: 22)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ColorFiltered(
                      colorFilter: ColorFilter.mode(moodColor, BlendMode.modulate),
                      child: Image.asset(
                        "assets/pet_image.png",
                        height: 180,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Stats + energy bar (Part 2)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _statRow("Happiness", happinessLevel),
                    const SizedBox(height: 10),
                    _statRow("Hunger", hungerLevel),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const SizedBox(width: 90, child: Text("Energy")),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: energyLevel / 100.0,
                            minHeight: 10,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text("$energyLevel"),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const SizedBox(width: 90, child: Text("Win Timer")),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: winProgress,
                            minHeight: 10,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text("${(winProgress * 100).toStringAsFixed(0)}%"),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Win: Keep Happiness > 80 for 3 minutes",
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Buttons (Part 1)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _playWithPet,
                    child: const Text("Play"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _feedPet,
                    child: const Text("Feed"),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Activity dropdown (Part 2)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      "Activity Selection (Grad Feature)",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _selectedActivity,
                      items: _activities
                          .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                          .toList(),
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() => _selectedActivity = v);
                      },
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: "Choose an activity",
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _doSelectedActivity,
                        child: const Text("Do Activity"),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            OutlinedButton(
              onPressed: () {
                _resetGame();
                _restartTimers();
              },
              child: const Text("Reset (testing)"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statRow(String label, int value) {
    return Row(
      children: [
        SizedBox(width: 90, child: Text(label)),
        Expanded(
          child: LinearProgressIndicator(
            value: value / 100.0,
            minHeight: 10,
          ),
        ),
        const SizedBox(width: 10),
        Text("$value"),
      ],
    );
  }
}

