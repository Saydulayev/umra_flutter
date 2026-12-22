import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../models/app_theme.dart';
import '../../theme/app_type.dart';

/// Поле поиска над списком.
class AppSearchField extends StatelessWidget {
  final AppTheme theme;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const AppSearchField({
    super.key,
    required this.theme,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = AppType.of(context).callout;
    final muted = theme.textColor.withValues(alpha: 0.60);
    final family = Theme.of(context).textTheme.bodyMedium?.fontFamily;
    return CupertinoSearchTextField(
      controller: controller,
      onChanged: onChanged,
      placeholder: MaterialLocalizations.of(context).searchFieldLabel,
      autocorrect: false,
      itemColor: muted,
      itemSize: 20,
      padding: const EdgeInsetsDirectional.fromSTEB(6, 11, 6, 11),
      prefixInsets: const EdgeInsetsDirectional.fromSTEB(12, 0, 0, 0),
      suffixInsets: const EdgeInsetsDirectional.fromSTEB(0, 0, 12, 0),
      borderRadius: BorderRadius.circular(14),
      backgroundColor: theme.textColor.withValues(alpha: 0.07),
      style: TextStyle(
        fontFamily: family,
        fontSize: fontSize,
        color: theme.textColor,
      ),
      placeholderStyle: TextStyle(
        fontFamily: family,
        fontSize: fontSize,
        color: muted,
      ),
    );
  }
}

/// «Ничего не найдено» на месте списка.
class SearchEmptyState extends StatelessWidget {
  final AppTheme theme;
  final String message;

  const SearchEmptyState({
    super.key,
    required this.theme,
    required this.message,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
    child: Column(
      children: [
        Icon(
          Icons.search_off_rounded,
          size: 44,
          color: theme.textColor.withValues(alpha: 0.35),
        ),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: AppType.of(context).callout,
            color: theme.textColor.withValues(alpha: 0.65),
          ),
        ),
      ],
    ),
  );
}
