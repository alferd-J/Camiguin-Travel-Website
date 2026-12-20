import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

void main() => runApp(const CamiguinApp());

// ───────────────────────── Theme ─────────────────────────
class K {
  static const navy = Color(0xFF0B2A3C);
  static const ink = Color(0xFF0D171F);
  static const sand = Color(0xFFF5EFE6);
  static const turq = Color(0xFF2EC4B6);
  static const coral = Color(0xFFFF7A59);
  static const youtubeId = 'hpL0PRoEEho';
}

TextStyle serif(double size,
        {Color color = K.ink,
        bool italic = false,
        FontWeight weight = FontWeight.w400,
        double height = 1.05}) =>
    GoogleFonts.fraunces(
      fontSize: size,
      color: color,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      fontWeight: weight,
      height: height,
      letterSpacing: -size * 0.02,
    );

TextStyle sans(double size,
        {Color color = K.ink,
        FontWeight weight = FontWeight.w400,
        double height = 1.5,
        double spacing = 0}) =>
    GoogleFonts.manrope(
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: height,
        letterSpacing: spacing);

double rad(double deg) => deg * math.pi / 180;

/// Perspective + rotation. Negative [z] brings the layer toward the viewer.
Matrix4 tilt({double rx = 0, double ry = 0, double rz = 0, double z = 0, double x = 0}) =>
    Matrix4.identity()
      ..setEntry(3, 2, 0.0008)
      ..translate(x, 0.0, z)
      ..rotateX(rad(rx))
      ..rotateY(rad(ry))
      ..rotateZ(rad(rz));

Future<void> openLink(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

// ───────────────────────── App ─────────────────────────
class CamiguinApp extends StatelessWidget {
  const CamiguinApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Camiguin Travel',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(scaffoldBackgroundColor: K.sand, useMaterial3: true),
        home: const HomePage(),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final keys = List.generate(6, (_) => GlobalKey());
  // 0 hero · 1 explore · 2 video · 3 destinations · 4 packages · 5 footer
  final scroll = ScrollController();
  bool scrolled = false;

  @override
  void initState() {
    super.initState();
    scroll.addListener(() {
      final s = scroll.offset > 40;
      if (s != scrolled) setState(() => scrolled = s);
    });
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  // Scrolls to a section, leaving room for the sticky header.
  void go(int i) {
    final box = keys[i].currentContext!.findRenderObject() as RenderBox;
    final y = box.localToGlobal(Offset.zero).dy + scroll.offset - (i == 0 ? 0 : 96);
    scroll.animateTo(y.clamp(0.0, scroll.position.maxScrollExtent),
        duration: const Duration(milliseconds: 700), curve: Curves.easeInOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final pad = wide ? 80.0 : 24.0;
    return Scaffold(
      body: Stack(children: [
        // Page content with an always-visible scroll bar on the right
        ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: RawScrollbar(
            controller: scroll,
            thumbVisibility: true,
            thickness: 8,
            radius: const Radius.circular(8),
            thumbColor: K.turq.withValues(alpha: .8),
            crossAxisMargin: 3,
            child: SingleChildScrollView(
              controller: scroll,
              child: Column(children: [
                HeroSection(key: keys[0], onNav: go),
                ExploreSection(key: keys[1]),
                VideoSection(key: keys[2]),
                DestinationsSection(key: keys[3]),
                PackagesSection(key: keys[4]),
                const InclusionsSection(),
                CtaSection(onBook: () => go(4)),
                FooterSection(key: keys[5], onNav: go),
              ]),
            ),
          ),
        ),
        // Sticky header: stays on top while scrolling
        AnimatedPositioned(
          duration: const Duration(milliseconds: 250),
          left: pad,
          right: pad + 14,
          top: scrolled ? 14 : 32,
          child: NavBar(onNav: go, wide: wide, solid: scrolled),
        ),
      ]),
    );
  }
}

// ───────────────────────── Shared widgets ─────────────────────────
class Section extends StatelessWidget {
  const Section({super.key, required this.child, this.color = K.sand, this.top = 130, this.bottom = 130});
  final Widget child;
  final Color color;
  final double top, bottom;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.sizeOf(context).width >= 1000 ? 80.0 : 24.0;
    return Container(
      width: double.infinity,
      color: color,
      padding: EdgeInsets.fromLTRB(pad, top, pad, bottom),
      child: Center(
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1280), child: child),
      ),
    );
  }
}

