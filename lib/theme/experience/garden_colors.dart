import 'package:flutter/material.dart';
import 'package:syriapharmacy/theme/experience/experience.dart';
import 'package:syriapharmacy/theme/experience/experience_contract.dart';

/// What the fifteen colours of a theme look like in the garden at night.
///
/// The server writes the contract's own colour wherever a merchant chose none, so a colour that is
/// still the contract's is drawn as the garden has it, and a colour a merchant chose is drawn as
/// they chose it.
abstract final class GardenPalette {
  static const Map<String, String> _day = {
    'on_accent': '#321945',
    'background': '#F9F8FB',
    'surface': '#FDFCFC',
    'surface_alt': '#F1EDF4',
    'text': '#321646',
    'muted_text': '#644D75',
    'border': '#DDD6E2',
    'highlight': '#D2C1DE',
    'success': '#19624D',
    'warning': '#764506',
    'error': '#8E1F3D',
    'glass_tint': '#FEFEFE',
  };

  static const Map<String, String> _night = {
    'primary': '#DCCFE7',
    'on_primary': '#321945',
    'on_accent': '#321945',
    'background': '#180B21',
    'surface': '#2F1840',
    'surface_alt': '#662D91',
    'muted_text': '#B5ABBD',
    'border': '#462C5A',
    'highlight': '#D2C1DE',
    'success': '#61DBBF',
    'warning': '#EFCF9E',
    'error': '#F2AFBC',
    'glass_tint': '#3E2154',
  };

  /// Whether the merchant left [role] as the contract has it.
  static bool isUsual(
      ExperiencePalette asked, Brightness brightness, String role) {
    final usual = ExperienceContract.groups[brightness.name]![role]!;
    return asked.word(role) == usual.fallback;
  }

  static ExperiencePalette of(Experience experience, Brightness brightness) {
    final asked = experience.palette(brightness);
    final garden = brightness == Brightness.dark ? _night : _day;
    return asked.replacing({
      for (final MapEntry(key: role, value: colour) in garden.entries)
        if (isUsual(asked, brightness, role)) role: colour,
    });
  }
}

/// The light of the garden at night: everything a surface, a lamp or a figure is painted with that
/// a theme has no name for. What a merchant chose of the theme's own colours is carried into it.
@immutable
class GardenColors {
  const GardenColors._({
    required this.ground,
    required this.lightAbove,
    required this.lightBelow,
    required this.pane,
    required this.paneOver,
    required this.edgeLit,
    required this.edge,
    required this.line,
    required this.strongLine,
    required this.fill,
    required this.strongFill,
    required this.shade,
    required this.secondInk,
    required this.sand,
    required this.sandBright,
    required this.sandText,
    required this.before,
    required this.rest,
    required this.good,
    required this.goodBright,
    required this.goodFill,
    required this.leaf,
    required this.leafBright,
    required this.back,
    required this.backFill,
    required this.warningFill,
    required this.lamp,
    required this.lampInk,
    required this.lampGlow,
    required this.lampCard,
    required this.lampCardInk,
    required this.heat,
    required this.chart,
  });

  factory GardenColors.of(Experience experience, Brightness brightness) {
    final asked = experience.palette(brightness);
    final palette = GardenPalette.of(experience, brightness);
    bool isUsual(String role) => GardenPalette.isUsual(asked, brightness, role);
    final garden = brightness == Brightness.dark ? _night : _day;
    final isDark = brightness == Brightness.dark;

    final sand = isUsual('accent')
        ? null
        : _Readable(palette.accent, on: palette.surface, ink: palette.text);
    final lampCard = isUsual('accent')
        ? garden.lampCard
        : _lampOf(palette.accent, share: .5);

    return garden._with(
      ground: isUsual('background') ? null : _groundOf(palette.background),
      lightAbove: isUsual('accent')
          ? null
          : isDark
              ? palette.accent.withValues(alpha: .14)
              : Color.lerp(palette.accent, Colors.white, .55)!
                  .withValues(alpha: .7),
      lightBelow: isUsual('primary')
          ? null
          : isDark
              ? Color.lerp(palette.primary, Colors.black, .45)!
                  .withValues(alpha: .24)
              : Color.lerp(palette.primary, Colors.white, .65)!
                  .withValues(alpha: .6),
      leaf: isUsual('primary')
          ? null
          : isDark
              ? palette.primary
              : Color.lerp(palette.primary, Colors.white, .3),
      leafBright: isUsual('primary') ? null : palette.primary,
      pane: isUsual('surface')
          ? null
          : [
              for (final share in isDark ? [.62, .72, .8] : [.96, .88, .84])
                palette.surface.withValues(alpha: share),
            ],
      paneOver: isUsual('surface') ? null : palette.surface,
      sand: sand?.asMark,
      sandText: sand?.asText,
      sandBright: sand?.asText,
      lamp: isUsual('primary')
          ? isDark
              ? lampCard
              : null
          : _lampOf(palette.primary, share: .18),
      lampInk: palette.onPrimary,
      lampGlow: isUsual('primary') && isUsual('accent')
          ? null
          : (isDark ? palette.accent : palette.primary).withValues(alpha: .34),
      lampCard: lampCard,
      lampCardInk: palette.onAccent,
    );
  }

