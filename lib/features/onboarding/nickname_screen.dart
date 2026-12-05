import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../core/services/identity_service.dart';
import '../../core/services/services.dart';

/// Escolha do nickname: primeiro acesso ou troca pelo perfil.
class NicknameScreen extends StatefulWidget {
  const NicknameScreen({super.key, this.firstRun = false});

  final bool firstRun;

  @override
  State<NicknameScreen> createState() => _NicknameScreenState();
}

class _NicknameScreenState extends State<NicknameScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  NicknameResult? _result;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final current = ServicesScope.read(context).identity.profile.nickname;
    if (current != null) _controller.text = current;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    // Espera o jogador parar de digitar antes de verificar (economiza a
    // futura consulta ao servidor).
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final r = await ServicesScope.read(context).identity.check(value);
      if (mounted) setState(() => _result = r);
    });
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    final identity = ServicesScope.read(context).identity;
    final r = await identity.claim(_controller.text);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _result = r;
    });
    if (r.ok && !widget.firstRun) Navigator.of(context).pop();
    // No primeiro acesso, o HubApp troca para a tela inicial sozinho.
  }

  String? _message(BuildContext context) {
    final l = context.l10n;
    final r = _result;
    if (r == null) return null;
    return switch (r.status) {
      NicknameStatus.available => l.nicknameAvailable,
      NicknameStatus.taken => l.nicknameErrorTaken,
      NicknameStatus.invalid => r.problem?.label(l),
      NicknameStatus.unavailableOffline => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final ok = _result?.ok ?? false;
    return Scaffold(
      appBar: widget.firstRun ? null : AppBar(title: Text(l.nicknameChange)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(24),
              shrinkWrap: true,
              children: [
                if (widget.firstRun) ...[
                  Center(child: Image.asset('assets/app_icon.png', width: 96, height: 96)),
                  const SizedBox(height: 16),
                  Text(l.appTitle, style: theme.textTheme.headlineMedium,
                      textAlign: TextAlign.center),
                  Text(l.appSubtitle, style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center),
                  const SizedBox(height: 32),
                ],
                Text(l.nicknameTitle, style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(l.nicknameSubtitle, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 24),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  maxLength: 16,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.done,
                  onChanged: _onChanged,
                  onSubmitted: (_) => ok ? _submit() : null,
                  decoration: InputDecoration(
                    labelText: l.nicknameHint,
                    helperText: l.nicknameRules,
                    border: const OutlineInputBorder(),
                    errorText: _result != null && !ok ? _message(context) : null,
                    suffixIcon: ok ? const Icon(Icons.check_circle_outline) : null,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: ok && !_saving ? _submit : null,
                  child: Text(widget.firstRun ? l.nicknameConfirm : l.save),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
