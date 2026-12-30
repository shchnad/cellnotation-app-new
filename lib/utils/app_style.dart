import 'package:flutter/material.dart';

/// ONE DESIGN FOR THE WHOLE APP — every dialog and screen uses these
/// colours, sizes and widgets, so titles, texts, buttons and text
/// fields look the same everywhere. Made simple and friendly for
/// children (big rounded buttons, big text, few colours):
///
/// * title: big, blue, centred;
/// * text: dark grey, one size;
/// * choices: rounded "pills" — grey, the chosen one blue;
/// * text fields: rounded, light grey, no lines;
/// * buttons at the bottom: Close (outlined) on the left, the main
///   action (blue) on the right; Delete is light red.
///
/// To change the look of the whole app, change the values in
/// [AppStyle] only.
class AppStyle {
  AppStyle._();

  // ---------------- COLOURS ----------------
  /// THE blue of the whole app — every blue (icons, labels, chosen
  /// buttons, the main button…) is this one.
  static const Color primary = Color(0xFF185FA5);

  /// A very light tint of [primary], for backgrounds (help bubbles…).
  static const Color primarySoft = Color(0xFFE6F1FB);
  static const Color titleColor = Color(0xFF0C447C); // dark blue: titles
  static const Color text = Color(0xFF2C2C2C); // all ordinary text
  static const Color textSoft = Color(0xFF5E5E5E); // hints, small labels
  static const Color value = Color(0xFF185FA5); // a value after a label: "Finger: 3"
  static const Color pill = Color(0xFFEFEFEF); // choice / field background
  static const Color outline = Color(0xFFB3B3B3); // outlined button border
  static const Color danger = Color(0xFFA32D2D); // Delete text
  static const Color dangerSoft = Color(0xFFFCEBEB); // Delete background
  /// The app's one green: additional hand, dynamics, pedal, repeats,
  /// Play…
  static const Color green = Color(0xFF388E3C);
  static const Color success = green; // Play text
  static const Color background = Colors.white; // dialogs

  // ---------------- SIZES ----------------
  static const String fontFamily = 'Roboto';
  static const double titleSize = 26;
  static const double textSize = 22;
  static const double smallSize = 18;
  static const double buttonHeight = 56; // easy to tap with a small finger
  static const double dialogRadius = 28;
  static const double fieldRadius = 18;
  static const double gap = 12;

  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: titleSize,
    fontWeight: FontWeight.w600,
    color: titleColor,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: textSize,
    color: text,
  );

  static const TextStyle bodyBold = TextStyle(
    fontFamily: fontFamily,
    fontSize: textSize,
    fontWeight: FontWeight.w600,
    color: text,
  );

  static const TextStyle small = TextStyle(
    fontFamily: fontFamily,
    fontSize: smallSize,
    color: textSoft,
  );

  static const TextStyle valueStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: textSize,
    fontWeight: FontWeight.w600,
    color: value,
  );

  /// The whole app's theme (put it in main.dart: MaterialApp(theme:
  /// AppStyle.theme(), …)). Dialogs, text fields, buttons, chips and
  /// messages that are not built with the widgets below get the same
  /// look from it.
  static ThemeData theme() {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        surface: Colors.white,
      ),
    );
    return base.copyWith(
      scaffoldBackgroundColor: Colors.white,
      dialogTheme: DialogThemeData(
        backgroundColor: background,
        surfaceTintColor: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(dialogRadius),
        ),
        titleTextStyle: title,
        contentTextStyle: body,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: pill,
        labelStyle: small,
        hintStyle: small,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: text,
          textStyle: bodyBold,
          minimumSize: const Size(64, buttonHeight),
          shape: const StadiumBorder(),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: pill,
          foregroundColor: text,
          elevation: 0,
          textStyle: body,
          minimumSize: const Size(64, buttonHeight),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          textStyle: body,
          minimumSize: const Size(64, buttonHeight),
          side: const BorderSide(color: outline, width: 1.5),
          shape: const StadiumBorder(),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: pill,
        selectedColor: primary,
        labelStyle: body,
        shape: const StadiumBorder(),
        side: BorderSide.none,
        showCheckmark: false,
      ),
      snackBarTheme: const SnackBarThemeData(
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: textSize,
          color: Colors.white,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      listTileTheme: const ListTileThemeData(
        titleTextStyle: body,
        iconColor: textSoft,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFD1D1D1),
        thickness: 1,
      ),
    );
  }
}

/// Kind of a dialog button.
enum AppButtonKind {
  /// The main action (blue, white text): Play, Apply, Save, Add…
  primary,

  /// Close / Cancel (outlined).
  secondary,

  /// Delete / Clear (light red).
  danger,

  /// A plain choice in the content (grey pill).
  plain,
}