  /// The gradient a page stands on, from its top to its foot.
  final List<Color> ground;

  /// The two fields of light on it: the lamp above, the leaves below.
  final Color lightAbove;
  final Color lightBelow;

  /// A pane of the garden, from its top to its foot; and one that lies over others.
  final List<Color> pane;
  final Color paneOver;

  /// The upper edge of a pane under the ceiling's lamp, and of one further down.
  final Color edgeLit;
  final Color edge;
  final Color line;
  final Color strongLine;
  final Color fill;
  final Color strongFill;

  /// The shade a pane throws.
  final Color shade;

  /// Words between the ink and the quiet ones.
  final Color secondInk;

  final Color sand;
  final Color sandBright;
  final Color sandText;

  /// The period before and everything else, beside the one that is chosen.
  final Color before;
  final Color rest;

  final Color good;
  final Color goodBright;
  final Color goodFill;

  /// The living colour of the shop, in which its stages are lit and what grows on them is drawn. It says nothing: what arrived or was
  /// saved is [good].
  final Color leaf;
  final Color leafBright;

  /// What went back, failed or was called off, and nothing else: a rose and never an alarm.
  final Color back;
  final Color backFill;
  final Color warningFill;

  /// What is lit: the button that leads, the chosen place of the bar.
  final LinearGradient lamp;
  final Color lampInk;
  final Color lampGlow;

  /// The one card of a screen that is a lamp itself, the same by day and by night.
  final LinearGradient lampCard;
  final Color lampCardInk;

  /// From nothing to the most, in six steps.
  final List<Color> heat;

  /// Kinds side by side in a chart, always in this order.
  final List<Color> chart;

  static const Alignment _lampFrom = Alignment(-.5, -.87);
  static const Alignment _lampTo = Alignment(.5, .87);

  static const LinearGradient _sandLamp = LinearGradient(
    begin: _lampFrom,
    end: _lampTo,
    colors: [Color(0xFFEFE7F4), Color(0xFFD2C1DE), Color(0xFFBCA3CF)],
    stops: [0, .46, 1],
  );

  static const GardenColors _day = GardenColors._(
    ground: [Color(0xFFFEFDFE), Color(0xFFFAF8FB), Color(0xFFF4F1F6)],
    lightAbove: Color(0xE6ECE4F2),
    lightBelow: Color(0xB8D0C1DB),
    pane: [Color(0xF0FFFFFF), Color(0xD1FCFBFD), Color(0xC7F8F5FA)],
    paneOver: Color(0xFFFEFEFE),
    edgeLit: Color(0xFFFFFFFF),
    edge: Color(0xE6FFFFFF),
    line: Color(0x1C662D91),
    strongLine: Color(0x38662D91),
    fill: Color(0x0E662D91),
    strongFill: Color(0x1A662D91),
    shade: Color(0x6B662D91),
    secondInk: Color(0xFF55386B),
    sand: Color(0xFF662D91),
    sandBright: Color(0xFF662D91),
    sandText: Color(0xFF662D91),
    before: Color(0xFF9A7EAF),
    rest: Color(0xFF8D8097),
    good: Color(0xFF257862),
    goodBright: Color(0xFF195B48),
    goodFill: Color(0xFFDDF1EB),
    leaf: Color(0xFF8558A7),
    leafBright: Color(0xFF662D91),
    back: Color(0xFFB33C5A),
    backFill: Color(0xFFF7E0E3),
    warningFill: Color(0xFFF7E6CB),
    lamp: LinearGradient(
      begin: _lampFrom,
      end: _lampTo,
      colors: [Color(0xFF662D91), Color(0xFF662D91), Color(0xFF662D91)],
      stops: [0, .48, 1],
    ),
    lampInk: Color(0xFFFFFFFF),
    lampGlow: Color(0x57662D91),
    lampCard: _sandLamp,
    lampCardInk: Color(0xFF321945),
    heat: [
      Color(0x0D662D91), Color(0xFFE7DEED), Color(0xFFCEBED9), //
      Color(0xFFAE8FC4), Color(0xFF875DA7), Color(0xFF662D91),
    ],
    chart: [
      Color(0xFF662D91), Color(0xFF0A8EA8), Color(0xFFAC8100), //
      Color(0xFFB74C93), Color(0xFF629B5E), Color(0xFFB54832),
    ],
  );

