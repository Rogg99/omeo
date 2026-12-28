import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:omeo_annot/app/failures.dart';
import 'package:omeo_annot/features/review/correction_sheet.dart';
import 'package:omeo_annot/features/review/ingredients_sheet.dart';
import 'package:omeo_annot/features/session/annot_repository.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_api/omeo_api.dart' hide Image;
import 'package:omeo_client/api_failure.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/buttons.dart';
import 'package:omeo_ui/widgets/feedback.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';
import 'package:omeo_ui/widgets/surfaces.dart';

/// Prend ou choisit une photo, en JPEG réduit (2 048 px, qualité 85).
typedef PhotoPicker = Future<Uint8List?> Function(ImageSource source);

final photoPickerProvider = Provider<PhotoPicker>((ref) {
  final picker = ImagePicker();
  return (source) async {
    final file = await picker.pickImage(
      source: source,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 85,
      requestFullMetadata: false,
    );
    return file?.readAsBytes();
  };
});

/// Plats du pays de l'annotateur, pour dire ce qu'il mange (aucun texte libre).
final FutureProvider<AnnotationCandidates> countryDishesProvider =
    FutureProvider.autoDispose<AnnotationCandidates>(
      // Clé sans plat : la liste complète des fiches du pays et de la région.
      (ref) => ref.read(annotRepositoryProvider).candidates('none'),
    );

const _consentRequired = 'photo_consent_required';
const _dailyLimit = 'field_photo_limit';

/// Photo de terrain (F7) : l'annotateur photographie son propre repas et
/// donne le plat ; c'est l'étiquette la plus fiable.
class FieldPhotoScreen extends ConsumerStatefulWidget {
  const FieldPhotoScreen({super.key});

  @override
  ConsumerState<FieldPhotoScreen> createState() => _FieldPhotoScreenState();
}

class _FieldPhotoScreenState extends ConsumerState<FieldPhotoScreen> {
  Uint8List? _photo;
  AnnotationCandidatesItemsInner? _dish;
  AnnotationPortion _portion = AnnotationPortion.normal;
  bool _sending = false;

  // Une clé par photo : un renvoi après coupure ne crée pas deux envois.
  String _idempotencyKey = _newKey();

  static String _newKey() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  Future<void> _pick(ImageSource source) async {
    final bytes = await ref.read(photoPickerProvider)(source);
    if (!mounted || bytes == null) return;
    setState(() {
      _photo = bytes;
      _idempotencyKey = _newKey();
    });
  }

  Future<void> _pickDish(AnnotationCandidates dishes) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showOmeoSheet<AnnotationCandidatesItemsInner>(
      context: context,
      title: l10n.annotFieldDishPick,
      builder: (context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final dish in dishes.items)
            ActionChip(
              label: Text(dish.name),
              tooltip: familyLabel(l10n, dish.family),
              onPressed: () => Navigator.of(context).pop(dish),
            ),
        ],
      ),
    );
    if (mounted && picked != null) setState(() => _dish = picked);
  }

  Future<bool> _askConsent() async {
    final l10n = AppLocalizations.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.annotFieldConsentTitle),
        content: Text(l10n.annotFieldConsentBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.annotFieldConsentRefuse),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.annotFieldConsentAccept),
          ),
        ],
      ),
    );
    if (accepted != true) return false;
    await ref.read(annotRepositoryProvider).grantPhotoConsent();
    return true;
  }

  Future<void> _send() async {
    final photo = _photo;
    final dish = _dish;
    if (photo == null || dish == null) return;
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(annotRepositoryProvider);
    setState(() => _sending = true);
    Future<void> upload() => repo.fieldPhoto(
      jpeg: photo,
      dishKey: dish.key,
      portion: _portion,
      idempotencyKey: _idempotencyKey,
    );
    try {
      try {
        await upload();
      } on ProblemFailure catch (e) {
        if (e.code != _consentRequired || !mounted) rethrow;
        if (!await _askConsent()) return;
        await upload();
      }
      if (!mounted) return;
      showOmeoToast(context, l10n.annotFieldSent, icon: OmeoIcons.check);
      context.pop();
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      final message = failure is ProblemFailure && failure.code == _dailyLimit
          ? l10n.annotFieldLimit
          : failureMessage(l10n, failure);
      showOmeoToast(context, message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.omeo;
    final text = Theme.of(context).textTheme;
    final dishes = ref.watch(countryDishesProvider);
    final photo = _photo;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.annotFieldTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            OmeoBanner(
              icon: OmeoIcons.camera,
              tone: OmeoTone.info,
              child: Text(l10n.annotFieldTips),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: ColoredBox(
                  color: t.surface2,
                  child: photo == null
                      ? Center(
                          child: OmeoIcon(
                            OmeoIcons.camera,
                            size: 40,
                            color: t.text3,
                          ),
                        )
                      : Image.memory(photo, fit: BoxFit.cover),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OmeoButton(
                    label: photo == null
                        ? l10n.annotFieldCamera
                        : l10n.annotFieldRetake,
                    icon: OmeoIcons.camera,
                    size: OmeoButtonSize.medium,
                    onPressed: () => _pick(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OmeoButton(
                    label: l10n.annotFieldGallery,
                    icon: OmeoIcons.image,
                    variant: OmeoButtonVariant.outline,
                    size: OmeoButtonSize.medium,
                    onPressed: () => _pick(ImageSource.gallery),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l10n.annotFieldDish, style: text.titleMedium),
            const SizedBox(height: 8),
            OmeoButton(
              label: _dish?.name ?? l10n.annotFieldDishPick,
              variant: OmeoButtonVariant.outline,
              trailingIcon: OmeoIcons.chevD,
              onPressed: switch (dishes) {
                AsyncData(:final value) => () => _pickDish(value),
                _ => null,
              },
            ),
            const SizedBox(height: 20),
            Text(l10n.annotFieldPortion, style: text.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<AnnotationPortion>(
              segments: [
                for (final portion in AnnotationPortion.values)
                  ButtonSegment(
                    value: portion,
                    label: Text(portionLabel(l10n, portion)),
                  ),
              ],
              selected: {_portion},
              onSelectionChanged: (value) =>
                  setState(() => _portion = value.single),
            ),
            const SizedBox(height: 28),
            OmeoButton(
              label: _sending ? l10n.annotFieldSending : l10n.annotFieldSubmit,
              loading: _sending,
              onPressed: photo == null || _dish == null || _sending
                  ? null
                  : _send,
            ),
          ],
        ),
      ),
    );
  }
}
