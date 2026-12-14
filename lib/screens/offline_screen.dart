import 'package:material_ui/material_ui.dart';

class OfflineScreen extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onSavedBulletins;

  const OfflineScreen({
    super.key,
    required this.onRetry,
    required this.onSavedBulletins,
  });

  static const Color parishColor = Color(0xFF294F53);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/branding/parish_logo.png',
                  width: 120,
                  height: 120,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.church_outlined,
                      size: 72,
                      color: parishColor,
                    );
                  },
                ),
                const SizedBox(height: 16),
                const Text(
                  'Our Lady of the Lake',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: parishColor,
                  ),
                ),
                const SizedBox(height: 32),
                const Icon(
                  Icons.wifi_off_rounded,
                  size: 64,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                const Text(
                  'You are currently offline',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'An internet connection is needed to access '
                  'the parish website. Please check your Wi-Fi '
                  'or mobile data connection.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try Again'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onSavedBulletins,
                    icon: const Icon(Icons.folder_open),
                    label: const Text('Saved Bulletins'),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Previously downloaded bulletins remain '
                  'available without an internet connection.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 16),
                const Text(
                  'The app will automatically try to reconnect '
                  'when your network connection is restored.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
