// presentation/pages/profile_page.dart
// SOLID-SRP: única responsabilidad — ver y editar el perfil del usuario.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/l10n.dart';
import '../providers/auth_provider.dart';
import '../providers/backup_provider.dart';
import '../widgets/language_switcher.dart';
import '../providers/tema_provider.dart';
import '../components/ui/app_toast.dart';
import '../components/ui/avatar_catalog.dart';
import '../components/ui/user_avatar.dart';
import '../widgets/inactividad_overlay.dart';

import 'terminos_page.dart';
import 'politica_datos_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _usernameCtrl;
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _obscure = true;

  @override
  void initState() {
    super.initState();

    final user = context.read<AuthProvider>().user;

    _nombreCtrl = TextEditingController(
      text: user?.nombre ?? '',
    );

    _usernameCtrl = TextEditingController(
      text: user?.username ?? '',
    );
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _usernameCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final user = auth.user;

    final nombre = _nombreCtrl.text.trim();
    final username = _usernameCtrl.text.trim();
    final password = _passCtrl.text;

    // Solo enviamos lo que realmente cambió.
    final ok = await auth.updateProfile(
      nombre: nombre != user?.nombre ? nombre : null,
      username: username != user?.username ? username : null,
      password: password.isNotEmpty ? password : null,
    );

    if (!mounted) return;

    if (ok) {
      _passCtrl.clear();
      _confirmCtrl.clear();

      AppToast.show(
        context,
        context.l10n.profileUpdated,
        type: ToastType.success,
      );
    } else {
      AppToast.show(
        context,
        auth.error ?? context.l10n.profileUpdateError,
        type: ToastType.error,
      );
    }
  }

  /// Ventana para elegir un avatar del catálogo (o quitar el que ya se eligió).
  Future<void> _elegirAvatar() async {
    final auth = context.read<AuthProvider>();
    final actual = auth.user?.fotoUrl;
    final inicial = _inicial(auth.user?.nombre, auth.user?.username);

    final elegido = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return AlertDialog(
          backgroundColor: Theme.of(ctx).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            ctx.l10n.profileAvatarTitle,
            style: TextStyle(color: cs.onSurface),
          ),
          content: SizedBox(
            width: 320,
            child: SingleChildScrollView(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (final item in AvatarCatalog.items)
                    InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(ctx).pop(item.valor),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            width: 3,
                            color: item.valor == actual
                                ? cs.primary
                                : Colors.transparent,
                          ),
                        ),
                        child: UserAvatar(
                          fotoUrl: item.valor,
                          inicial: inicial,
                          radius: 26,
                          fondo: cs.primary,
                          texto: cs.onPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            if (AvatarCatalog.esAvatar(actual))
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(''),
                child: Text(ctx.l10n.profileAvatarRemove),
              ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(ctx.l10n.commonCancel),
            ),
          ],
        );
      },
    );

    if (elegido == null || elegido == actual || !mounted) return;

    final ok = await auth.updateProfile(fotoUrl: elegido);

    if (!mounted) return;

    AppToast.show(
      context,
      ok
          ? context.l10n.profileAvatarUpdated
          : (auth.error ?? context.l10n.profileUpdateError),
      type: ok ? ToastType.success : ToastType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final auth = context.watch<AuthProvider>();

    // Si la sesión se cerró, por ejemplo por inactividad,
    // volvemos al inicio.
    if (!auth.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).popUntil((r) => r.isFirst);
        }
      });
    }

    final user = auth.user;

    return InactividadOverlay(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(context.l10n.profileTitle),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ─────────────────────────────
                // Avatar y datos básicos
                // ─────────────────────────────
                Center(
                  child: Semantics(
                    button: true,
                    label: context.l10n.profileAvatarChange,
                    child: GestureDetector(
                      onTap: auth.loading ? null : _elegirAvatar,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          UserAvatar(
                            fotoUrl: user?.fotoUrl,
                            inicial: _inicial(user?.nombre, user?.username),
                            radius: 45,
                            fondo: cs.primary,
                            texto: cs.onPrimary,
                            fontSize: 34,
                          ),
                          // Lapicito: indica que el avatar se puede cambiar
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: cs.surface,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: cs.outlineVariant,
                                ),
                              ),
                              child: Icon(
                                Icons.edit_rounded,
                                size: 14,
                                color: cs.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Nombre
                Center(
                  child: Text(
                    user?.nombre ?? '',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                ),

                const SizedBox(height: 4),

                // Username
                Center(
                  child: Text(
                    '@${user?.username ?? ''}',
                    style: TextStyle(
                      fontSize: 13,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                // Email
                Center(
                  child: Text(
                    user?.email ?? '',
                    style: TextStyle(
                      fontSize: 13,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Estado de la cuenta
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: user?.activo == true
                          ? Colors.green.withValues(alpha: 0.12)
                          : Colors.red.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      user?.activo == true
                          ? context.l10n.profileAccountActive
                          : context.l10n.profileAccountInactive,
                      style: TextStyle(
                        color: user?.activo == true
                            ? Colors.green.shade600
                            : Colors.red.shade600,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                if (user?.createdAt != null) ...[
                  const SizedBox(height: 6),
                  Center(
                    child: Text(
                      context.l10n
                          .profileMemberSince(_formatDate(user!.createdAt!)),
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 28),

                // ─────────────────────────────
                // Datos personales
                // ─────────────────────────────
                _titulo(
                  context,
                  context.l10n.profilePersonalData,
                ),

                TextFormField(
                  controller: _nombreCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: context.l10n.authFullName,
                    prefixIcon: const Icon(
                      Icons.badge_outlined,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return context.l10n.authNameRequired;
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 14),

                TextFormField(
                  controller: _usernameCtrl,
                  decoration: InputDecoration(
                    labelText: context.l10n.profileUsername,
                    prefixIcon: const Icon(
                      Icons.person_outline_rounded,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return context.l10n.profileUsernameRequired;
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // ─────────────────────────────
                // Cambio de contraseña
                // ─────────────────────────────
                _titulo(
                  context,
                  context.l10n.profileChangePasswordOptional,
                ),

                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: context.l10n.profileNewPassword,
                    prefixIcon: const Icon(
                      Icons.lock_outline_rounded,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscure = !_obscure;
                        });
                      },
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return null;
                    }

                    if (v.length < 6) {
                      return context.l10n.authPasswordMin;
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 14),

                TextFormField(
                  controller: _confirmCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: context.l10n.authConfirmPassword,
                    prefixIcon: const Icon(
                      Icons.lock_outline_rounded,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (v) {
                    if (_passCtrl.text.isEmpty && (v == null || v.isEmpty)) {
                      return null;
                    }

                    if (v != _passCtrl.text) {
                      return context.l10n.authPasswordsMismatch;
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // ─────────────────────────────
                // Guardar cambios
                // ─────────────────────────────
                ElevatedButton(
                  onPressed: auth.loading ? null : _guardar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: auth.loading
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: cs.onPrimary,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          context.l10n.profileSaveChanges,
                        ),
                ),

                const SizedBox(height: 32),

                // ─────────────────────────────
                // Apariencia
                // ─────────────────────────────
                _titulo(
                  context,
                  context.l10n.profileAppearance,
                ),

                Consumer<TemaProvider>(
                  builder: (_, temaP, __) {
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _chipTema(
                          temaP,
                          'claro',
                          context.l10n.profileThemeLight,
                        ),
                        _chipTema(
                          temaP,
                          'oscuro',
                          context.l10n.profileThemeDark,
                        ),
                        _chipTema(
                          temaP,
                          'operagx',
                          context.l10n.profileThemeGamer,
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 32),

                // ─────────────────────────────
                // Idioma
                // ─────────────────────────────
                _titulo(
                  context,
                  context.l10n.profileLanguage,
                ),

                const LanguageSwitcher(),

                const SizedBox(height: 32),

                // ─────────────────────────────
                // Mis datos (copia de seguridad)
                // ─────────────────────────────
                _titulo(
                  context,
                  context.l10n.profileMyData,
                ),

                Text(
                  context.l10n.profileBackupDescription,
                  style: TextStyle(
                    fontSize: 13,
                    color: cs.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 12),

                Consumer<BackupProvider>(
                  builder: (_, backup, __) {
                    return OutlinedButton.icon(
                      onPressed: backup.descargando
                          ? null
                          : () async {
                              final ok = await backup.descargar(
                                idioma: Localizations.localeOf(context)
                                    .languageCode,
                              );
                              if (!mounted) return;
                              AppToast.show(
                                context,
                                ok
                                    ? context.l10n.profileBackupDownloaded
                                    : (backup.error ??
                                        context.l10n.profileBackupError),
                                type: ok ? ToastType.success : ToastType.error,
                              );
                            },
                      icon: backup.descargando
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: cs.onSurface,
                              ),
                            )
                          : const Icon(Icons.download_rounded),
                      label: Text(
                        backup.descargando
                            ? context.l10n.profileBackupGenerating
                            : context.l10n.profileBackupDownload,
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: cs.onSurface,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 32),

                // ─────────────────────────────
                // Información legal
                // ─────────────────────────────
                _titulo(
                  context,
                  context.l10n.profileLegalInfo,
                ),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.description_outlined,
                    color: cs.primary,
                  ),
                  title: Text(
                    context.l10n.authTermsLink,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const TerminosPage(),
                      ),
                    );
                  },
                ),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.privacy_tip_outlined,
                    color: cs.primary,
                  ),
                  title: Text(
                    context.l10n.profileDataPolicy,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PoliticaDatosPage(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _chipTema(
    TemaProvider temaP,
    String valor,
    String etiqueta,
  ) {
    return ChoiceChip(
      label: Text(etiqueta),
      selected: temaP.tema == valor,
      onSelected: (_) => temaP.setTema(valor),
    );
  }

  Widget _titulo(
    BuildContext context,
    String texto,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }

  String _inicial(
    String? nombre,
    String? username,
  ) {
    final base = (nombre != null && nombre.trim().isNotEmpty)
        ? nombre.trim()
        : (username ?? '').trim();

    return base.isEmpty ? '?' : base[0].toUpperCase();
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
