import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, provider, child) {
        return PopScope(
          // Disable back button ketika mode aktif
          canPop: !provider.isModeActive,
          onPopInvokedWithResult: (bool didPop, dynamic result) {
            if (!didPop && provider.isModeActive) {
              // Tampilkan pesan bahwa back button dinonaktifkan
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Mode pinning aktif. Tombol back dinonaktifkan.'),
                  duration: Duration(seconds: 2),
                ),
              );
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Activity Monitor & Penalty'),
              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
              centerTitle: true,
              // Nonaktifkan back button di AppBar juga
              automaticallyImplyLeading: !provider.isModeActive,
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Status Card
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          const Text(
                            'Status Mode',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: provider.isModeActive
                                  ? Colors.green.withOpacity(0.2)
                                  : Colors.grey.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              provider.isModeActive ? 'AKTIF' : 'NONAKTIF',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: provider.isModeActive
                                    ? Colors.green
                                    : Colors.grey,
                              ),
                            ),
                          ),
                          if (provider.isModeActive) ...[
                            const SizedBox(height: 20),
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.lock, color: Colors.orange),
                                SizedBox(width: 10),
                                Text(
                                  'Mode Pinning Aktif',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Aplikasi terkunci. Tombol back dan navigasi dinonaktifkan.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Control Buttons
                  SizedBox(
                    width: double.infinity,
                    child: provider.isModeActive
                        ? ElevatedButton.icon(
                            onPressed: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Nonaktifkan Mode?'),
                                  content: const Text(
                                    'Apakah Anda yakin ingin menonaktifkan mode pinning?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(false),
                                      child: const Text('Batal'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(true),
                                      child: const Text('Nonaktifkan'),
                                    ),
                                  ],
                                ),
                              );

                              if (confirmed == true) {
                                await provider.disableMode();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Mode dinonaktifkan'),
                                    ),
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.stop),
                            label: const Text(
                              'Nonaktifkan Mode',
                              style: TextStyle(fontSize: 18),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          )
                        : ElevatedButton.icon(
                            onPressed: () async {
                              await provider.enableMode();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Mode pinning diaktifkan'),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.play_arrow),
                            label: const Text(
                              'Aktifkan Mode',
                              style: TextStyle(fontSize: 18),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
