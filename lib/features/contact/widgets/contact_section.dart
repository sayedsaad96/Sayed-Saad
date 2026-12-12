import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sayed_saad_portfolio/core/config/site_config.dart';
import 'package:sayed_saad_portfolio/core/design/motion.dart';
import 'package:sayed_saad_portfolio/core/design/tokens.dart';
import 'package:sayed_saad_portfolio/core/design/typography.dart';
import 'package:sayed_saad_portfolio/core/l10n/app_localizations.dart';
import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';
import 'package:sayed_saad_portfolio/core/widgets/cairo_clock.dart';
import 'package:sayed_saad_portfolio/core/widgets/glyphs.dart';
import 'package:sayed_saad_portfolio/core/widgets/portfolio_link.dart';
import 'package:sayed_saad_portfolio/core/widgets/section_shell.dart';
import 'package:sayed_saad_portfolio/features/contact/application/contact_controller.dart';
import 'package:sayed_saad_portfolio/features/contact/domain/contact_models.dart';
import 'package:sayed_saad_portfolio/features/content/domain/content_models.dart';

/// Closing stage: how to reach the studio directly, and the inquiry form on
/// a translucent sheet.
class ContactSection extends ConsumerStatefulWidget {
  const ContactSection({super.key, this.sectionKey});

  final Key? sectionKey;

  @override
  ConsumerState<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends ConsumerState<ContactSection> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _honeypotController = TextEditingController();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _messageFocus = FocusNode();

  final Set<String> _copiedChannels = <String>{};

  @override
  void initState() {
    super.initState();
    _nameFocus.addListener(_onNameFocusChange);
    _emailFocus.addListener(_onEmailFocusChange);
    _messageFocus.addListener(_onMessageFocusChange);
  }

  void _onNameFocusChange() {
    if (!_nameFocus.hasFocus) {
      ref
          .read(contactControllerProvider.notifier)
          .validateNameField(_nameController.text);
    }
  }

  void _onEmailFocusChange() {
    if (!_emailFocus.hasFocus) {
      ref
          .read(contactControllerProvider.notifier)
          .validateEmailField(_emailController.text);
    }
  }

  void _onMessageFocusChange() {
    if (!_messageFocus.hasFocus) {
      ref
          .read(contactControllerProvider.notifier)
          .validateMessageField(_messageController.text);
    }
  }

