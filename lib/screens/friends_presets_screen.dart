import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hawahawa/constants/colors.dart';
import 'package:hawahawa/services/firebase_presets_service.dart';
import 'package:hawahawa/services/firebase_social_service.dart';
import 'package:hawahawa/providers/customizer_provider.dart';
import 'package:hawahawa/widgets/scene_panel.dart';

class FriendsPresetsScreen extends ConsumerStatefulWidget {
  const FriendsPresetsScreen({super.key});

  @override
  ConsumerState<FriendsPresetsScreen> createState() => _FriendsPresetsScreenState();
}

class _FriendsPresetsScreenState extends ConsumerState<FriendsPresetsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkPrimary,
      appBar: AppBar(
        title: const Text('PRESETS'),
        backgroundColor: kDarkPrimary,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: kDarkAccent,
          labelColor: kDarkText,
          unselectedLabelColor: kDarkText.withOpacity(0.5),
          tabs: const [
            Tab(text: 'MY PRESETS'),
            Tab(text: 'FRIENDS PRESETS'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMyPresetsTab(),
          _buildFriendsPresetsTab(),
        ],
      ),
    );
  }

  Widget _buildMyPresetsTab() {
    final presetsService = ref.watch(firebasePresetsServiceProvider);
    
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: presetsService.getUserPresets(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kDarkAccent));
        }

        final presets = snapshot.data ?? [];

        if (presets.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_off, size: 80, color: kDarkText.withOpacity(0.3)),
                const SizedBox(height: 16),
                Text(
                  'No saved presets',
                  style: TextStyle(color: kDarkText.withOpacity(0.5), fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  'Save presets from the Customizer',
                  style: TextStyle(color: kDarkText.withOpacity(0.3), fontSize: 14),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: presets.length,
          itemBuilder: (context, index) {
            final preset = presets[index];
            final presetName = preset['presetName'] ?? 'Untitled';
            final isPublic = preset['isPublic'] ?? false;
            final presetId = preset['id'];

            return Card(
              color: kDarkSecondary,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(preset['skyGradientTop'] ?? 0xFF1A0B2E),
                        Color(preset['skyGradientBottom'] ?? 0xFF431E4E),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: kDarkAccent),
                  ),
                ),
                title: Text(
                  presetName,
                  style: const TextStyle(color: kDarkText, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  isPublic ? 'Public' : 'Private',
                  style: TextStyle(
                    color: isPublic ? Colors.green : kDarkText.withOpacity(0.5),
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(
                        isPublic ? Icons.public : Icons.lock,
                        color: isPublic ? Colors.green : kDarkText.withOpacity(0.5),
                      ),
                      onPressed: () async {
                        try {
                          await presetsService.togglePublic(presetId, !isPublic);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isPublic ? 'Preset is now private' : 'Preset is now public',
                                ),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.download, color: kDarkAccent),
                      onPressed: () {
                        _loadPreset(preset);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: kDarkSecondary,
                            title: const Text('Delete Preset', style: TextStyle(color: kDarkText)),
                            content: Text(
                              'Delete "$presetName"?',
                              style: const TextStyle(color: kDarkText),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('CANCEL', style: TextStyle(color: kDarkAccent)),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('DELETE', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          try {
                            await presetsService.deletePreset(presetId);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Preset deleted')),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFriendsPresetsTab() {
    final presetsService = ref.watch(firebasePresetsServiceProvider);
    final socialService = ref.watch(firebaseSocialServiceProvider);
    
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: socialService.getFriends(),
      builder: (context, friendsSnapshot) {
        if (friendsSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kDarkAccent));
        }

        final friends = friendsSnapshot.data ?? [];
        final friendIds = friends.map((f) => f['userId'] as String).toList();

        if (friends.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 80, color: kDarkText.withOpacity(0.3)),
                const SizedBox(height: 16),
                Text(
                  'No friends yet',
                  style: TextStyle(color: kDarkText.withOpacity(0.5), fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add friends to see their presets',
                  style: TextStyle(color: kDarkText.withOpacity(0.3), fontSize: 14),
                ),
              ],
            ),
          );
        }

        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: presetsService.getPublicPresets(),
          builder: (context, presetsSnapshot) {
            if (presetsSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: kDarkAccent));
            }

            final allPresets = presetsSnapshot.data ?? [];
            // Filter to show only friends' public presets
            final friendsPresets = allPresets.where((preset) {
              final userId = preset['userId'] as String?;
              return userId != null && friendIds.contains(userId);
            }).toList();

            if (friendsPresets.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cloud_off, size: 80, color: kDarkText.withOpacity(0.3)),
                    const SizedBox(height: 16),
                    Text(
                      'No presets from friends',
                      style: TextStyle(color: kDarkText.withOpacity(0.5), fontSize: 16),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: friendsPresets.length,
              itemBuilder: (context, index) {
                final preset = friendsPresets[index];
                final presetName = preset['presetName'] ?? 'Untitled';
                final userId = preset['userId'];
                
                // Find friend's username
                final friend = friends.firstWhere(
                  (f) => f['userId'] == userId,
                  orElse: () => {'username': 'Unknown'},
                );
                final friendUsername = friend['username'] ?? 'Unknown';

                return Card(
                  color: kDarkSecondary,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(preset['skyGradientTop'] ?? 0xFF1A0B2E),
                            Color(preset['skyGradientBottom'] ?? 0xFF431E4E),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: kDarkAccent),
                      ),
                    ),
                    title: Text(
                      presetName,
                      style: const TextStyle(color: kDarkText, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'by @$friendUsername',
                      style: TextStyle(color: kDarkAccent),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.download, color: kDarkAccent),
                      onPressed: () {
                        _loadPreset(preset);
                      },
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _loadPreset(Map<String, dynamic> presetData) {
    final presetsService = ref.read(firebasePresetsServiceProvider);
    final preset = presetsService.mapToPreset(presetData);
    ref.read(customizerProvider.notifier).loadPreset(preset);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Loaded preset: ${presetData['presetName']}'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context);
  }
}
