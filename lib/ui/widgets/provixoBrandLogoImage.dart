import '../../app/generalImports.dart';

/// ProVixo brand mark (icon + wordmark) for splash and auth screens.
class ProvixoBrandLogoImage extends StatelessWidget {
  const ProvixoBrandLogoImage.auth({super.key}) : _splash = false;

  const ProvixoBrandLogoImage.splash({super.key}) : _splash = true;

  final bool _splash;

  @override
  Widget build(BuildContext context) {
    if (_splash) {
      return Image.asset(
        AppAssets.provixoBrandLogo,
        width: MediaQuery.sizeOf(context).width * 0.72,
        fit: BoxFit.contain,
      );
    }
    return Image.asset(
      AppAssets.provixoBrandLogo,
      width: 220,
      fit: BoxFit.contain,
    );
  }
}
