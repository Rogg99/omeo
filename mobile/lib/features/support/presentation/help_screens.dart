import 'dart:async';

import 'package:flutter/material.dart' hide Image;
import 'package:flutter/material.dart' as material show Image;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/auth/application/session.dart';
import 'package:omeo/features/auth/presentation/auth_widgets.dart';
import 'package:omeo/features/auth/presentation/consent_screens.dart';
import 'package:omeo/features/meals/data/photo_compressor.dart';
import 'package:omeo/features/profile/presentation/goal_labels.dart';
import 'package:omeo/features/profile/presentation/profile_widgets.dart';
import 'package:omeo/features/support/application/support_controllers.dart';
import 'package:omeo/features/support/data/device_details.dart';
import 'package:omeo/features/support/data/support_repository.dart';
import 'package:omeo_api/omeo_api.dart' hide Image;

// ───────────────────────────── SUP-01 ─────────────────────────────

/// Aide et contact (SUP-01) : FAQ cherchable par rubrique, demandes en
/// cours, puis « Nous écrire ».
class HelpScreen extends ConsumerWidget {
  const HelpScreen({
    required this.onWrite,
    required this.onOpenTicket,
    super.key,
  });

  final VoidCallback onWrite;
  final ValueChanged<String> onOpenTicket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final tickets = ref.watch(ticketsProvider).value ?? const [];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            OmeoTopBar(
              title: l.appSupportHelpTitle,
              backLabel: l.commonActionBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  OmeoTextField(
                    hint: l.appSupportSearch,
                    icon: OmeoIcons.search,
                    textInputAction: TextInputAction.search,
                    onChanged: (q) =>
                        ref.read(faqFilterProvider.notifier).query = q,
                  ),
                  const SizedBox(height: OmeoTokens.space4),
                  AsyncSection<List<FaqSection>>(
                    provider: faqProvider,
                    errorTitle: l.appSupportLoadError,
                    onRetry: () => ref.invalidate(faqProvider),
                    skeletonHeight: 260,
                    builder: (context, sections) => _Faq(sections: sections),
                  ),
                  if (tickets.isNotEmpty) ...[
                    GroupLabel(l.appSupportMyRequests),
                    OmeoList(
                      children: [
                        for (final t in tickets)
                          _TicketTile(
                            ticket: t,
                            onTap: () => onOpenTicket(t.id),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: OmeoButton(
                  label: l.appSupportWriteUs,
                  icon: OmeoIcons.message,
                  onPressed: onWrite,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Faq extends ConsumerWidget {
  const _Faq({required this.sections});

  final List<FaqSection> sections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final filter = ref.watch(faqFilterProvider);
    final items = filterFaq(sections, filter);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in sections)
              OmeoChip(
                label: s.category,
                selected: filter.category == s.category,
                onTap: () => ref
                    .read(faqFilterProvider.notifier)
                    .toggleCategory(
                      s.category,
                    ),
              ),
          ],
        ),
        GroupLabel(l.appSupportFaq),
        if (items.isEmpty)
          Semantics(
            liveRegion: true,
            child: Text(
              l.appSupportFaqEmpty,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: context.omeo.text2),
            ),
          )
        else
          OmeoList(children: [for (final item in items) _FaqTile(item: item)]),
      ],
    );
  }
}

/// Question dépliable ; la réponse (Markdown) s'affiche en paragraphes.
class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.item});

  final FaqItem item;

  @override
  Widget build(BuildContext context) {
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        iconColor: t.text3,
        collapsedIconColor: t.text3,
        title: Text(
          item.question,
          style: text.bodyLarge?.copyWith(
            fontSize: 15,
            fontWeight: OmeoTokens.weightSemibold,
          ),
        ),
        children: [
          for (final block in markdownBlocks(item.answer))
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                block.text,
                style: block.heading
                    ? text.titleSmall
                    : text.bodyMedium?.copyWith(color: t.text2),
              ),
            ),
        ],
      ),
    );
  }
}

