import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/common/skeleton/skeleton.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:material_ui/material_ui.dart';

class VideoCardVSkeleton extends StatelessWidget {
  const VideoCardVSkeleton({super.key, this.skeleton = true});

  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final color = ColorScheme.of(context).onInverseSurface;
    final child = Column(
      crossAxisAlignment: .start,
      children: [
        AspectRatio(
          aspectRatio: Style.aspectRatio,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: RevTokens.coverCorners,
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const .fromLTRB(2, 6, 2, 4),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Container(width: 200, height: 13, color: color),
                Container(
                  height: 13,
                  width: 140,
                  color: color,
                  margin: const .only(top: 5),
                ),
                const SizedBox(height: 4),
                Container(height: 11, width: 75, color: color),
              ],
            ),
          ),
        ),
      ],
    );
    if (skeleton) return Skeleton(child: child);
    return child;
  }
}
