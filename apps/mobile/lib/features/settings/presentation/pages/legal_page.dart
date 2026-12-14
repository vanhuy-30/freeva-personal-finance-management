import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/router/nav_back.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_top_bar.dart';
import '../../domain/app_preferences.dart';
import '../../domain/legal_markdown.dart';

/// Vietnamese is the source text; English is its translation
/// (`*.en.md`, same structure).
String _asset(String name, String language) =>
    'assets/legal/$name${language == 'en' ? '.en' : ''}.md';

/// The official Điều khoản sử dụng and Chính sách bảo mật (docs/legal), or
/// both ("Điều khoản và quyền riêng tư" from Cá nhân), in the app language
/// (Vietnamese, or English).
class LegalPage extends StatefulWidget {
  const LegalPage({required this.document, super.key, this._bundle});

  final LegalDocument document;
  final AssetBundle? _bundle;

  @override
  State<LegalPage> createState() => _LegalPageState();
}

class _LegalPageState extends State<LegalPage> {
  Future<List<List<LegalBlock>>>? _docs;
  String? _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (language == _language) return;
    _language = language;
    _docs = _load(language);
  }

  Future<List<List<LegalBlock>>> _load(String language) async {
    final bundle = widget._bundle ?? rootBundle;
    final terms = _asset('terms-of-service', language);
    final privacy = _asset('privacy-policy', language);
    final assets = switch (widget.document) {
      LegalDocument.terms => [terms],
      LegalDocument.privacy => [privacy],
      LegalDocument.all => [terms, privacy],
    };
    return [
      for (final asset in assets)
        parseLegalMarkdown(await bundle.loadString(asset)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final title = switch (widget.document) {
      LegalDocument.terms => s.tosTitle,
      LegalDocument.privacy => s.privacyTitle,
      LegalDocument.all => s.meLegal,
    };
    return Scaffold(
      appBar: FreevaTopBar(
        title: title,
        onLeading: () => context.popOrGo('/me'),
      ),
      body: SafeArea(
        top: false,
        child: FutureBuilder<List<List<LegalBlock>>>(
          future: _docs,
          builder: (context, snapshot) {
            final docs = snapshot.data;
            if (docs == null) {
              return Center(
                child: snapshot.hasError
                    ? Text(s.legalLoadFailed)
                    : const CircularProgressIndicator(),
              );
            }
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                context.screenMargin,
                FreevaSpace.s2,
                context.screenMargin,
                FreevaSpace.s8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < docs.length; i++) ...[
                    if (i > 0) const SizedBox(height: FreevaSpace.s8),
                    ..._blocks(context, docs[i]),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _blocks(BuildContext context, List<LegalBlock> blocks) {
    final c = context.colors;
    final body = FreevaTypography.body.copyWith(color: c.textPrimary);
    TextSpan spans(String text, TextStyle style) => TextSpan(
      style: style,
      children: [
        for (final span in legalSpans(text))
          TextSpan(
            text: span.text,
            style: span.bold
                ? const TextStyle(fontWeight: FontWeight.w600)
                : null,
          ),
      ],
    );
    Widget gap(Widget child) => Padding(
      padding: const EdgeInsets.only(top: FreevaSpace.s3),
      child: child,
    );
    return [
      for (final block in blocks)
        switch (block) {
          LegalHeading(:final level, :final text) => Padding(
            padding: EdgeInsets.only(
              top: level == 1 ? 0 : FreevaSpace.s6,
              bottom: FreevaSpace.s1,
            ),
            child: Semantics(
              header: true,
              child: Text(
                text,
                style:
                    (level == 3
                            ? FreevaTypography.titleS
                            : FreevaTypography.titleM)
                        .copyWith(color: c.textPrimary),
              ),
            ),
          ),
          LegalParagraph(:final lines) => gap(
            Text.rich(spans(lines.join('\n'), body)),
          ),
          LegalList(:final items, :final ordered) => gap(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: FreevaSpace.s2),
                    child: ordered
                        ? Text.rich(spans(item, body))
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('•  ', style: body),
                              Expanded(child: Text.rich(spans(item, body))),
                            ],
                          ),
                  ),
              ],
            ),
          ),
          // Phone width: each row is a small card, column names as labels.
          LegalTable(:final header, :final rows) => gap(
            Column(
              children: [
                for (final row in rows)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: FreevaSpace.s2),
                    padding: const EdgeInsets.all(FreevaSpace.s3),
                    decoration: BoxDecoration(
                      border: Border.all(color: c.borderDivider),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (
                          var i = 0;
                          i < row.length && i < header.length;
                          i++
                        )
                          Padding(
                            padding: EdgeInsets.only(
                              top: i == 0 ? 0 : FreevaSpace.s2,
                            ),
                            child: Text.rich(
                              TextSpan(
                                style: FreevaTypography.bodyS.copyWith(
                                  color: c.textPrimary,
                                ),
                                children: [
                                  TextSpan(
                                    text: '${header[i]}: ',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  TextSpan(text: row[i]),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        },
    ];
  }
}