class _TicketTile extends StatelessWidget {
  const _TicketTile({required this.ticket, required this.onTap});

  final TicketSummary ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return OmeoListTile(
      icon: OmeoIcons.message,
      title: ticket.subject,
      subtitle: l.appSupportTicketUpdated(
        l.appSupportTicketStatus(ticket.status.value),
        context.dateTime(ticket.updatedAt.toLocal()),
      ),
      trailing: ticket.hasUnreadReply ?? false
          ? OmeoTag(l.appSupportTicketNewReply, tone: OmeoTone.accent)
          : null,
      onTap: onTap,
    );
  }
}

// ───────────────────────────── SUP-02 ─────────────────────────────

/// Catégories proposées dans le formulaire (la suppression du compte a son
/// propre parcours).
const List<TicketCategory> _formCategories = [
  TicketCategory.question,
  TicketCategory.technical,
  TicketCategory.billing,
  TicketCategory.suggestion,
  TicketCategory.personalData,
];

/// Longueurs minimales acceptées par l'API (TicketInput).
const _minSubject = 3;
const _minMessage = 10;

/// Formulaire de contact (SUP-02) : email du compte ajouté
/// automatiquement, catégorie, sujet, message, capture facultative.
class ContactScreen extends ConsumerStatefulWidget {
  const ContactScreen({
    required this.onSent,
    super.key,
    this.initialCategory = TicketCategory.question,
  });

  final TicketCategory initialCategory;

  /// Demande créée : son numéro.
  final ValueChanged<String> onSent;

