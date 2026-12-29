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
    'on_accent': '#331441',
    'background': '#EFE8F5',
    'surface': '#FDFCFE',
    'surface_alt': '#E7E1F0',
    'text': '#33153E',
    'muted_text': '#624E74',
    'border': '#E1D2EF',
    'highlight': '#DABBF3',
    'success': '#19624D',
    'warning': '#764506',
    'error': '#8E1F3D',
    'glass_tint': '#FEFDFE',
  };

  static const Map<String, String> _night = {
    'primary': '#E2CBF6',
    'on_primary': '#331441',
    'on_accent': '#331441',
    'background': '#18091E',
    'surface': '#34153F',
    'surface_alt': '#512264',
    'muted_text': '#B5AAC1',
    'border': '#482D51',
    'highlight': '#DABBF3',
    'success': '#61DBBF',
    'warning': '#EFCF9E',
    'error': '#F2AFBC',
    'glass_tint': '#41214B',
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
    colors: [Color(0xFFF3EAFB), Color(0xFFDABBF3), Color(0xFFCB9BE2)],
    stops: [0, .46, 1],
  );

  static const GardenColors _day = GardenColors._(
    ground: [Color(0xFFF7F4FC), Color(0xFFEDE7F4), Color(0xFFE8E0F0)],
    lightAbove: Color(0xE6F3E9FA),
    lightBelow: Color(0xB8D0C0E1),
    pane: [Color(0xF0FFFFFF), Color(0xD1F9F3FA), Color(0xC7F7F5FB)],
    paneOver: Color(0xFFFEFDFE),
    edgeLit: Color(0xFFFFFFFF),
    edge: Color(0xE6FFFFFF),
    line: Color(0x1C441C51),
    strongLine: Color(0x38441C51),
    fill: Color(0x0E441C51),
    strongFill: Color(0x1A441C51),
    shade: Color(0x6B56296F),
    secondInk: Color(0xFF543966),
    sand: Color(0xFFA461BC),
    sandBright: Color(0xFF904CA3),
    sandText: Color(0xFF763586),
    before: Color(0xFFAB75B6),
    rest: Color(0xFF8C809A),
    good: Color(0xFF257862),
    goodBright: Color(0xFF195B48),
    goodFill: Color(0xFFDDF1EB),
    leaf: Color(0xFF8657AB),
    leafBright: Color(0xFF6C3796),
    back: Color(0xFFB33C5A),
    backFill: Color(0xFFF7E0E3),
    warningFill: Color(0xFFF7E6CB),
    lamp: LinearGradient(
      begin: _lampFrom,
      end: _lampTo,
      colors: [Color(0xFF7D4CA7), Color(0xFF672D92), Color(0xFF441C52)],
      stops: [0, .48, 1],
    ),
    lampInk: Color(0xFFF7F7FA),
    lampGlow: Color(0x57713C9D),
    lampCard: _sandLamp,
    lampCardInk: Color(0xFF331441),
    heat: [
      Color(0x0D441C51), Color(0xFFE9DDF1), Color(0xFFCFBDDF), //
      Color(0xFFB18DCB), Color(0xFF865CAB), Color(0xFF5C277A),
    ],
    chart: [
      Color(0xFF7037A5), Color(0xFF0A8EA8), Color(0xFFAC8100), //
      Color(0xFFB74C93), Color(0xFF629B5E), Color(0xFFB54832),
    ],
  );

  static const GardenColors _night = GardenColors._(
    ground: [Color(0xFF190B1E), Color(0xFF170A1D), Color(0xFF24102B)],
    lightAbove: Color(0x24CB9BE2),
    lightBelow: Color(0x388358AC),
    pane: [Color(0x5C653B88), Color(0x753E1E47), Color(0x8F33143E)],
    paneOver: Color(0xFF321440),
    edgeLit: Color(0xB3F0DFFE),
    edge: Color(0x2BE2D3EF),
    line: Color(0x1FE1D2ED),
    strongLine: Color(0x3DE1D2ED),
    fill: Color(0x12E2D3EE),
    strongFill: Color(0x24E2D3EE),
    shade: Color(0xD9000000),
    secondInk: Color(0xFFE1D2EE),
    sand: Color(0xFFD8BCF3),
    sandBright: Color(0xFFF4E9FB),
    sandText: Color(0xFFE2CBF6),
    before: Color(0xFFA174AA),
    rest: Color(0xFF887699),
    good: Color(0xFF2AC7A7),
    goodBright: Color(0xFFABECDD),
    goodFill: Color(0xFF184135),
    leaf: Color(0xFFD19CF7),
    leafBright: Color(0xFFF0D6FE),
    back: Color(0xFFEE9AAA),
    backFill: Color(0xFF581527),
    warningFill: Color(0xFF413159),
    lamp: _sandLamp,
    lampInk: Color(0xFF331441),
    lampGlow: Color(0x57DABBF3),
    lampCard: _sandLamp,
    lampCardInk: Color(0xFF331441),
    heat: [
      Color(0x0EE2D3EE), Color(0xFF532464), Color(0xFF6E4097), //
      Color(0xFF9B70B9), Color(0xFFD6A8FA), Color(0xFFF7E3FD),
    ],
    chart: [
      Color(0xFF945BCF), Color(0xFF14A0CA), Color(0xFFBF972F), //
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