  Future<void> _copyChannelValue(String channelId, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    setState(() => _copiedChannels.add(channelId));
    Future<void>.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _copiedChannels.remove(channelId));
      }
    });
  }

  List<Widget> _buildDirectChannelBlock({
    required BuildContext context,
    required String channelId,
    required String heading,
    required String displayValue,
    required Uri uri,
    required String copyLabel,
    required String copiedLabel,
    String? linkSemanticLabel,
  }) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final caption = type.overline().copyWith(color: colors.textMuted);
    final copied = _copiedChannels.contains(channelId);

    return <Widget>[
      AtelierPlate(
        borderRadius: Radii.card,
        backgroundColor: colors.nightRaised.withValues(alpha: 0.85),
        borderColor: copied
            ? colors.successOnForest.withValues(alpha: 0.6)
            : colors.lineStrong,
        accentColor: copied ? colors.successOnForest : colors.nileLight,
        spotlight: true,
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(heading, style: caption),
            const SizedBox(height: Spacing.xs),
            // Keep the contact value on one line by scaling down inside narrow
            // columns instead of breaking mid-address or mid-number.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: PortfolioTextLink(
                label: bidiIsolate(displayValue),
                externalUri: uri,
                textStyle: type.lead20,
                showArrow: true,
                semanticLabel: linkSemanticLabel,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            PortfolioButton(
              label: copied ? copiedLabel : copyLabel,
              variant: PortfolioButtonVariant.secondary,
              leading: GlyphIcon(
                copied ? Glyph.check : Glyph.copy,
                size: 18,
                color: copied ? colors.successOnForest : colors.textPrimary,
              ),
              onPressed: () => _copyChannelValue(channelId, displayValue),
            ),
          ],
        ),
      ),
      const SizedBox(height: Spacing.md),
    ];
  }

  @override
  void dispose() {
    _nameFocus
      ..removeListener(_onNameFocusChange)
      ..dispose();
    _emailFocus
      ..removeListener(_onEmailFocusChange)
      ..dispose();
    _messageFocus
      ..removeListener(_onMessageFocusChange)
      ..dispose();
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    _honeypotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final config = ref.watch(siteConfigProvider);

    return SectionShell(
      sectionKey: widget.sectionKey,
      surface: SectionSurface.stage,
      topPadding: Spacing.xxxl,
      bottomPadding: Spacing.xxxl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Keep the address column wide enough for the email on one line;
          // below this the two columns stack instead of breaking the address.
          final isTwoCol = constraints.maxWidth >= 900;

          final channels = ScrollReveal(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  indexLabel: '06',
                  eyebrow: l10n.sectionContactEyebrow,
                  title: l10n.sectionContactTitle,
                  lead: l10n.sectionContactLead,
                  useDisplayXl: true,
                ),
                const SizedBox(height: Spacing.xxl),
                _buildChannels(context, l10n, config),
              ],
            ),
          );

          final formSheet = ScrollReveal(
            index: 1,
            child: _buildFormSheet(context, l10n, config),
          );

          if (!isTwoCol) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                channels,
                const SizedBox(height: Spacing.xl),
                formSheet,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: channels),
              const SizedBox(width: Spacing.xxl),
              Expanded(flex: 7, child: formSheet),
            ],
          );
        },
      ),
    );
  }

  /// The direct route: the address set large with a way to copy it, then the
  /// public profiles as pills.
  Widget _buildChannels(
    BuildContext context,
    AppLocalizations l10n,
    SiteConfig config,
  ) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final caption = type.overline().copyWith(color: colors.textMuted);

    final profiles = <Widget>[
      if (config.linkedinUrl != null)
        PortfolioTextLink(
          label: l10n.linkLinkedIn,
          externalUri: config.linkedinUrl,
          showArrow: true,
          pill: true,
          outlined: true,
        ),
      if (config.githubUrl != null)
        PortfolioTextLink(
          label: l10n.linkGitHub,
          externalUri: config.githubUrl,
          showArrow: true,
          pill: true,
          outlined: true,
        ),
      if (config.googlePlayUrl != null)
        PortfolioTextLink(
          label: l10n.linkGooglePlay,
          externalUri: config.googlePlayUrl,
          showArrow: true,
          pill: true,
          outlined: true,
        ),
      if (config.whatsappUri != null)
        PortfolioTextLink(
          label: l10n.linkWhatsApp,
          externalUri: config.whatsappUri,
          showArrow: true,
          pill: true,
          outlined: true,
        ),
      if (config.cvUrl != null)
        PortfolioTextLink(
          label: l10n.linkDownloadCv,
          externalUri: config.cvUrl,
          showArrow: true,
          pill: true,
          outlined: true,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (config.contactEmail != null && config.emailUri != null)
          ..._buildDirectChannelBlock(
            context: context,
            channelId: 'email',
            heading: l10n.contactEmailLabel,
            displayValue: config.contactEmail!,
            uri: config.emailUri!,
            copyLabel: l10n.contactCopyEmailButton,
            copiedLabel: l10n.contactEmailCopied,
          ),
        if (config.whatsappDisplayNumber != null && config.whatsappUri != null)
          ..._buildDirectChannelBlock(
            context: context,
            channelId: 'whatsapp',
            heading: l10n.contactWhatsappLabel,
            displayValue: config.whatsappDisplayNumber!,
            uri: config.whatsappUri!,
            copyLabel: l10n.contactCopyWhatsappButton,
            copiedLabel: l10n.contactWhatsappCopied,
            linkSemanticLabel:
                '${l10n.contactWhatsappLabel}: ${config.whatsappDisplayNumber!}',
          ),
        Text(l10n.contactChannelsHeading, style: caption),
        const SizedBox(height: Spacing.sm),
        Wrap(spacing: Spacing.xs, runSpacing: Spacing.xs, children: profiles),
        const SizedBox(height: Spacing.xl),
        Container(height: 1, color: colors.line),
        const SizedBox(height: Spacing.md),
        Wrap(
          spacing: Spacing.md,
          runSpacing: Spacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const CairoClock(),
            Text(
              l10n.siteLocationCairo,
              style: type.label14.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFormSheet(
    BuildContext context,
    AppLocalizations l10n,
    SiteConfig config,
  ) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final formState = ref.watch(contactControllerProvider);
    final selectedType = ref.watch(contactDraftProvider);
    final localeCode = Localizations.localeOf(context).languageCode;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final enabled = config.isContactFormEnabled;
    final submitting = formState.status == ContactSubmissionStatus.submitting;

    return LayoutBuilder(
      builder: (context, constraints) {
        // The sheet tightens up once the form column becomes the full width
        // of a phone, so fields keep as much room as possible.
        final pad =
            LayoutTier.fromWidth(constraints.maxWidth) == LayoutTier.compact
            ? Spacing.lg
            : Spacing.xl;

        return AtelierPlate(
          borderRadius: Radii.panel,
          backgroundColor: colors.nightRaised.withValues(alpha: 0.92),
          borderColor: colors.lineStrong,
          accentColor: colors.sand,
          spotlight: true,
          padding: EdgeInsets.all(pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 24,
                    height: 2,
                    decoration: BoxDecoration(
                      borderRadius: Radii.pill,
                      gradient: LinearGradient(
                        colors: <Color>[colors.sand, colors.nileLight],
                      ),
                    ),
                  ),
                  const SizedBox(width: Spacing.sm),
                  Text(
                    '06 / ${l10n.contactFormTitle}',
                    style: type.telemetry(color: colors.sand),
                  ),
                ],
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                l10n.contactFormTitle,
                style: type.heading24.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                l10n.contactTrustNote,
                style: type.body16.copyWith(color: colors.textMuted),
              ),
              const SizedBox(height: Spacing.md),
              if (!enabled) ...[
                Semantics(
                  liveRegion: true,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(Spacing.md),
                    decoration: BoxDecoration(
                      borderRadius: Radii.card,
                      border: Border.all(color: colors.line),
                    ),
                    child: Text(
                      l10n.contactFormDisabledNotice,
                      style: type.body16.copyWith(color: colors.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(height: Spacing.md),
              ],
              AnimatedSwitcher(
                duration: disableAnimations ? Duration.zero : MotionTokens.base,
                child: formState.status == ContactSubmissionStatus.success
                    ? KeyedSubtree(
                        key: const ValueKey('contactSuccess'),
                        child: _FeedbackBanner(
                          title: l10n.contactSuccessTitle,
                          body: l10n.contactSuccessBody,
                          color: colors.successOnForest,
                          actionLabel: l10n.contactResetButton,
                          onAction: () {
                            _nameController.clear();
                            _emailController.clear();
                            _messageController.clear();
                            ref
                                .read(contactControllerProvider.notifier)
                                .reset();
                          },
                        ),
                      )
                    : KeyedSubtree(
                        key: const ValueKey('contactFormBody'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (formState.status ==
                                ContactSubmissionStatus.error) ...[
                              _FeedbackBanner(
                                title: l10n.contactErrorTitle,
                                body: l10n.contactErrorBody,
                                color: colors.errorOnForest,
                                actionLabel: l10n.contactRetryButton,
                                onAction: () =>
                                    _submitForm(localeCode, selectedType),
                                fallbackLinks: <({String label, Uri uri})>[
                                  if (config.contactEmail != null)
                                    (
                                      label: l10n.contactEmailInsteadButton,
                                      uri: inquiryMailtoUri(
                                        recipientEmail: config.contactEmail!,
                                        name: _nameController.text,
                                        email: _emailController.text,
                                        projectTypeLabel: _projectTypeLabel(
                                          l10n,
                                          selectedType,
                                        ),
                                        message: _messageController.text,
                                      ),
                                    ),
                                  if (config.whatsappNumber != null)
                                    (
                                      label: l10n.contactWhatsappInsteadButton,
                                      uri: inquiryWhatsappUri(
                                        whatsappNumber: config.whatsappNumber!,
                                        name: _nameController.text,
                                        email: _emailController.text,
                                        projectTypeLabel: _projectTypeLabel(
                                          l10n,
                                          selectedType,
                                        ),
                                        message: _messageController.text,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: Spacing.md),
                            ],
                            _HiddenHoneypotField(
                              controller: _honeypotController,
                            ),
                            _FieldLabel(label: l10n.contactFieldNameLabel),
                            const SizedBox(height: Spacing.xxs),
                            TextField(
                              controller: _nameController,
                              focusNode: _nameFocus,
                              enabled: enabled && !submitting,
                              textInputAction: TextInputAction.next,
                              autofillHints: const <String>[AutofillHints.name],
                              decoration: InputDecoration(
                                hintText: l10n.contactFieldNameHint,
                              ),
                            ),
                            _LiveErrorText(
                              errorText: _errorMessage(
                                l10n,
                                formState.nameError,
                              ),
                            ),
                            const SizedBox(height: Spacing.md),
                            _FieldLabel(label: l10n.contactFieldEmailLabel),
                            const SizedBox(height: Spacing.xxs),
                            TextField(
                              controller: _emailController,
                              focusNode: _emailFocus,
                              enabled: enabled && !submitting,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const <String>[
                                AutofillHints.email,
                              ],
                              decoration: InputDecoration(
                                hintText: l10n.contactFieldEmailHint,
                              ),
                            ),
                            _LiveErrorText(
                              errorText: _errorMessage(
                                l10n,
                                formState.emailError,
                              ),
                            ),
                            const SizedBox(height: Spacing.md),
                            _FieldLabel(label: l10n.contactFieldTypeLabel),
                            const SizedBox(height: Spacing.xs),
                            // Project type as a segmented control: one well,
                            // one visibly selected segment.
                            Container(
                              padding: const EdgeInsets.all(Spacing.xxs),
                              decoration: BoxDecoration(
                                color: colors.nightDeep.withValues(alpha: 0.5),
                                borderRadius: Radii.control,
                                border: Border.all(color: colors.line),
                              ),
                              child: Wrap(
                                spacing: Spacing.xxs,
                                runSpacing: Spacing.xxs,
                                children: [
                                  for (final projectType
                                      in InquiryProjectType.values)
                                    _TypeChip(
                                      label: _projectTypeLabel(
                                        l10n,
                                        projectType,
                                      ),
                                      selected: selectedType == projectType,
                                      enabled: enabled && !submitting,
                                      onSelected: () => ref
                                          .read(contactDraftProvider.notifier)
                                          .selectProjectType(projectType),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: Spacing.md),
                            _FieldLabel(label: l10n.contactFieldMessageLabel),
                            const SizedBox(height: Spacing.xxs),
                            TextField(
                              controller: _messageController,
                              focusNode: _messageFocus,
                              enabled: enabled && !submitting,
                              minLines: 4,
                              maxLines: 6,
                              decoration: InputDecoration(
                                hintText: l10n.contactFieldMessageHint,
                              ),
                            ),
                            _LiveErrorText(
                              errorText: _errorMessage(
                                l10n,
                                formState.messageError,
                              ),
                            ),
                            const SizedBox(height: Spacing.lg),
                            PortfolioButton(
                              label: submitting
                                  ? l10n.contactSubmittingButton
                                  : l10n.contactSubmitButton,
                              trailingArrow: !submitting,
                              magnetic: enabled && !submitting,
                              onPressed: (enabled && !submitting)
                                  ? () => _submitForm(localeCode, selectedType)
                                  : null,
                            ),
                            const SizedBox(height: Spacing.lg),
                            Container(height: 1, color: colors.line),
                            const SizedBox(height: Spacing.md),
                            Text(
                              l10n.contactNextStepsHeading,
                              style: type.overline().copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                            const SizedBox(height: Spacing.xs),
                            for (final entry in <String>[
                              l10n.contactNextStepOne,
                              l10n.contactNextStepTwo,
                              l10n.contactNextStepThree,
                            ].asMap().entries)
                              Padding(
                                padding: const EdgeInsets.only(top: Spacing.xs),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        bidiIsolate('0${entry.key + 1}'),
                                        style: type.telemetry(
                                          color: colors.nileLight,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: Spacing.sm),
                                    Expanded(
                                      child: Text(
                                        entry.value,
                                        style: type.label14.copyWith(
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _submitForm(String localeCode, InquiryProjectType projectType) {
    ref
        .read(contactControllerProvider.notifier)
        .submit(
          name: _nameController.text,
          email: _emailController.text,
          projectType: projectType,
          message: _messageController.text,
          localeCode: localeCode,
          honeypot: _honeypotController.text,
        );
  }

  String _projectTypeLabel(AppLocalizations l10n, InquiryProjectType type) {
    return switch (type) {
      InquiryProjectType.mobile => l10n.projectTypeMobile,
      InquiryProjectType.web => l10n.projectTypeWeb,
      InquiryProjectType.mvp => l10n.projectTypeMvp,
      InquiryProjectType.business => l10n.projectTypeBusiness,
      InquiryProjectType.other => l10n.projectTypeOther,
    };
  }

  String? _errorMessage(AppLocalizations l10n, ContactValidationError? code) {
    return switch (code) {
      null => null,
      ContactValidationError.nameRequired => l10n.contactValidationNameRequired,
      ContactValidationError.emailRequired =>
        l10n.contactValidationEmailRequired,
      ContactValidationError.emailInvalid => l10n.contactValidationEmailInvalid,
      ContactValidationError.messageRequired =>
        l10n.contactValidationMessageRequired,
      ContactValidationError.messageTooShort =>
        l10n.contactValidationMessageShort,
    };
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    return Text(
      label,
      style: type.label14.copyWith(
        color: colors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// Validation message announced to assistive technology as it appears.
class _LiveErrorText extends StatelessWidget {
  const _LiveErrorText({required this.errorText});

  final String? errorText;

  @override
  Widget build(BuildContext context) {
    if (errorText == null) return const SizedBox.shrink();
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          errorText!,
          style: type.label14.copyWith(
            color: colors.errorOnForest,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Success or failure notice with the action to take next.
class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({
    required this.title,
    required this.body,
    required this.color,
    required this.actionLabel,
    required this.onAction,
    this.fallbackLinks = const <({String label, Uri uri})>[],
  });

  final String title;
  final String body;
  final Color color;
  final String actionLabel;
  final VoidCallback onAction;

  /// Optional fallback routes under the primary action, used on the error
  /// banner to offer prefilled email or WhatsApp drafts to the site owner.
  final List<({String label, Uri uri})> fallbackLinks;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Spacing.lg),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: Radii.card,
          border: Border.all(color: color.withValues(alpha: 0.55)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: type.body18.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: Spacing.xs),
            Text(
              body,
              style: type.body16.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: Spacing.md),
            PortfolioButton(
              label: actionLabel,
              variant: PortfolioButtonVariant.secondary,
              onPressed: onAction,
            ),
            if (fallbackLinks.isNotEmpty) ...[
              const SizedBox(height: Spacing.sm),
              Wrap(
                spacing: Spacing.lg,
                runSpacing: Spacing.xs,
                children: [
                  for (final link in fallbackLinks)
                    PortfolioTextLink(
                      label: link.label,
                      externalUri: link.uri,
                      showArrow: true,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One option of the project type control.
class _TypeChip extends StatefulWidget {
  const _TypeChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onSelected;

  @override
  State<_TypeChip> createState() => _TypeChipState();
}

class _TypeChipState extends State<_TypeChip> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = PortfolioColors.of(context);
    final type = PortfolioTypography.of(context);
    final reduced = motionReduced(context);
    final duration = reduced ? Duration.zero : MotionTokens.quick;

    final background = widget.selected
        ? colors.nileLight.withValues(alpha: widget.enabled ? 0.18 : 0.08)
        : (_hovered && widget.enabled
              ? const Color(0x14FFFFFF)
              : Colors.transparent);
    final foreground = widget.selected
        ? (widget.enabled ? colors.textPrimary : colors.textMuted)
        : (widget.enabled ? colors.textSecondary : colors.textMuted);

    return Semantics(
      button: true,
      selected: widget.selected,
      enabled: widget.enabled,
      label: widget.label,
      excludeSemantics: true,
      child: PressScale(
        child: FocusableActionDetector(
          enabled: widget.enabled,
          mouseCursor: widget.enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          onShowHoverHighlight: (value) => setState(() => _hovered = value),
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                if (widget.enabled) widget.onSelected();
                return null;
              },
            ),
          },
          child: GestureDetector(
            onTap: widget.enabled ? widget.onSelected : null,
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: duration,
              curve: MotionTokens.easeOut,
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.md,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: background,
                borderRadius: Radii.subtle,
                border: Border.all(
                  color: widget.selected
                      ? colors.nileLight.withValues(alpha: 0.72)
                      : Colors.transparent,
                ),
                boxShadow: (!reduced && widget.selected && widget.enabled)
                    ? <BoxShadow>[
                        BoxShadow(
                          color: colors.nileLight.withValues(alpha: 0.16),
                          blurRadius: 12,
                          spreadRadius: -4,
                        ),
                      ]
                    : const <BoxShadow>[],
              ),
              foregroundDecoration: BoxDecoration(
                borderRadius: Radii.subtle,
                border: Border.all(
                  color: _focused ? colors.nileLight : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.selected) ...[
                    GlyphIcon(Glyph.check, size: 14, color: foreground),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      style: type.label14.copyWith(
                        color: foreground,
                        fontWeight: widget.selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Visually hidden honeypot field skipped by keyboard and screen readers.
class _HiddenHoneypotField extends StatelessWidget {
  const _HiddenHoneypotField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        descendantsAreFocusable: false,
        descendantsAreTraversable: false,
        child: SizedBox(
          width: 0,
          height: 0,
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: 'Company website'),
            ),
          ),
        ),
      ),
    );
  }
}