  @override
  ConsumerState<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends ConsumerState<ContactScreen> {
  final _subject = TextEditingController();
  final _message = TextEditingController();
  late TicketCategory _category = widget.initialCategory;
  Uint8List? _screenshot;
  bool _submitted = false;

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  bool get _subjectOk => _subject.text.trim().length >= _minSubject;
  bool get _messageOk => _message.text.trim().length >= _minMessage;

  Future<void> _pickScreenshot() async {
    final l = AppLocalizations.of(context);
    try {
      final bytes = await ref
          .read(ticketSenderProvider.notifier)
          .pickScreenshot();
      if (bytes != null && mounted) setState(() => _screenshot = bytes);
    } on UnreadablePhotoException {
      if (mounted) showOmeoToast(context, l.appProfilePhotoUnreadable);
    }
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    setState(() => _submitted = true);
    if (!_subjectOk || !_messageOk) return;
    final number = await ref.read(ticketSenderProvider.notifier).send((
      category: _category,
      subject: _subject.text,
      message: _message.text,
      screenshot: _screenshot,
    ));
    if (!mounted) return;
    if (number == null) {
      showOmeoToast(
        context,
        failureMessage(l, ref.read(ticketSenderProvider).error!),
      );
      return;
    }
    unawaited(HapticFeedback.lightImpact());
    widget.onSent(number);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final me = ref.watch(meProvider).value;
    final details = ref.watch(deviceDetailsProvider).value;
    final sending = ref.watch(ticketSenderProvider).isLoading;

    return BottomActionsScaffold(
      header: OmeoTopBar(
        title: l.appSupportContactTitle,
        backLabel: l.commonActionClose,
        close: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (me != null)
            OmeoCard(
              variant: OmeoCardVariant.soft,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  ProfileAvatar(profile: me.profile, size: 44),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${me.profile.firstName} ${me.profile.lastName}',
                          style: text.titleSmall,
                        ),
                        Text(
                          me.email,
                          style: text.bodySmall?.copyWith(color: t.text2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 8),
            child: Text(
              l.appSupportCategory,
              style: text.labelMedium?.copyWith(color: t.text2),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in _formCategories)
                OmeoChip(
                  label: l.appSupportCategoryName(c.value),
                  selected: _category == c,
                  onTap: () => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: OmeoTokens.space4),
          OmeoTextField(
            controller: _subject,
            label: l.appSupportSubject,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            state: _submitted && !_subjectOk
                ? OmeoFieldState.error
                : OmeoFieldState.normal,
            error: _submitted && !_subjectOk ? l.appSupportSubjectShort : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: OmeoTokens.space3),
          OmeoTextField(
            controller: _message,
            label: l.appSupportMessage,
            maxLines: 6,
            maxLength: 5000,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            state: _submitted && !_messageOk
                ? OmeoFieldState.error
                : OmeoFieldState.normal,
            error: _submitted && !_messageOk ? l.appSupportMessageShort : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: OmeoTokens.space3),
          _ScreenshotCard(
            screenshot: _screenshot,
            onPick: () => unawaited(_pickScreenshot()),
            onRemove: () => setState(() => _screenshot = null),
          ),
          if (details != null) ...[
            const SizedBox(height: OmeoTokens.space3),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OmeoIcon(OmeoIcons.info, size: 14, color: t.text3),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.appSupportTechInfo(
                      details.appVersion,
                      '${details.device}, ${details.os}',
                    ),
                    style: text.bodySmall?.copyWith(color: t.text3),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      actions: [
        OmeoButton(
          label: l.appSupportSend,
          icon: OmeoIcons.send,
          loading: sending,
          onPressed: sending ? null : () => unawaited(_send()),
        ),
      ],
    );
  }
}

/// Capture d'écran facultative : bouton d'ajout ou aperçu à retirer.
class _ScreenshotCard extends StatelessWidget {
  const _ScreenshotCard({
    required this.screenshot,
    required this.onPick,
    required this.onRemove,
  });

  final Uint8List? screenshot;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final shot = screenshot;
    return OmeoCard(
      padding: const EdgeInsets.all(12),
      onTap: shot == null ? onPick : null,
      semanticLabel: shot == null ? l.appSupportAttach : null,
      child: Row(
        children: [
          if (shot == null)
            const BadgeIcon(OmeoIcons.image, tone: OmeoTone.neutral)
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: material.Image.memory(
                shot,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                cacheWidth: 132,
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              shot == null ? l.appSupportAttach : l.appSupportAttachmentAdded,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: t.text2),
            ),
          ),
          if (shot != null)
            OmeoIconButton(
              icon: OmeoIcons.x,
              small: true,
              ghost: true,
              semanticLabel: l.appSupportAttachmentRemove,
              onPressed: onRemove,
            ),
        ],
      ),
    );
  }
}

// ───────────────────────────── SUP-03 ─────────────────────────────

/// Message envoyé (SUP-03) : délai de réponse et canal.
class TicketSentScreen extends ConsumerWidget {
  const TicketSentScreen({required this.onDone, super.key, this.number});

  final String? number;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final email = ref.watch(meProvider).value?.email ?? '';
    return BottomActionsScaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: 120),
        child: Column(
          children: [
            const HeroBadge(OmeoIcons.send, size: 96),
            const SizedBox(height: OmeoTokens.space6),
            Semantics(
              header: true,
              child: Text(l.appSupportSentTitle, style: text.headlineLarge),
            ),
            const SizedBox(height: OmeoTokens.space2),
            Text(
              l.appSupportSentBody(email),
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: t.text2),
            ),
            if (number != null) ...[
              const SizedBox(height: OmeoTokens.space4),
              OmeoTag(l.appSupportSentNumber(number!), tone: OmeoTone.neutral),
            ],
          ],
        ),
      ),
      actions: [OmeoButton(label: l.commonActionBack, onPressed: onDone)],
    );
  }
}

// ───────────────────────────── SUP-04 ─────────────────────────────

/// Réponse du support (SUP-04) : fil de la demande, sans les notes
/// internes.
class TicketScreen extends ConsumerWidget {
  const TicketScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final ticket = ref.watch(ticketProvider(id));
    final detail = ticket.value;
    return SettingsPage(
      title: detail?.subject ?? l.appSupportHelpTitle,
      eyebrow: detail == null ? null : l.appSupportTicketTitle(detail.number),
      children: [
        AsyncSection<TicketDetail>(
          provider: ticketProvider(id),
          errorTitle: l.appSupportLoadError,
          onRetry: () => ref.invalidate(ticketProvider(id)),
          skeletonHeight: 260,
          builder: (context, t) => _Thread(ticket: t),
        ),
      ],
    );
  }
}

