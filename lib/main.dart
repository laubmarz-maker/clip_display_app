import 'package:flutter/material.dart';
import 'ble_controller.dart';

void main() {
  runApp(const ClipDisplayApp());
}

class ClipDisplayApp extends StatelessWidget {
  const ClipDisplayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clip Display',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const DisplayControlScreen(),
    );
  }
}

class DisplayControlScreen extends StatefulWidget {
  const DisplayControlScreen({super.key});

  @override
  State<DisplayControlScreen> createState() => _DisplayControlScreenState();
}

class _DisplayControlScreenState extends State<DisplayControlScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _textController =
      TextEditingController(text: 'HOLA');

  final BleDisplayController _bleController = BleDisplayController();

  late AnimationController _scrollController;

  final _paletteOptions = [
    {'name': 'Rojo', 'code': '#EF4444', 'color': const Color(0xFFEF4444)},
    {'name': 'Turquesa', 'code': '#7BE0E6', 'color': const Color(0xFF7BE0E6)},
    {'name': 'Rosa claro', 'code': '#FBCFE8', 'color': const Color(0xFFFBCFE8)},
    {'name': 'Rosa fucsia', 'code': '#EC4899', 'color': const Color(0xFFEC4899)},
    {'name': 'Negro', 'code': '#000000', 'color': Colors.black},
    {'name': 'Blanco', 'code': '#FFFFFF', 'color': Colors.white},
    {'name': 'Azul claro', 'code': '#7DD3FC', 'color': const Color(0xFF7DD3FC)},
    {'name': 'Azul marino', 'code': '#1E3A8A', 'color': const Color(0xFF1E3A8A)},
    {'name': 'Morado', 'code': '#9333EA', 'color': const Color(0xFF9333EA)},
    {'name': 'Lila', 'code': '#C084FC', 'color': const Color(0xFFC084FC)},
    {'name': 'Naranja', 'code': '#F97316', 'color': const Color(0xFFF97316)},
    {'name': 'Verde', 'code': '#22C55E', 'color': const Color(0xFF22C55E)},
    {'name': 'Verde olivo', 'code': '#556B2F', 'color': const Color(0xFF556B2F)},
    {'name': 'Amarillo', 'code': '#FACC15', 'color': const Color(0xFFFACC15)},
  ];

  final _iconOptions = [
    {'label': 'Sin ícono', 'code': 'none', 'icon': null},
    {'label': 'Estrella', 'code': 'estrella', 'icon': Icons.star},
    {'label': 'Corazón', 'code': 'corazon', 'icon': Icons.favorite},
    {
      'label': 'Cara feliz',
      'code': 'cara_feliz',
      'icon': Icons.sentiment_satisfied_alt
    },
  ];

  int _bgIndex = 1;
  int _fgIndex = 4;
  int _icoColorIndex = 0;
  String _selectedIcon = 'corazon';
  bool _scrollOnceThenStay = true;
  bool _settledAtCenter = false;
  double _durationSeconds = 11.0;
  bool _isSending = false;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    _scrollController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (_durationSeconds * 1000).round()),
    );
    _scrollController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _settledAtCenter = true;
        });
      }
    });
    if (_scrollOnceThenStay) {
      _playOnceFromRight();
    } else {
      _settledAtCenter = true;
    }
  }

  void _playOnceFromRight() {
    setState(() {
      _settledAtCenter = false;
    });
    _scrollController.duration =
        Duration(milliseconds: (_durationSeconds * 1000).round());
    _scrollController.forward(from: 0.0);
  }

  void _toggleScrollOnce(bool value) {
    setState(() {
      _scrollOnceThenStay = value;
      if (_scrollOnceThenStay) {
        _playOnceFromRight();
      } else {
        _scrollController.stop();
        _settledAtCenter = true;
      }
    });
  }

  void _updateSpeed(double seconds) {
    setState(() {
      _durationSeconds = seconds;
      _scrollController.duration =
          Duration(milliseconds: (_durationSeconds * 1000).round());
      if (_scrollOnceThenStay && !_settledAtCenter) {
        _scrollController.forward();
      }
    });
  }

  String get _builtCommand {
    final txt = _textController.text.replaceAll('|', '').trim();
    final bg = _paletteOptions[_bgIndex]['code'] as String;
    final fg = _paletteOptions[_fgIndex]['code'] as String;
    final icoCol = _paletteOptions[_icoColorIndex]['code'] as String;
    final animMode = _scrollOnceThenStay ? 'SCROLL_ONCE_STAY' : 'STATIC';
    return '$txt|$bg|$fg|$_selectedIcon($icoCol)|$animMode';
  }

  Future<void> _onSendPressed() async {
    if (_isSending) return;
    setState(() {
      _isSending = true;
      _statusMessage = 'Conectando y enviando...';
    });

    final result = await _bleController.connectAndSend(command: _builtCommand);

    if (!mounted) return;
    setState(() {
      _isSending = false;
      _statusMessage = result;
    });
  }

  IconData? _currentIconData() {
    for (final item in _iconOptions) {
      if (item['code'] == _selectedIcon) {
        return item['icon'] as IconData?;
      }
    }
    return null;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _paletteOptions[_bgIndex]['color'] as Color;
    final fgColor = _paletteOptions[_fgIndex]['color'] as Color;
    final icoColor = _paletteOptions[_icoColorIndex]['color'] as Color;
    final iconData = _currentIconData();
    final displayText = _textController.text.isEmpty ? ' ' : _textController.text;

    return Scaffold(
      appBar: AppBar(title: const Text('Clip Display - Control ESP32-S3')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Vista previa',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              height: 140,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final boxWidth = constraints.maxWidth;
                    return AnimatedBuilder(
                      animation: _scrollController,
                      builder: (context, child) {
                        double dx = 0.0;
                        if (_scrollOnceThenStay && !_settledAtCenter) {
                          dx = boxWidth * (1.0 - _scrollController.value);
                        }
                        return Transform.translate(
                          offset: Offset(dx, 0),
                          child: child,
                        );
                      },
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (iconData != null) ...[
                              Icon(iconData, color: icoColor, size: 34),
                              const SizedBox(width: 10),
                            ],
                            Text(
                              displayText,
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                color: fgColor,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Entrar de derecha a izquierda y quedarse'),
              value: _scrollOnceThenStay,
              onChanged: _toggleScrollOnce,
            ),
            if (_scrollOnceThenStay) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Duración de entrada: ${_durationSeconds.toStringAsFixed(0)}s',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _playOnceFromRight,
                    icon: const Icon(Icons.replay, size: 18),
                    label: const Text('Repetir pasada'),
                  ),
                ],
              ),
              Slider(
                min: 4,
                max: 20,
                divisions: 16,
                value: _durationSeconds,
                onChanged: _updateSpeed,
              ),
            ],
            const SizedBox(height: 8),
            TextField(
              controller: _textController,
              maxLength: 20,
              decoration: const InputDecoration(
                labelText: 'Texto a mostrar',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            const Text('Ícono', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _iconOptions.map((item) {
                final code = item['code'] as String;
                final label = item['label'] as String;
                return ChoiceChip(
                  label: Text(label),
                  selected: _selectedIcon == code,
                  onSelected: (_) => setState(() => _selectedIcon = code),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Color de fondo (BG)',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_paletteOptions.length, (index) {
                final item = _paletteOptions[index];
                final swatch = item['color'] as Color;
                return ChoiceChip(
                  avatar: CircleAvatar(backgroundColor: swatch, radius: 8),
                  label: Text(item['name'] as String),
                  selected: _bgIndex == index,
                  onSelected: (_) => setState(() => _bgIndex = index),
                );
              }),
            ),
            const SizedBox(height: 16),
            const Text('Color de texto (FG)',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_paletteOptions.length, (index) {
                final item = _paletteOptions[index];
                final swatch = item['color'] as Color;
                return ChoiceChip(
                  avatar: CircleAvatar(backgroundColor: swatch, radius: 8),
                  label: Text(item['name'] as String),
                  selected: _fgIndex == index,
                  onSelected: (_) => setState(() => _fgIndex = index),
                );
              }),
            ),
            const SizedBox(height: 16),
            const Text('Color del ícono',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_paletteOptions.length, (index) {
                final item = _paletteOptions[index];
                final swatch = item['color'] as Color;
                return ChoiceChip(
                  avatar: CircleAvatar(backgroundColor: swatch, radius: 8),
                  label: Text(item['name'] as String),
                  selected: _icoColorIndex == index,
                  onSelected: (_) => setState(() => _icoColorIndex = index),
                );
              }),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _isSending ? null : _onSendPressed,
              icon: _isSending
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.bluetooth_audio),
              label: Text(_isSending ? 'Enviando...' : 'Enviar al ESP32-S3'),
            ),
            const SizedBox(height: 12),
            SelectableText(
              'Comando actual: $_builtCommand',
              style: const TextStyle(fontFamily: 'monospace'),
            ),
            if (_statusMessage.isNotEmpty) ...[
              const SizedBox(height: 6),
              SelectableText(
                _statusMessage,
                style: const TextStyle(
                    fontFamily: 'monospace', color: Colors.tealAccent),
              ),
            ],
          ],
        ),
      ),
    );
  }
}