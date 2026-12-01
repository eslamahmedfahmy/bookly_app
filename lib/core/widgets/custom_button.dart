import 'package:bookly_app/core/utils/styles.dart';
import 'package:material_ui/material_ui.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.btnText,
    this.backgroundColor = const Color(0xffEF8262),
    this.borderRadius,
    this.btnTextColor = Colors.white,
    this.onPressed,
    this.icon,
  });
  final String btnText;
  final Color btnTextColor;
  final Color backgroundColor;
  final BorderRadiusGeometry? borderRadius;
  final void Function()? onPressed;
  final Widget? icon;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48.0,
      child: TextButton(
        style: TextButton.styleFrom(
            backgroundColor: backgroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: borderRadius ?? BorderRadius.circular(12.0),
            )),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              icon!,
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                btnText,
                overflow: TextOverflow.ellipsis,
                style: Styles.text16.copyWith(color: btnTextColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}