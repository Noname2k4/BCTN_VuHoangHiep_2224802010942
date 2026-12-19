import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// Checks at launch and on interaction. Recovery always requires an explicit retry.
class ConnectionGate extends StatefulWidget {
  const ConnectionGate({super.key, required this.child, this.checkConnection});
  final Widget child;
  final Future<bool> Function()? checkConnection;

  @override
  State<ConnectionGate> createState() => _ConnectionGateState();
}

class _ConnectionGateState extends State<ConnectionGate> {
  bool _blocked = true;
  bool _checking = true;
  bool _started = false;
  bool _initialCheckComplete = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<bool> _hasInternet() async {
    final client = http.Client();
    try {
      final response = await client
          .get(Uri.parse('https://www.gstatic.com/generate_204'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 204;
    } catch (_) {
      return false;
    } finally {
      client.close();
    }
  }

  Future<void> _check() async {
    final connected = await (widget.checkConnection?.call() ?? _hasInternet());
    if (!mounted) return;
    setState(() {
      _initialCheckComplete = true;
      _checking = false;
      _blocked = !connected;
      if (connected) _started = true;
    });
  }

  void _onInteraction() {
    if (_checking || _blocked) return;
    _checking = true;
    unawaited(_check());
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_started)
          Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) => _onInteraction(),
            onPointerSignal: (_) => _onInteraction(),
            child: Focus(
              onKeyEvent: (_, __) {
                _onInteraction();
                return KeyEventResult.ignored;
              },
              child: widget.child,
            ),
          ),
        if (!_initialCheckComplete)
          const Scaffold(
            backgroundColor: Color(0xFF015E53),
            body: Center(child: CircularProgressIndicator(color: Colors.white)),
          ),
        if (_blocked && _initialCheckComplete)
          Positioned.fill(
            child: PopScope(
              canPop: false,
              child: Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off_rounded, size: 64),
                        const SizedBox(height: 20),
                        const Text(
                          'Không thể kết nối mạng',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Vui lòng kiểm tra kết nối Internet và thử lại.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        if (_checking)
                          const CircularProgressIndicator()
                        else
                          FilledButton(
                            onPressed: () {
                              setState(() => _checking = true);
                              _check();
                            },
                            child: const Text('Thử lại'),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
