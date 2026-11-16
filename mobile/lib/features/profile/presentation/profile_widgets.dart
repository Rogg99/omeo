import 'package:flutter/material.dart' hide Image;
import 'package:flutter/material.dart' as material show Image;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo_api/omeo_api.dart' show MeProfile;

/// Page empilée des paramètres : barre de titre puis contenu défilant.
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    required this.title,
    required this.children,
    super.key,
    this.eyebrow,
    this.trailing,
    this.close = false,
  });

  final String title;
  final String? eyebrow;
  final Widget? trailing;
  final bool close;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            OmeoTopBar(
              title: title,
              eyebrow: eyebrow,
              backLabel: close ? l.commonActionClose : l.commonActionBack,
              close: close,
              trailing: trailing,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Intitulé de groupe aligné sur le contenu des pages de paramètres.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.label, {super.key, this.first = false});

  final String label;

  /// Premier groupe de la page : pas d'espace au-dessus.
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(4, first ? 0 : 24, 4, 10),
        child: Text(
          label.toUpperCase(),
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(letterSpacing: 0.96),
        ),
      ),
    );
  }
}

/// Contenu d'un provider asynchrone : squelette, erreur avec « Réessayer »,
/// puis données.
class AsyncSection<T> extends ConsumerWidget {
  const AsyncSection({
    required this.provider,
    required this.builder,
    required this.errorTitle,
    required this.onRetry,
    super.key,
    this.skeletonHeight = 140,
  });

  final ProviderListenable<AsyncValue<T>> provider;
  final Widget Function(BuildContext context, T value) builder;
  final String errorTitle;
  final VoidCallback onRetry;
  final double skeletonHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return switch (ref.watch(provider)) {
      AsyncValue(:final value?) => builder(context, value),
      AsyncValue(:final error?) => EmptyState(
        icon: OmeoIcons.alert,
        title: errorTitle,
        message: failureMessage(l, error),
        actionLabel: l.commonActionRetry,
        onAction: onRetry,
      ),
      _ => Skeleton(height: skeletonHeight, radius: OmeoTokens.rLg),
    };
  }
}

/// Photo de profil ronde, ou initiales sur fond vert si aucune photo.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({required this.profile, super.key, this.size = 96});

  final MeProfile profile;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.omeo;
    final initials =
        profile.initials ??
        (profile.firstName.isEmpty ? '' : profile.firstName[0]);
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle),
      child: Text(
        initials,
        style: Theme.of(context).textTheme.displaySmall?.copyWith(
          fontSize: size * 0.4,
          color: t.onPrimary,
        ),
      ),
    );
    final url = profile.avatar?.url;
    return ExcludeSemantics(
      child: url == null
          ? fallback
          : ClipOval(
              child: material.Image.network(
                url,
                width: size,
                height: size,
                fit: BoxFit.cover,
                cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                    .round(),
                errorBuilder: (_, _, _) => fallback,
              ),
            ),
    );
  }
}