  static const GardenColors _night = GardenColors._(
    ground: [Color(0xFF1E0E2B), Color(0xFF15091D), Color(0xFF22102F)],
    lightAbove: Color(0x24BCA3CF),
    lightBelow: Color(0x388559A6),
    pane: [Color(0x5C662D91), Color(0x753A1E51), Color(0x8F2B153B)],
    paneOver: Color(0xFF331A46),
    edgeLit: Color(0xB3EBE2EF),
    edge: Color(0x2BE3D8EB),
    line: Color(0x1FDED4E5),
    strongLine: Color(0x3DDED4E5),
    fill: Color(0x12E2D8EA),
    strongFill: Color(0x24E2D8EA),
    shade: Color(0xD9000000),
    secondInk: Color(0xFFD9D2DD),
    sand: Color(0xFFCEBCDC),
    sandBright: Color(0xFFECE4F3),
    sandText: Color(0xFFDCCFE7),
    before: Color(0xFF937BA5),
    rest: Color(0xFF897697),
    good: Color(0xFF2AC7A7),
    goodBright: Color(0xFFABECDD),
    goodFill: Color(0xFF184135),
    leaf: Color(0xFFC0A8D1),
    leafBright: Color(0xFFE5DBEC),
    back: Color(0xFFEE9AAA),
    backFill: Color(0xFF581527),
    warningFill: Color(0xFF482E5B),
    lamp: _sandLamp,
    lampInk: Color(0xFF321945),
    lampGlow: Color(0x57D2C1DE),
    lampCard: _sandLamp,
    lampCardInk: Color(0xFF321945),
    heat: [
      Color(0x0EE2D8EA), Color(0xFF662D91), Color(0xFF662D91), //
      Color(0xFF9872B5), Color(0xFFC8B3D7), Color(0xFFEDE7F1),
    ],
    chart: [
      Color(0xFF946CB2), Color(0xFF14A0CA), Color(0xFFBF972F), //
      Color(0xFFCF57B4), Color(0xFF47A575), Color(0xFFDB6F35),
    ],
  );

  /// A merchant's own page with the same fall of light the garden has.
  static List<Color> _groundOf(Color background) => [
        Color.lerp(
            background, Colors.white, isDarkColor(background) ? .03 : .3)!,
        background,
        Color.lerp(
            background, Colors.black, isDarkColor(background) ? .16 : .035)!,
      ];

  static LinearGradient _lampOf(Color colour, {required double share}) =>
      LinearGradient(
        begin: _lampFrom,
        end: _lampTo,
        colors: [
          Color.lerp(colour, Colors.white, share)!,
          Color.lerp(colour, Colors.white, share * .4)!,
          colour,
        ],
        stops: const [0, .48, 1],
      );

  GardenColors _with({
    List<Color>? ground,
    Color? lightAbove,
    Color? lightBelow,
    Color? leaf,
    Color? leafBright,
    List<Color>? pane,
    Color? paneOver,
    Color? sand,
    Color? sandBright,
    Color? sandText,
    LinearGradient? lamp,
    Color? lampInk,
    Color? lampGlow,
    LinearGradient? lampCard,
    Color? lampCardInk,
  }) =>
      GardenColors._(
        ground: ground ?? this.ground,
        lightAbove: lightAbove ?? this.lightAbove,
        lightBelow: lightBelow ?? this.lightBelow,
        pane: pane ?? this.pane,
        paneOver: paneOver ?? this.paneOver,
        edgeLit: edgeLit,
        edge: edge,
        line: line,
        strongLine: strongLine,
        fill: fill,
        strongFill: strongFill,
        shade: shade,
        secondInk: secondInk,
        sand: sand ?? this.sand,
        sandBright: sandBright ?? this.sandBright,
        sandText: sandText ?? this.sandText,
        before: before,
        rest: rest,
        good: good,
        goodBright: goodBright,
        goodFill: goodFill,
        leaf: leaf ?? this.leaf,
        leafBright: leafBright ?? this.leafBright,
        back: back,
        backFill: backFill,
        warningFill: warningFill,
        lamp: lamp ?? this.lamp,
        lampInk: lampInk ?? this.lampInk,
        lampGlow: lampGlow ?? this.lampGlow,
        lampCard: lampCard ?? this.lampCard,
        lampCardInk: lampCardInk ?? this.lampCardInk,
        heat: heat,
        chart: chart,
      );
}

/// A merchant's colour brought towards the ink until it can be read on [on].
class _Readable {
  const _Readable(this.colour, {required this.on, required this.ink});

  final Color colour;
  final Color on;
  final Color ink;

  Color get asMark => _reaching(3);
  Color get asText => _reaching(4.5);

  Color _reaching(double contrast) => [
        for (double share = 0; share < 1; share += .1)
          Color.lerp(colour, ink, share)!,
      ].firstWhere((candidate) => contrastOf(candidate, on) >= contrast,
          orElse: () => ink);
}
