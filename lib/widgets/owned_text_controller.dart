import 'package:flutter/widgets.dart';

/// Owns a [TextEditingController] inside widget [State] so it is disposed when
/// the hosting route/sheet is unmounted after exit animations complete.
class OwnedTextController extends StatefulWidget {
  final String initialText;
  final Widget Function(BuildContext context, TextEditingController controller)
  builder;

  const OwnedTextController({
    super.key,
    this.initialText = '',
    required this.builder,
  });

  @override
  State<OwnedTextController> createState() => _OwnedTextControllerState();
}

class _OwnedTextControllerState extends State<OwnedTextController> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}
