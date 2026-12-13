import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo/core/api/api_failure.dart';
import 'package:omeo/core/l10n/error_messages.dart';
import 'package:omeo/core/l10n/formatters.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/core/theme/omeo_theme.dart';
import 'package:omeo/core/theme/tokens.g.dart';
import 'package:omeo/core/widgets/widgets.dart';
import 'package:omeo/features/blog/application/blog_controller.dart';
import 'package:omeo_api/omeo_api.dart';

/// Longueur maximale d'un commentaire (contrat).
const commentMaxLength = 1000;

/// Message d'une écriture refusée : codes attendus d'abord, puis le
/// message générique de l'app.
String commentErrorMessage(AppLocalizations l, Object error) => switch (error) {
  ProblemFailure(code: 'email_not_verified') => l.appBlogVerifyEmail,
  ProblemFailure(code: 'edit_window_closed') => l.appBlogEditClosed,
  ProblemFailure(status: 429) => l.appBlogRateLimited,
  ApiFailure() => failureMessage(l, error),
  _ => l.appBlogActionError,
};

/// Commentaires d'un article : saisie, liste paginée, réponses, likes,
/// modification, suppression et signalement.
class BlogCommentsSection extends ConsumerStatefulWidget {
  const BlogCommentsSection({required this.slug, super.key});

  final String slug;

  @override
  ConsumerState<BlogCommentsSection> createState() =>
      _BlogCommentsSectionState();
}

class _BlogCommentsSectionState extends ConsumerState<BlogCommentsSection> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  ({BlogComment root, BlogComment target})? _replyTo;
  bool _sending = false;
  bool _loadingMore = false;

  BlogComments get _comments =>
      ref.read(blogCommentsProvider(widget.slug).notifier);

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _show(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Exécute une écriture et signale l'échec en message.
  Future<bool> _run(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on Object catch (e) {
      if (mounted) _show(commentErrorMessage(AppLocalizations.of(context), e));
      return false;
    }
  }

  Future<void> _send() async {
    final body = _input.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    final target = _replyTo?.target;
    final ok = await _run(() => _comments.create(body, parent: target));
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (ok) {
        _input.clear();
        _replyTo = null;
      }
    });
    if (ok) {
      _focus.unfocus();
      unawaited(HapticFeedback.lightImpact());
    }
  }

  void _reply(BlogComment root, BlogComment target) {
    setState(() => _replyTo = (root: root, target: target));
    _focus.requestFocus();
  }

  Future<void> _edit(BlogComment comment) async {
    final l = AppLocalizations.of(context);
    final body = await showDialog<String>(
      context: context,
      builder: (_) => _EditDialog(initial: comment.body),
    );
    if (body == null || body.trim().isEmpty || !mounted) return;
    await _run(() => _comments.edit(comment, body.trim()));
    if (mounted) _show(l.appBlogEdited);
  }

  Future<void> _delete(BlogComment comment) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.appBlogDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.commonActionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.commonActionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(() => _comments.delete(comment));
  }

  Future<void> _report(BlogComment comment) async {
    final l = AppLocalizations.of(context);
    final reason = await showOmeoSheet<ReportBlogCommentRequestReasonEnum>(
      context: context,
      title: l.appBlogReportTitle,
      closeLabel: l.commonActionCancel,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (reason, label) in [
            (ReportBlogCommentRequestReasonEnum.spam, l.appBlogReasonSpam),
            (ReportBlogCommentRequestReasonEnum.abuse, l.appBlogReasonAbuse),
            (
              ReportBlogCommentRequestReasonEnum.misinformation,
              l.appBlogReasonMisinformation,
            ),
            (ReportBlogCommentRequestReasonEnum.other, l.appBlogReasonOther),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OmeoButton(
                label: label,
                variant: OmeoButtonVariant.outline,
                size: OmeoButtonSize.medium,
                onPressed: () => Navigator.pop(context, reason),
              ),
            ),
        ],
      ),
    );
    if (reason == null || !mounted) return;
    final ok = await _run(() => _comments.report(comment, reason));
    if (ok && mounted) _show(l.appBlogReported);
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    await _run(_comments.loadMore);
    if (mounted) setState(() => _loadingMore = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final comments = ref.watch(blogCommentsProvider(widget.slug));
    final page = comments.value;
    final replyName = _replyTo?.target.author?.name ?? '';

    final actions = (
      onReply: _reply,
      onEdit: _edit,
      onDelete: _delete,
      onReport: _report,
      onLike: (BlogComment c) => _run(() => _comments.toggleLike(c)),
      onExpand: (BlogComment root) => _run(() => _comments.expandReplies(root)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            page == null
                ? l.appBlogCommentsTitle
                : l.appBlogCommentsCount(page.commentsCount),
            style: text.titleLarge?.copyWith(fontSize: 20),
          ),
        ),
        const SizedBox(height: 12),
        if (_replyTo != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.appBlogReplyingTo(replyName),
                    style: text.bodySmall?.copyWith(color: t.text2),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _replyTo = null),
                  child: Text(l.commonActionCancel),
                ),
              ],
            ),
          ),
        OmeoTextField(
          controller: _input,
          focusNode: _focus,
          hint: _replyTo == null
              ? l.appBlogPlaceholder
              : l.appBlogReplyPlaceholder(replyName),
          maxLines: 4,
          maxLength: commentMaxLength,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                l.appBlogRules,
                style: text.bodySmall?.copyWith(color: t.text3),
              ),
            ),
            const SizedBox(width: 12),
            ValueListenableBuilder(
              valueListenable: _input,
              builder: (context, value, _) => OmeoButton(
                label: l.appBlogSend,
                size: OmeoButtonSize.small,
                expand: false,
                loading: _sending,
                onPressed: value.text.trim().isEmpty ? null : _send,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        switch (comments) {
          AsyncValue(value: final p?) when p.results.isEmpty => Text(
            l.appBlogCommentsEmpty,
            style: text.bodyMedium?.copyWith(color: t.text2),
          ),
          AsyncValue(value: final p?) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final root in p.results) ...[
                _CommentTile(comment: root, root: root, actions: actions),
                for (final reply in root.replies ?? const <BlogComment>[])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 44),
                    child: _CommentTile(
                      comment: reply,
                      root: root,
                      actions: actions,
                    ),
                  ),
                if (root.repliesCount > (root.replies?.length ?? 0))
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 44),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: () => actions.onExpand(root),
                        child: Text(l.appBlogShowReplies(root.repliesCount)),
                      ),
                    ),
                  ),
                Divider(color: t.line, height: 24),
              ],
              if (p.nextCursor != null)
                OmeoButton(
                  label: l.appBlogMore,
                  variant: OmeoButtonVariant.outline,
                  size: OmeoButtonSize.medium,
                  loading: _loadingMore,
                  onPressed: _loadMore,
                ),
            ],
          ),
          AsyncValue(:final error?) => EmptyState(
            icon: OmeoIcons.alert,
            title: l.appBlogActionError,
            message: failureMessage(l, error),
            actionLabel: l.commonActionRetry,
            onAction: () => ref.invalidate(blogCommentsProvider(widget.slug)),
          ),
          _ => const Column(
            children: [
              Skeleton(height: 72, radius: OmeoTokens.rMd),
              SizedBox(height: 12),
              Skeleton(height: 72, radius: OmeoTokens.rMd),
            ],
          ),
        },
      ],
    );
  }
}