/// A big rounded button, the same everywhere.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonKind kind;
  final IconData? icon;
  final double? width;

  const AppButton(
      this.label, {
        super.key,
        required this.onPressed,
        this.kind = AppButtonKind.plain,
        this.icon,
        this.width,
      });

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, BorderSide side) = switch (kind) {
      AppButtonKind.primary => (AppStyle.primary, Colors.white, BorderSide.none),
      AppButtonKind.secondary => (
      Colors.white,
      AppStyle.text,
      const BorderSide(color: AppStyle.outline, width: 1.5),
      ),
      AppButtonKind.danger => (
      AppStyle.dangerSoft,
      AppStyle.danger,
      BorderSide.none,
      ),
      AppButtonKind.plain => (AppStyle.pill, AppStyle.text, BorderSide.none),
    };
    final style = ElevatedButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      disabledBackgroundColor: AppStyle.pill,
      disabledForegroundColor: AppStyle.outline,
      elevation: 0,
      side: side,
      shape: const StadiumBorder(),
      minimumSize: Size(width ?? 64, AppStyle.buttonHeight),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      textStyle: kind == AppButtonKind.plain ? AppStyle.body : AppStyle.bodyBold,
    );
    final child = Text(label, textAlign: TextAlign.center);
    final button = icon == null
        ? ElevatedButton(onPressed: onPressed, style: style, child: child)
        : ElevatedButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(icon, size: 26),
      label: child,
    );
    return width == null ? button : SizedBox(width: width, child: button);
  }
}

/// A choice "pill" (a speed, a finger, a beat size…): grey, the chosen
/// one blue with white text.
class AppChoice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double? width;

  const AppChoice(
      this.label, {
        super.key,
        required this.selected,
        required this.onTap,
        this.width,
      });

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: selected ? AppStyle.primary : AppStyle.pill,
        foregroundColor: selected ? Colors.white : AppStyle.text,
        elevation: 0,
        shape: const StadiumBorder(),
        minimumSize: Size(width ?? 64, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        textStyle: AppStyle.bodyBold,
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
    return width == null ? button : SizedBox(width: width, child: button);
  }
}

/// A rounded text field with its label above it.
class AppField extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final bool autofocus;
  final TextCapitalization textCapitalization;

  const AppField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.keyboardType,
    this.onChanged,
    this.maxLines = 1,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 6),
          child: Text(label, style: AppStyle.small),
        ),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          maxLines: maxLines,
          autofocus: autofocus,
          textCapitalization: textCapitalization,
          style: AppStyle.body,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}

/// A tappable row "Label: value" (as in the note dialog), a rounded
/// grey card with an icon.
class AppTile extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const AppTile({
    super.key,
    this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: AppStyle.pill,
        borderRadius: BorderRadius.circular(AppStyle.fieldRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppStyle.fieldRadius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 26, color: AppStyle.textSoft),
                  const SizedBox(width: 12),
                ],
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '$label: ', style: AppStyle.body),
                        TextSpan(text: value, style: AppStyle.valueStyle),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Every dialog of the app: rounded white box, big blue title in the
/// middle, the content, and the buttons at the bottom (spread across:
/// Close on the left, the main action on the right).
class AppDialog extends StatelessWidget {
  final String title;
  final Widget content;
  final List<Widget> actions;

  /// Extra line under the buttons (a hint), optional.
  final String? footnote;

  /// Width of the content; null = as wide as it needs.
  final double? width;

  /// Where the dialog sits on the screen; null = in the middle.
  final AlignmentGeometry? alignment;

  const AppDialog({
    super.key,
    required this.title,
    required this.content,
    this.actions = const [],
    this.footnote,
    this.width,
    this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      alignment: alignment,
      backgroundColor: AppStyle.background,
      surfaceTintColor: AppStyle.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyle.dialogRadius),
      ),
      titlePadding: const EdgeInsets.fromLTRB(24, 22, 24, 6),
      contentPadding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
      actionsPadding: const EdgeInsets.fromLTRB(24, 6, 24, 20),
      title: Text(title, textAlign: TextAlign.center, style: AppStyle.title),
      content: DefaultTextStyle(
        style: AppStyle.body,
        child: width == null
            ? SingleChildScrollView(child: content)
            : SizedBox(
          width: width,
          child: SingleChildScrollView(child: content),
        ),
      ),
      actions: [
        if (footnote != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Center(
              child: Text(
                footnote!,
                textAlign: TextAlign.center,
                style: AppStyle.small,
              ),
            ),
          ),
        if (actions.isNotEmpty)
          Row(
            children: [
              for (int i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(width: AppStyle.gap),
                Expanded(child: actions[i]),
              ],
            ],
          ),
      ],
    );
  }
}

/// A short message at the bottom of the screen, the same everywhere.
void showAppMessage(BuildContext context, String text, {int seconds = 2}) {
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(
      duration: Duration(seconds: seconds),
      content: Text(
        text,
        style: const TextStyle(
          fontFamily: AppStyle.fontFamily,
          fontSize: AppStyle.textSize,
          color: Colors.white,
        ),
      ),
    ),
  );
}