class _Thread extends StatelessWidget {
  const _Thread({required this.ticket});

  final TicketDetail ticket;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final category = ticket.category;
    final messages = ticket.messages.where(
      (m) => m.direction != TicketDetailAllOfMessagesDirectionEnum.internalNote,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            OmeoTag(
              l.appSupportTicketStatus(ticket.status.value),
              tone: OmeoTone.accent,
            ),
            if (category != null) ...[
              const SizedBox(width: 10),
              Text(
                l.appSupportCategoryName(category.value),
                style: text.bodySmall?.copyWith(color: t.text3),
              ),
            ],
          ],
        ),
        for (final m in messages) ...[
          const SizedBox(height: OmeoTokens.space3),
          _Message(message: m),
        ],
        const SizedBox(height: OmeoTokens.space4),
        if (ticket.status == TicketStatus.closed)
          OmeoBanner(
            icon: OmeoIcons.info,
            tone: OmeoTone.info,
            child: Text(l.appSupportReplyClosed),
          )
        else
          _ReplyBox(ticketId: ticket.id),
      ],
    );
  }
}

/// Réponse au support dans le fil (SUP-04).
class _ReplyBox extends ConsumerStatefulWidget {
  const _ReplyBox({required this.ticketId});

  final String ticketId;

  @override
  ConsumerState<_ReplyBox> createState() => _ReplyBoxState();
}

class _ReplyBoxState extends ConsumerState<_ReplyBox> {
  final _body = TextEditingController();

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    final replier = ref.read(ticketReplierProvider.notifier);
    final ok = await replier.reply(widget.ticketId, _body.text);
    if (!mounted) return;
    if (ok) {
      _body.clear();
      showOmeoToast(context, l.appSupportReplySent);
      return;
    }
    final error = ref.read(ticketReplierProvider).error!;
    showOmeoToast(
      context,
      error is ProblemFailure && error.code == ProblemCodes.ticketClosed
          ? l.appSupportReplyClosed
          : failureMessage(l, error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sending = ref.watch(ticketReplierProvider).isLoading;
    final ready = _body.text.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OmeoTextField(
          controller: _body,
          label: l.appSupportReplyLabel,
          hint: l.appSupportReplyHint,
          maxLines: 4,
          maxLength: 5000,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: OmeoTokens.space3),
        OmeoButton(
          label: l.appSupportReplySend,
          icon: OmeoIcons.send,
          size: OmeoButtonSize.medium,
          loading: sending,
          onPressed: sending || !ready ? null : () => unawaited(_send()),
        ),
      ],
    );
  }
}

/// Bulle d'un message : la tienne décalée vers la fin, celle de l'équipe
/// vers le début.
class _Message extends StatelessWidget {
  const _Message({required this.message});

  final TicketDetailAllOfMessages message;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final mine =
        message.direction == TicketDetailAllOfMessagesDirectionEnum.inbound;
    final date = context.dateTime(message.createdAt.toLocal());
    final author = message.author;
    final byline = mine
        ? l.appSupportMessageYou(date)
        : author == null
        ? l.appSupportMessageTeamDefault(date)
        : l.appSupportMessageTeam(author, date);
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: mine ? 40 : 0,
        end: mine ? 0 : 40,
      ),
      child: OmeoCard(
        variant: mine ? OmeoCardVariant.sunk : OmeoCardVariant.surface,
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (!mine) ...[
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: t.contrast,
                        shape: BoxShape.circle,
                      ),
                      child: OmeoLogo(
                        size: 16,
                        color: t.onContrast,
                        withText: false,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      byline,
                      style: text.bodySmall?.copyWith(color: t.text3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: OmeoTokens.space2),
              Text(message.body, style: text.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
