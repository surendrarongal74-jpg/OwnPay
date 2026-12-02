import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

const _brandBlue = Color(0xFF0F97ED);
const _brandNavy = Color(0xFF102963);
const _brandOrange = Color(0xFFFF8A00);
const _prefKey = 'allorapay_server_url';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AlloraPayMerchantApp());
}

class AlloraPayMerchantApp extends StatelessWidget {
  const AlloraPayMerchantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AlloraPay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _brandBlue, primary: _brandBlue),
        useMaterial3: true,
      ),
      home: const _Boot(),
    );
  }
}

class _Boot extends StatefulWidget {
  const _Boot();
  @override
  State<_Boot> createState() => _BootState();
}

class _BootState extends State<_Boot> {
  String? _url;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      setState(() {
        _url = p.getString(_prefKey);
        _loaded = true;
      });
    });
  }

  Future<void> _save(String url) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_prefKey, url);
    setState(() => _url = url);
  }

  Future<void> _reset() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_prefKey);
    setState(() => _url = null);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_url == null) return ConnectScreen(onConnect: _save);
    return DashboardScreen(serverUrl: _url!, onChangeServer: _reset);
  }
}

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({required this.onConnect, super.key});
  final Future<void> Function(String) onConnect;
  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  final _ctrl = TextEditingController();
  String? _error;

  void _submit() {
    var v = _ctrl.text.trim();
    if (v.isEmpty) {
      setState(() => _error = 'Enter your AlloraPay server address');
      return;
    }
    if (!v.startsWith('http://') && !v.startsWith('https://')) v = 'https://$v';
    while (v.endsWith('/')) {
      v = v.substring(0, v.length - 1);
    }
    final uri = Uri.tryParse(v);
    if (uri == null || uri.host.isEmpty) {
      setState(() => _error = 'That address does not look right');
      return;
    }
    widget.onConnect(v);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_brandOrange, _brandBlue],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
                          children: [
                            TextSpan(text: 'Allora', style: TextStyle(color: _brandNavy)),
                            TextSpan(text: 'Pay', style: TextStyle(color: _brandBlue)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Your own payment gateway. Add gateways to your apps and websites, '
                        'and watch payments live.',
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _ctrl,
                        keyboardType: TextInputType.url,
                        autocorrect: false,
                        decoration: InputDecoration(
                          labelText: 'Server address',
                          hintText: 'pay.yourdomain.com',
                          errorText: _error,
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.dns_outlined),
                        ),
                        onSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _submit,
                          style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
                          child: const Text('Connect'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({required this.serverUrl, required this.onChangeServer, super.key});
  final String serverUrl;
  final VoidCallback onChangeServer;
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final WebViewController _web;
  int _progress = 0;
  String? _error;

  Uri get _base => Uri.parse(widget.serverUrl);

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (p) => setState(() => _progress = p),
        onPageStarted: (_) => setState(() => _error = null),
        onWebResourceError: (e) {
          if (e.isForMainFrame ?? true) setState(() => _error = e.description);
        },
        onNavigationRequest: (req) {
          final u = Uri.tryParse(req.url);
          if (u != null && u.host.isNotEmpty && u.host != _base.host) {
            launchUrl(u, mode: LaunchMode.externalApplication);
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(Uri.parse('${widget.serverUrl}/admin'));
  }

  void _open(String path) => _web.loadRequest(Uri.parse('${widget.serverUrl}$path'));

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _web.canGoBack()) {
          _web.goBack();
        } else if (context.mounted) {
          Navigator.of(context).maybePop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: _brandNavy,
          foregroundColor: Colors.white,
          title: const Text('AlloraPay'),
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: () => _web.reload()),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'change') {
                  widget.onChangeServer();
                } else {
                  _open(v);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: '/admin', child: Text('Live dashboard')),
                PopupMenuItem(value: '/admin/gateways', child: Text('Gateways')),
                PopupMenuItem(value: '/admin/developer', child: Text('API keys & webhooks')),
                PopupMenuItem(value: '/admin/transactions', child: Text('Transactions')),
                PopupMenuItem(value: 'change', child: Text('Change server')),
              ],
            ),
          ],
          bottom: _progress < 100
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(3),
                  child: LinearProgressIndicator(value: _progress / 100, color: _brandOrange),
                )
              : null,
        ),
        body: _error == null
            ? RefreshIndicator(
                onRefresh: () => _web.reload(),
                child: WebViewWidget(controller: _web),
              )
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off, size: 56, color: _brandBlue),
                      const SizedBox(height: 12),
                      Text("Can't reach ${_base.host}", style: const TextStyle(fontSize: 18)),
                      const SizedBox(height: 8),
                      Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
                      const SizedBox(height: 16),
                      FilledButton(onPressed: () => _web.reload(), child: const Text('Try again')),
                      TextButton(onPressed: widget.onChangeServer, child: const Text('Change server')),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