typedef _CommentActions = ({
  void Function(BlogComment root, BlogComment target) onReply,
  Future<void> Function(BlogComment) onEdit,
  Future<void> Function(BlogComment) onDelete,
  Future<void> Function(BlogComment) onReport,
  Future<bool> Function(BlogComment) onLike,
  Future<bool> Function(BlogComment) onExpand,
});

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.root,
    required this.actions,
  });

  final BlogComment comment;
  final BlogComment root;
  final _CommentActions actions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;

    if (comment.status == BlogCommentStatusEnum.deleted) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(start: 44, top: 4),
        child: Text(
          l.appBlogDeleted,
          style: text.bodySmall?.copyWith(
            color: t.text3,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }

    final pending = comment.status == BlogCommentStatusEnum.pending;
    final author = comment.author;
    final meta = [
      if (comment.replyToName case final name?) l.appBlogReplyingTo(name),
      context.shortDate(comment.createdAt.toLocal()),
      if (comment.edited) l.appBlogEdited,
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Opacity(
        opacity: pending ? 0.7 : 1,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: CircleAvatar(
                radius: 16,
                backgroundColor: t.primarySoft,
                child: Text(
                  author?.initials ?? '',
                  style: text.labelSmall?.copyWith(
                    color: t.primaryText,
                    fontWeight: OmeoTokens.weightSemibold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: author?.name ?? '',
                          style: const TextStyle(
                            fontWeight: OmeoTokens.weightSemibold,
                          ),
                        ),
                        TextSpan(
                          text: '  $meta',
                          style: TextStyle(color: t.text3),
                        ),
                      ],
                    ),
                    style: text.bodySmall,
                  ),
                  if (pending)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        l.appBlogPending,
                        style: text.bodySmall?.copyWith(color: t.accentText),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(comment.body, style: text.bodyMedium),
                  _CommentActionsRow(
                    comment: comment,
                    root: root,
                    actions: actions,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentActionsRow extends StatelessWidget {
  const _CommentActionsRow({
    required this.comment,
    required this.root,
    required this.actions,
  });

  final BlogComment comment;
  final BlogComment root;
  final _CommentActions actions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    final visible = comment.status == BlogCommentStatusEnum.visible;
    final small = Theme.of(context).textTheme.labelMedium;

    Widget action(String label, VoidCallback onTap) => TextButton(
      style: TextButton.styleFrom(
        foregroundColor: t.text2,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        textStyle: small,
      ),
      onPressed: onTap,
      child: Text(label),
    );

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Semantics(
          button: true,
          toggled: comment.liked,
          label: '${l.appBlogLike}, ${l.appBlogLikes(comment.likesCount)}',
          excludeSemantics: true,
          child: TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: comment.liked ? t.danger : t.text2,
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              textStyle: small,
            ),
            onPressed: visible ? () => actions.onLike(comment) : null,
            icon: OmeoIcon(
              OmeoIcons.heart,
              size: 16,
              color: comment.liked ? t.danger : t.text2,
            ),
            label: Text(context.number(comment.likesCount)),
          ),
        ),
        if (visible)
          action(l.appBlogReply, () => actions.onReply(root, comment)),
        if (comment.canEdit)
          action(l.appBlogEdit, () => unawaited(actions.onEdit(comment))),
        if (comment.isMine)
          action(l.appBlogDelete, () => unawaited(actions.onDelete(comment))),
        if (!comment.isMine && visible)
          action(l.appBlogReport, () => unawaited(actions.onReport(comment))),
      ],
    );
  }
}

class _EditDialog extends StatefulWidget {
  const _EditDialog({required this.initial});

  final String initial;

  @override
  State<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<_EditDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.appBlogEdit),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 5,
        minLines: 2,
        maxLength: commentMaxLength,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.commonActionCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l.appBlogSave),
        ),
      ],
    );
  }
}
