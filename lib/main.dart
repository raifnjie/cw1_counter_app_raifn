import 'package:flutter/material.dart';

void main() {
  runApp(const CounterImageToggleApp());
}

class CounterImageToggleApp extends StatefulWidget {
  const CounterImageToggleApp({super.key});

  @override
  State<CounterImageToggleApp> createState() => _CounterImageToggleAppState();
}

class _CounterImageToggleAppState extends State<CounterImageToggleApp> {
  bool _isDark = false;

  void _toggleTheme() {
    setState(() => _isDark = !_isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CW1 Counter & Toggle',
      debugShowCheckedModeBanner: false,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: HomePage(onToggleTheme: _toggleTheme, isDark: _isDark),
    );
  }
}

class HomePage extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;

  const HomePage({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  // Counter state
  int _counter = 0;
  int _step = 1;
  
  // Image toggle state
  bool _isFirstImage = true;
  
  // Animation
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _incrementCounter() {
    setState(() => _counter += _step);
  }

  void _decrementCounter() {
    setState(() {
      if (_counter >= _step) {
        _counter -= _step;
      }
    });
  }

  void _resetCounter() {
    setState(() => _counter = 0);
  }

  void _setStep(int newStep) {
    setState(() => _step = newStep);
  }

  void _toggleImage() {
    if (_isFirstImage) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    setState(() => _isFirstImage = !_isFirstImage);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CW1 Counter & Toggle'),
        actions: [
          IconButton(
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Toggle theme',
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Counter Display
              Text(
                'Counter: $_counter',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              
              // Step Selector (Scale-up feature 1: Multi-step controls)
              Text(
                'Step: $_step',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StepButton(
                    label: '+1',
                    value: 1,
                    currentStep: _step,
                    onPressed: () => _setStep(1),
                  ),
                  const SizedBox(width: 8),
                  _StepButton(
                    label: '+5',
                    value: 5,
                    currentStep: _step,
                    onPressed: () => _setStep(5),
                  ),
                  const SizedBox(width: 8),
                  _StepButton(
                    label: '+10',
                    value: 10,
                    currentStep: _step,
                    onPressed: () => _setStep(10),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Counter Controls (Scale-up feature 2: Decrement + Reset)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: _counter >= _step ? _decrementCounter : null,
                    icon: const Icon(Icons.remove),
                    label: const Text('Decrement'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _incrementCounter,
                    icon: const Icon(Icons.add),
                    label: const Text('Increment'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: _counter > 0 ? _resetCounter : null,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                ),
              ),
              
              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 24),
              
              // Image Toggle with Animation
              Text(
                'Image Toggle',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              
              // Animated crossfade between images
              SizedBox(
                width: 200,
                height: 200,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Second image (fades in)
                    FadeTransition(
                      opacity: _animation,
                      child: Image.asset(
                        'assets/blackpanther.png',
                        width: 200,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                    ),
                    // First image (fades out)
                    FadeTransition(
                      opacity: Tween<double>(begin: 1.0, end: 0.0)
                          .animate(_animation),
                      child: Image.asset(
                        'assets/spiderman.png',
                        width: 200,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _toggleImage,
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Toggle Image'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Helper widget for step selection buttons
class _StepButton extends StatelessWidget {
  final String label;
  final int value;
  final int currentStep;
  final VoidCallback onPressed;

  const _StepButton({
    required this.label,
    required this.value,
    required this.currentStep,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == currentStep;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: isSelected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        foregroundColor: isSelected
            ? Theme.of(context).colorScheme.onPrimary
            : Theme.of(context).colorScheme.onSurface,
      ),
      child: Text(label),
    );
  }
}