class Glass extends StatelessWidget {
  const Glass({super.key, required this.child, this.radius = 999, this.padding = EdgeInsets.zero, this.opacity = .1});
  final Widget child;
  final double radius, opacity;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: opacity),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: Colors.white.withValues(alpha: .2)),
            ),
            child: child,
          ),
        ),
      );
}

class Pill extends StatefulWidget {
  const Pill(this.label,
      {super.key, this.bg = K.coral, this.fg = Colors.white, this.outline = false, this.onTap, this.small = false, this.glow = false});
  final String label;
  final Color bg, fg;
  final bool outline, small, glow;
  final VoidCallback? onTap;

  @override
  State<Pill> createState() => _PillState();
}

class _PillState extends State<Pill> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final w = widget;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hover = true),
      onExit: (_) => setState(() => hover = false),
      child: GestureDetector(
        onTap: w.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(0, hover ? -2 : 0, 0),
          padding: EdgeInsets.symmetric(horizontal: w.small ? 20 : 26, vertical: w.small ? 12 : 16),
          decoration: BoxDecoration(
            color: w.outline ? Colors.white.withValues(alpha: hover ? .16 : .08) : w.bg,
            borderRadius: BorderRadius.circular(999),
            border: w.outline ? Border.all(color: w.fg.withValues(alpha: .35)) : null,
            boxShadow: w.glow
                ? [BoxShadow(color: K.coral.withValues(alpha: hover ? .6 : .45), blurRadius: 30, offset: const Offset(0, 14), spreadRadius: -6)]
                : null,
          ),
          child: Text(w.label, textAlign: TextAlign.center, style: sans(w.small ? 14 : 15, color: w.fg, weight: FontWeight.w700, height: 1.2)),
        ),
      ),
    );
  }
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) =>
      Text(text, style: sans(13, color: K.turq, weight: FontWeight.w700, spacing: 2));
}

class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 26});
  final double size;
  @override
  Widget build(BuildContext context) => Text.rich(TextSpan(children: [
        TextSpan(text: 'Camiguin', style: serif(size, color: Colors.white, weight: FontWeight.w600)),
        TextSpan(text: '.', style: serif(size, color: K.coral, weight: FontWeight.w600)),
      ]));
}

// ───────────────────────── Hero ─────────────────────────
class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.onNav});
  final void Function(int) onNav;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 1000;
      final pad = wide ? 80.0 : 24.0;
      return SizedBox(
        height: wide ? 920 : 880,
        child: Stack(fit: StackFit.expand, children: [
          Image.asset('assets/images/hero.jpg', fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xEB0D171F), Color(0x990D171F), Color(0x260D171F)], stops: [0, .5, 1]),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xD90D171F)],
                  stops: [.55, 1]),
            ),
          ),
          if (wide)
            Positioned(
              right: 0,
              top: 160,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
                child: Container(
                    width: 620, height: 620, decoration: BoxDecoration(shape: BoxShape.circle, color: K.turq.withValues(alpha: .35))),
              ),
            ),
          Positioned(
            left: pad,
            top: wide ? 220 : 150,
            width: wide ? 680 : c.maxWidth - pad * 2,
            child: HeroCopy(wide: wide, onNav: onNav),
          ),
          if (wide) const Positioned(right: 60, top: 150, width: 600, height: 640, child: PhotoStack()),
          Positioned(left: pad, right: wide ? null : pad, bottom: wide ? 60 : 32, child: Stats(wide: wide)),
        ]),
      );
    });
  }
}

class NavBar extends StatelessWidget {
  const NavBar({super.key, required this.onNav, required this.wide, this.solid = false});
  final void Function(int) onNav;
  final bool wide, solid;

