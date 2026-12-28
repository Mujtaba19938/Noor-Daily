import 'package:material_ui/material_ui.dart';
import 'package:noor_daily/theme/app_theme.dart';
import 'package:noor_daily/theme/mosque_scene.dart';

/// A page with a drawn scene above a title, text and controls.
class ScenePage extends StatelessWidget {
  const new({
    required this.view,
    required this.title,
    required this.body,
    required this.footer,
    this.children = const [],
    this.sceneShare = 0.55,
    this.indicator,
    super.key,
  });

  final MosqueView view;
  final String title;
  final String body;
  final List<Widget> children;

  /// Stays at the bottom while the rest scrolls.
  final Widget footer;
  final Widget? indicator;

  /// How much of the screen's height the scene takes.
  final double sceneShare;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.scene.ground,
    body: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [context.colors.scene.ground, context.colors.scene.ground, context.colors.page],
          stops: const [0, 0.55, 1],
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(
                  height: MediaQuery.sizeOf(context).height * sceneShare,
                  child: MosqueScene(view),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 6, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (indicator != null) ...[
                        Center(child: indicator),
                        const SizedBox(height: 14),
                      ],
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: context.text.displaySmall,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        body,
                        style: context.text.bodyMedium!.copyWith(color: context.colors.textSoft),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ...children,
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 14), child: footer),
          ),
        ],
      ),
    ),
  );
}
