import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// The camera preview: the plate, frame corners and a hint.
class Viewfinder extends StatelessWidget {
  const Viewfinder({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(NouriRadius.camera),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Illustration(Picture.ciorbaBurta),
          const CustomPaint(painter: _FrameCornersPainter()),
          Positioned(
            left: 0,
            right: 0,
            bottom: NouriSpace.x20,
            child: Center(
              child: Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: NouriColors.cameraLabel, borderRadius: BorderRadius.circular(16)),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    'Plate in the frame. Nouri guesses, you confirm.',
                    maxLines: 1,
                    style: NouriText.caption.copyWith(color: NouriColors.surface),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Four 30 px corner brackets, 40 px in from the sides and 80 px in from
/// the top and bottom (mockup: on a 350 x 520 preview).
class _FrameCornersPainter extends CustomPainter {
  const _FrameCornersPainter();

  static const _side = 40.0;
  static const _edge = 80.0;
  static const _arm = 30.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = NouriColors.surface;
    const left = _side;
    final right = size.width - _side;
    const top = _edge;
    final bottom = size.height - _edge;
    final path = Path()
      ..moveTo(left, top + _arm)
      ..lineTo(left, top)
      ..lineTo(left + _arm, top)
      ..moveTo(right, top + _arm)
      ..lineTo(right, top)
      ..lineTo(right - _arm, top)
      ..moveTo(left, bottom - _arm)
      ..lineTo(left, bottom)
      ..lineTo(left + _arm, bottom)
      ..moveTo(right, bottom - _arm)
      ..lineTo(right, bottom)
      ..lineTo(right - _arm, bottom);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_FrameCornersPainter old) => false;
}

/// The round shutter button.
class Shutter extends StatelessWidget {
  const Shutter({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 76,
      child: NouriTap(
        onTap: onTap,
        semanticLabel: 'Take photo',
        border: const BorderSide(color: NouriColors.onPicture, width: 4),
        borderRadius: BorderRadius.circular(38),
        child: Padding(
          padding: const EdgeInsets.all(NouriSpace.x4),
          child: Container(
            decoration: const BoxDecoration(color: NouriColors.surface, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}