  @override
  Widget build(BuildContext context) {
    const links = [('Home', 0), ('Tours', 4), ('About', 1), ('History', 3), ('Contact', 5)];
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: solid ? K.navy.withValues(alpha: .82) : Colors.transparent,
        boxShadow: solid ? const [BoxShadow(color: Colors.black26, blurRadius: 30, offset: Offset(0, 10))] : null,
      ),
      child: Glass(
      padding: const EdgeInsets.fromLTRB(28, 10, 10, 10),
      child: Row(children: [
        const Logo(),
        const Spacer(),
        if (wide)
          for (final (label, i) in links)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => onNav(i),
                  child: Text(label,
                      style: sans(15,
                          color: Colors.white.withValues(alpha: i == 0 ? 1 : .75),
                          weight: i == 0 ? FontWeight.w700 : FontWeight.w500)),
                ),
              ),
            ),
        if (wide) const Spacer(),
        Pill('Book a tour', small: true, onTap: () => onNav(4)),
      ]),
    ),
    );
  }
}

class HeroCopy extends StatelessWidget {
  const HeroCopy({super.key, required this.wide, required this.onNav});
  final bool wide;
  final void Function(int) onNav;

  @override
  Widget build(BuildContext context) {
    final h = wide ? 80.0 : 48.0;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: K.turq.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: K.turq.withValues(alpha: .45)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 8, height: 8, decoration: const BoxDecoration(color: K.turq, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Flexible(
            child: Text('THE ISLAND BORN OF FIRE  ·  CAMIGUIN, PH',
                style: sans(12, color: K.turq, weight: FontWeight.w700, spacing: 1.6)),
          ),
        ]),
      ),
      const SizedBox(height: 28),
      Text.rich(TextSpan(children: [
        TextSpan(text: 'Born of fire,\n', style: serif(h, color: Colors.white)),
        TextSpan(text: 'washed by the sea.', style: serif(h, color: K.turq, italic: true)),
      ])),
      const SizedBox(height: 28),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Text(
          'Volcanoes, white sandbars and sunken ruins — explore one of the Philippines’ most beautiful islands at its own unhurried pace.',
          style: sans(wide ? 19 : 17, color: Colors.white.withValues(alpha: .78), height: 1.6),
        ),
      ),
      const SizedBox(height: 28),
      Wrap(spacing: 14, runSpacing: 14, children: [
        Pill('Explore packages  →', glow: true, onTap: () => onNav(4)),
        Pill('See destinations', outline: true, onTap: () => onNav(3)),
      ]),
    ]);
  }
}

class Stats extends StatelessWidget {
  const Stats({super.key, required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    const items = [('5', 'Must-see destinations'), ('2', 'Curated tour packages'), ('₱3,900', 'Starting price / person')];
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) children.add(Container(width: 1, height: 40, color: Colors.white24, margin: EdgeInsets.symmetric(horizontal: wide ? 32 : 14)));
      children.add(Flexible(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(items[i].$1, style: serif(wide ? 30 : 22, color: Colors.white, weight: FontWeight.w600)),
          Text(items[i].$2, style: sans(wide ? 13 : 11, color: Colors.white60, weight: FontWeight.w500)),
        ]),
      ));
    }
    return Glass(
      radius: 24,
      opacity: .08,
      padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 18, vertical: 22),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

/// Three tilted photo cards with real 3D perspective.
class PhotoStack extends StatefulWidget {
  const PhotoStack({super.key});
  @override
  State<PhotoStack> createState() => _PhotoStackState();
}

class _PhotoStackState extends State<PhotoStack> with SingleTickerProviderStateMixin {
  late final AnimationController float =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat(reverse: true);

  @override
  void dispose() {
    float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const cards = [
      ('Gui-ob Church Ruins', 'church', 30.0, 70.0, 160.0, 30.0, -8.0),
      ('Katibawasan Falls', 'falls', 150.0, 110.0, 60.0, 22.0, -1.0),
      ('White Island', 'boat', 270.0, 150.0, -60.0, 14.0, 6.0),
    ];
    return AnimatedBuilder(
      animation: float,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(float.value);
        return Stack(clipBehavior: Clip.none, children: [
          for (final (i, card) in cards.indexed)
            Positioned(
              left: card.$3,
              top: card.$4 + math.sin((t + i * .3) * math.pi) * 10,
              child: Transform(
                alignment: Alignment.center,
                transform: tilt(rx: 4, ry: card.$6 - t * 4, rz: card.$7, z: card.$5),
                child: PhotoCard(title: card.$1, image: card.$2),
              ),
            ),
          Positioned(
            left: 430,
            top: 520 - t * 8,
            child: Transform(
              alignment: Alignment.center,
              transform: tilt(rx: 4, ry: 14, z: -160),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 18, 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .94),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 40, offset: Offset(0, 20))],
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('★', style: sans(16, color: K.coral, weight: FontWeight.w700)),
                  const SizedBox(width: 10),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Must visit', style: sans(14, weight: FontWeight.w700, height: 1.3)),
                    Text('White Island sandbar', style: sans(12, color: K.ink.withValues(alpha: .6), weight: FontWeight.w500, height: 1.3)),
                  ]),
                ]),
              ),
            ),
          ),
        ]);
      },
    );
  }
}

class PhotoCard extends StatelessWidget {
  const PhotoCard({super.key, required this.title, required this.image});
  final String title, image;

  @override
  Widget build(BuildContext context) => Container(
        width: 290,
        height: 400,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: Colors.white.withValues(alpha: .9), width: 6),
          boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 60, offset: Offset(0, 40))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(fit: StackFit.expand, children: [
            Image.asset('assets/images/$image.jpg', fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xBF0D171F)], stops: [.5, 1]),
              ),
            ),
            Positioned(left: 20, bottom: 20, child: Text(title, style: serif(22, color: Colors.white, weight: FontWeight.w600))),
          ]),
        ),
      );
}

// ───────────────────────── Explore ─────────────────────────
class ExploreSection extends StatelessWidget {
  const ExploreSection({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final left = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Eyebrow('01 — EXPLORE CAMIGUIN'),
      const SizedBox(height: 20),
      Text.rich(TextSpan(children: [
        TextSpan(text: 'A virtual paradise, ', style: serif(wide ? 58 : 40, height: 1.06)),
        TextSpan(text: 'sheltered from the rush.', style: serif(wide ? 58 : 40, italic: true, height: 1.06)),
      ])),
    ]);
    final right = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        'Small enough to drive around in a day, Camiguin packs volcanoes, cold and hot springs, waterfalls and white sandbars into one quiet island. Mornings start slow, the food is fresh from the sea, and every road ends somewhere worth seeing.',
        style: sans(wide ? 19 : 17, color: K.ink.withValues(alpha: .75), height: 1.7),
      ),
      const SizedBox(height: 32),
      Wrap(spacing: 10, runSpacing: 10, children: [
        for (final a in ['Game fishing', 'Trekking', 'Rappelling', 'Mountain climbing', 'White-water rafting'])
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(999), border: Border.all(color: K.ink.withValues(alpha: .12))),
            child: Text(a, style: sans(14, weight: FontWeight.w700, height: 1.2)),
          ),
      ]),
    ]);
    return Section(
      top: wide ? 140 : 90,
      bottom: wide ? 120 : 80,
      child: wide
          ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: left),
              const SizedBox(width: 100),
              Expanded(child: Padding(padding: const EdgeInsets.only(top: 44), child: right)),
            ])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [left, const SizedBox(height: 32), right]),
    );
  }
}

// ───────────────────────── Video ─────────────────────────
class VideoSection extends StatefulWidget {
  const VideoSection({super.key});
  @override
  State<VideoSection> createState() => _VideoSectionState();
}

class _VideoSectionState extends State<VideoSection> {
  YoutubePlayerController? controller;

  void play() => setState(() {
        controller = YoutubePlayerController.fromVideoId(
          videoId: K.youtubeId,
          autoPlay: true,
          params: const YoutubePlayerParams(showFullscreenButton: true),
        );
      });

  @override
  void dispose() {
    controller?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    return Section(
      top: 20,
      bottom: wide ? 120 : 80,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.end, runSpacing: 16, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            const Eyebrow('WATCH THE ISLAND'),
            const SizedBox(height: 16),
            Text.rich(TextSpan(children: [
              TextSpan(text: 'See Camiguin ', style: serif(wide ? 52 : 36)),
              TextSpan(text: 'from above.', style: serif(wide ? 52 : 36, italic: true)),
            ])),
          ]),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => openLink('https://youtu.be/${K.youtubeId}'),
              child: Text('Watch on YouTube  ↗',
                  style: sans(15, weight: FontWeight.w700).copyWith(decoration: TextDecoration.underline)),
            ),
          ),
        ]),
        const SizedBox(height: 40),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 80, offset: Offset(0, 40))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(wide ? 32 : 20),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: controller != null ? YoutubePlayer(controller: controller!) : _cover(),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _cover() => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: play,
          child: Stack(fit: StackFit.expand, children: [
            Image.asset('assets/images/hero.jpg', fit: BoxFit.cover),
            Container(color: K.ink.withValues(alpha: .35)),
            Center(
              child: Glass(
                padding: const EdgeInsets.all(27),
                opacity: .15,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: K.coral,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: K.coral.withValues(alpha: .5), blurRadius: 30, offset: const Offset(0, 12))],
                  ),
                  child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 56),
                ),
              ),
            ),
            Positioned(
              left: 32,
              top: 32,
              child: Glass(
                opacity: .14,
                padding: const EdgeInsets.fromLTRB(16, 10, 18, 10),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: K.coral, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Text('Aerial drone footage', style: sans(13, color: Colors.white, weight: FontWeight.w700, height: 1.2)),
                ]),
              ),
            ),
          ]),
        ),
      );
}

// ───────────────────────── Destinations (3D coverflow) ─────────────────────────
class DestinationsSection extends StatefulWidget {
  const DestinationsSection({super.key});
  @override
  State<DestinationsSection> createState() => _DestinationsSectionState();
}

class _DestinationsSectionState extends State<DestinationsSection> {
  static const places = [
    ('Gui-ob Church Ruins', 'HERITAGE', 'church'),
    ('Katibawasan Falls', 'WATERFALL', 'falls'),
    ('White Island', 'SANDBAR', 'boat'),
    ('Mount Hibok-Hibok', 'VOLCANO TREK', 'volcano'),
    ('Sunken Cemetery', 'UNDERWATER', 'cemetery'),
  ];
  int current = 2;

  void move(int by) => setState(() => current = (current + by).clamp(0, places.length - 1));

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final spacing = wide ? 230.0 : 110.0;
    // paint far cards first so the centre card sits on top
    final order = List.generate(places.length, (i) => i)..sort((a, b) => (b - current).abs().compareTo((a - current).abs()));

    return Section(
      color: K.navy,
      bottom: 110,
      top: wide ? 130 : 90,
      child: Column(children: [
        const Eyebrow('02 — PLACES TO VISIT'),
        const SizedBox(height: 18),
        Text.rich(
          TextSpan(children: [
            TextSpan(text: 'Five wonders, ', style: serif(wide ? 60 : 38, color: Colors.white)),
            TextSpan(text: 'one island.', style: serif(wide ? 60 : 38, color: K.turq, italic: true)),
          ]),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 18),
        Text('From a sandbar that appears with the tide to a cemetery beneath the sea.',
            textAlign: TextAlign.center, style: sans(18, color: Colors.white.withValues(alpha: .65))),
        const SizedBox(height: 60),
        GestureDetector(
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v.abs() > 100) move(v < 0 ? 1 : -1);
          },
          child: SizedBox(
            height: 500,
            width: double.infinity,
            child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
              for (final i in order)
                TweenAnimationBuilder<double>(
                  key: ValueKey(i),
                  tween: Tween(begin: (i - current).toDouble(), end: (i - current).toDouble()),
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeOutCubic,
                  builder: (context, d, child) {
                    final ad = d.abs();
                    return Transform(
                      alignment: Alignment.center,
                      transform: tilt(
                        x: d * spacing,
                        z: ad < 1 ? ad * 110 - 60 : 50 + (ad - 1) * 120,
                        ry: -d.clamp(-2.0, 2.0) * (ad < 1 ? 22 : 18),
                      ),
                      child: Opacity(opacity: (1 - (ad - 2).clamp(0.0, 1.0)), child: child),
                    );
                  },
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => setState(() => current = i),
                      child: DestinationCard(title: places[i].$1, tag: places[i].$2, image: places[i].$3),
                    ),
                  ),
                ),
            ]),
          ),
        ),
        const SizedBox(height: 40),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _arrow(Icons.arrow_back_rounded, () => move(-1)),
          const SizedBox(width: 24),
          for (var i = 0; i < places.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == current ? 28 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == current ? K.turq : Colors.white30,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          const SizedBox(width: 24),
          _arrow(Icons.arrow_forward_rounded, () => move(1)),
        ]),
      ]),
    );
  }

  Widget _arrow(IconData icon, VoidCallback onTap) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: .06),
              border: Border.all(color: Colors.white.withValues(alpha: .25)),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      );
}

class DestinationCard extends StatelessWidget {
  const DestinationCard({super.key, required this.title, required this.tag, required this.image});
  final String title, tag, image;

  @override
  Widget build(BuildContext context) => Container(
        width: 300,
        height: 420,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 70, offset: Offset(0, 40))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(fit: StackFit.expand, children: [
            Image.asset('assets/images/$image.jpg', fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xD90D171F)], stops: [.35, 1]),
              ),
            ),
            Positioned(
              left: 20,
              top: 20,
              child: Glass(
                opacity: .18,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Text(tag, style: sans(11, color: Colors.white, weight: FontWeight.w700, spacing: 1.1, height: 1.2)),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: serif(30, color: Colors.white, weight: FontWeight.w600, height: 1.1)),
                const SizedBox(height: 14),
                Text('Explore  →', style: sans(13, color: K.turq, weight: FontWeight.w700, spacing: .5)),
              ]),
            ),
          ]),
        ),
      );
}

// ───────────────────────── Packages ─────────────────────────
class PackagesSection extends StatelessWidget {
  const PackagesSection({super.key});

  static const t1 = [(10, '₱3,900'), (9, '₱4,100'), (8, '₱4,225'), (7, '₱4,455'), (6, '₱4,460'), (5, '₱5,040'), (4, '₱5,295'), (3, '₱6,100'), (2, '₱7,800')];
  static const t2 = [(10, '₱4,400'), (9, '₱4,600'), (8, '₱4,725'), (7, '₱4,955'), (6, '₱5,960'), (5, '₱5,540'), (4, '₱5,795'), (3, '₱6,600'), (2, '₱8,450')];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    const c1 = PackageCard(name: '3 Days & 2 Nights', from: '₱3,900', badge: 'CLASSIC', tiers: t1);
    const c2 = PackageCard(name: '4 Days & 3 Nights', from: '₱4,400', badge: 'MOST COMPLETE', tiers: t2, dark: true);
    final title = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      const Eyebrow('03 — TRAVEL & TOUR PACKAGES'),
      const SizedBox(height: 18),
      Text.rich(TextSpan(children: [
        TextSpan(text: 'Pick your ', style: serif(wide ? 60 : 40)),
        TextSpan(text: 'pace.', style: serif(wide ? 60 : 40, italic: true)),
      ])),
    ]);
    final note = SizedBox(
      width: 440,
      child: Text(
        'Prices are per person and drop as your group grows. Every package includes transfers, ferry, tours and your stay.',
        style: sans(17, color: K.ink.withValues(alpha: .65), height: 1.65),
      ),
    );
    return Section(
      top: wide ? 130 : 80,
      bottom: wide ? 130 : 80,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        wide
            ? Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.end, children: [title, note])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, const SizedBox(height: 16), note]),
        const SizedBox(height: 64),
        wide
            ? const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: c1),
                SizedBox(width: 32),
                Expanded(child: c2),
              ])
            : const Column(children: [c1, SizedBox(height: 24), c2]),
      ]),
    );
  }
}

class PackageCard extends StatelessWidget {
  const PackageCard({super.key, required this.name, required this.from, required this.badge, required this.tiers, this.dark = false});
  final String name, from, badge;
  final List<(int, String)> tiers;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : K.ink;
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.all(narrow ? 28 : 44),
      decoration: BoxDecoration(
        color: dark ? null : Colors.white,
        gradient: dark
            ? const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [K.navy, Color(0xFF0F4D5C)])
            : null,
        borderRadius: BorderRadius.circular(32),
        border: dark ? null : Border.all(color: K.ink.withValues(alpha: .08)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: dark ? .28 : .08), blurRadius: 60, offset: const Offset(0, 30))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(name, style: serif(narrow ? 24 : 30, color: fg, weight: FontWeight.w600))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: dark ? K.coral : K.turq.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(badge, style: sans(11, color: dark ? Colors.white : K.navy, weight: FontWeight.w700, height: 1.2)),
          ),
        ]),
        const SizedBox(height: 28),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Text('from ', style: sans(16, color: fg.withValues(alpha: .6), weight: FontWeight.w500)),
          Text(from, style: serif(narrow ? 48 : 64, color: dark ? K.turq : K.ink)),
          Text(' / person', style: sans(16, color: fg.withValues(alpha: .6), weight: FontWeight.w500)),
        ]),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('GROUP SIZE', style: sans(11, color: fg.withValues(alpha: .5), weight: FontWeight.w700, spacing: 1.5)),
            Text('PRICE / PERSON', style: sans(11, color: fg.withValues(alpha: .5), weight: FontWeight.w700, spacing: 1.5)),
          ]),
        ),
        for (final (pax, price) in tiers)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: fg.withValues(alpha: .1)))),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Min. $pax pax', style: sans(15, color: fg.withValues(alpha: .8), weight: FontWeight.w500)),
              Text(price, style: sans(15, color: fg, weight: FontWeight.w700)),
            ]),
          ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: Pill('Book this package  →', bg: dark ? K.coral : K.ink, onTap: () => openLink('tel:09123456789')),
        ),
      ]),
    );
  }
}

// ───────────────────────── Inclusions ─────────────────────────
class InclusionsSection extends StatelessWidget {
  const InclusionsSection({super.key});

  static const items = [
    ('Airport transfers', 'Laguindingan Airport ⇄ CDO hotel, round trip.'),
    ('Land transfer', 'Cagayan de Oro ⇄ Balingoan Wharf, round trip.'),
    ('Ferry crossing', 'Balingoan Wharf ⇄ Benoni Port, round trip.'),
    ('Seaport transfer', 'Benoni Port ⇄ your Camiguin resort, round trip.'),
    ('Countryside tour', 'Katibawasan Falls, Gui-ob Ruins, Sunken Cemetery & Mt. Hibok-Hibok.'),
    ('White Island boat trip', 'A boat ride out to the island’s famous sandbar.'),
    ('Stay at Secret Cove', 'Accommodation at Secret Cove, Camiguin.'),
    ('White-water rafting', 'A beginners’ course for first-time rafters.'),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    return Section(
      top: 40,
      bottom: 50,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Eyebrow('04 — PACKAGE INCLUSIONS'),
        const SizedBox(height: 18),
        Text.rich(TextSpan(children: [
          TextSpan(text: 'Everything handled, ', style: serif(wide ? 56 : 38)),
          TextSpan(text: 'door to shore.', style: serif(wide ? 56 : 38, italic: true)),
        ])),
        const SizedBox(height: 56),
        LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth >= 1100 ? 4 : c.maxWidth >= 640 ? 2 : 1;
          final w = (c.maxWidth - 32 * (cols - 1)) / cols;
          return Wrap(spacing: 32, runSpacing: 32, children: [
            for (final (i, item) in items.indexed)
              _InclusionTile(width: w, number: '${i + 1}'.padLeft(2, '0'), title: item.$1, text: item.$2),
          ]);
        }),
      ]),
    );
  }
}

class _InclusionTile extends StatefulWidget {
  const _InclusionTile({required this.width, required this.number, required this.title, required this.text});
  final double width;
  final String number, title, text;
  @override
  State<_InclusionTile> createState() => _InclusionTileState();
}

class _InclusionTileState extends State<_InclusionTile> {
  bool hover = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: widget.width,
          constraints: const BoxConstraints(minHeight: 220),
          transform: Matrix4.translationValues(0, hover ? -6 : 0, 0),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: K.ink.withValues(alpha: .07)),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: hover ? .1 : .05), blurRadius: 40, offset: const Offset(0, 16))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: K.turq.withValues(alpha: .15), borderRadius: BorderRadius.circular(14)),
              child: Text(widget.number, style: serif(18, color: const Color(0xFF128075), weight: FontWeight.w600)),
            ),
            const SizedBox(height: 16),
            Text(widget.title, style: serif(22, weight: FontWeight.w600, height: 1.2)),
            const SizedBox(height: 16),
            Text(widget.text, style: sans(14, color: K.ink.withValues(alpha: .62), height: 1.55)),
          ]),
        ),
      );
}

// ───────────────────────── CTA ─────────────────────────
class CtaSection extends StatelessWidget {
  const CtaSection({super.key, required this.onBook});
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final banner = Container(
      height: wide ? 440 : 420,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 90, offset: Offset(0, 50))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: Stack(fit: StackFit.expand, children: [
          Image.asset('assets/images/volcano.jpg', fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xE60D171F), Color(0x590D171F), Color(0x1A0D171F)], stops: [0, .7, 1]),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(wide ? 72 : 28),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              const Eyebrow('READY WHEN YOU ARE'),
              const SizedBox(height: 24),
              Text.rich(TextSpan(children: [
                TextSpan(text: 'Your island escape\n', style: serif(wide ? 58 : 34, color: Colors.white)),
                TextSpan(text: 'starts at ₱3,900.', style: serif(wide ? 58 : 34, color: Colors.white, italic: true)),
              ])),
              const SizedBox(height: 24),
              Wrap(spacing: 14, runSpacing: 14, children: [
                Pill('Book a tour  →', onTap: onBook),
                Pill('Call 0912 345 6789', outline: true, onTap: () => openLink('tel:09123456789')),
              ]),
            ]),
          ),
        ]),
      ),
    );
    return Section(
      top: 20,
      bottom: 100,
      child: wide ? Transform(alignment: Alignment.center, transform: tilt(rx: 10), child: banner) : banner,
    );
  }
}

// ───────────────────────── Footer ─────────────────────────
class FooterSection extends StatelessWidget {
  const FooterSection({super.key, required this.onNav});
  final void Function(int) onNav;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    Widget link(String t, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.only(top: 14),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(onTap: onTap, child: Text(t, style: sans(15, color: Colors.white70, weight: FontWeight.w500))),
          ),
        );
    Widget col(String title, List<Widget> rows) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: sans(12, color: K.turq, weight: FontWeight.w700, spacing: 1.7)),
          ...rows,
        ]);

    final brand = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Logo(size: 34),
      const SizedBox(height: 16),
      SizedBox(
        width: 320,
        child: Text('Tours, stories and travel help for the island born of fire.',
            style: sans(15, color: Colors.white54, height: 1.6)),
      ),
    ]);
    final cols = Wrap(spacing: 96, runSpacing: 32, children: [
      col('EXPLORE', [
        link('Home', () => onNav(0)),
        link('Tours', () => onNav(4)),
        link('About', () => onNav(1)),
        link('History', () => onNav(3)),
      ]),
      col('CONTACT', [
        link('0912 345 6789', () => openLink('tel:0912 345 6789')),
        link('hello@camiguintravel.com', () => openLink('mailto:hello@camiguintravel.com')),
        link('Mambajao, Camiguin', () {}),
        link('Facebook', () => openLink('https://www.facebook.com/')),
      ]),
    ]);

    return Section(
      color: K.ink,
      top: 80,
      bottom: 40,
      child: Column(children: [
        wide
            ? Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [brand, cols])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [brand, const SizedBox(height: 40), cols]),
        const SizedBox(height: 56),
        Container(
          padding: const EdgeInsets.only(top: 28),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.white12))),
          child: Wrap(alignment: WrapAlignment.spaceBetween, runSpacing: 8, children: [
            SizedBox(
              width: wide ? 640 : double.infinity,
              child: Text('© 2025 Camiguin Tourism. All rights reserved.', style: sans(13, color: Colors.white38)),
            ),
            Text('Made with care in Northern Mindanao', style: sans(13, color: Colors.white38)),
          ]),
        ),
      ]),
    );
  }
}
