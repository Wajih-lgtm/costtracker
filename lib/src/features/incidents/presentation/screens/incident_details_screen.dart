import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeline_tile/timeline_tile.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

import '../../../../presentation/screens/not_found_screen.dart';
import '../../domain/incident_model.dart';
import '../../domain/incident_status.dart';
import 'incidents_list_screen.dart';
import '../../../../../main.dart';

// Fetches a single incident from the list provider by ID
final incidentProvider = Provider.autoDispose.family<Incident?, String>((ref, id) {
  final incidents = ref.watch(incidentsProvider);
  try {
    return incidents.firstWhere((incident) => incident.id == id);
  } catch (e) {
    return null; // Return null if not found
  }
});

class IncidentDetailsScreen extends ConsumerStatefulWidget {
  final String incidentId;

  const IncidentDetailsScreen({super.key, required this.incidentId});

  @override
  _IncidentDetailsScreenState createState() => _IncidentDetailsScreenState();
}

class _IncidentDetailsScreenState extends ConsumerState<IncidentDetailsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _isFinanceUser = false;

  @override
  void initState() {
    super.initState();
    // Initialize with a default length, will be updated
    _tabController = TabController(length: 3, vsync: this);
    _checkUserRole();
  }

  void _checkUserRole() {
    final role = ref.read(authServiceProvider.notifier).userRole;
    setState(() {
      _isFinanceUser = role == 'finance';
      _tabController.dispose(); // Dispose old controller
      _tabController = TabController(length: _isFinanceUser ? 4 : 3, vsync: this);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final incident = ref.watch(incidentProvider(widget.incidentId));

    if (incident == null) {
      return const NotFoundScreen(message: 'Incident not found');
    }

    final tabs = [
      const Tab(text: 'Overview'),
      const Tab(text: 'Attachments'),
      const Tab(text: 'Comments'),
      if (_isFinanceUser) const Tab(text: 'Costing'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(incident.title ?? 'Incident Details'),
        bottom: TabBar(
          controller: _tabController,
          tabs: tabs,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(incident),
          _buildAttachmentsTab(incident),
          _buildCommentsTab(incident),
          if (_isFinanceUser) _buildCostingTab(incident),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(Incident incident) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Description', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(incident.description ?? 'No description provided.'),
          const Divider(height: 32),
          Text('Status History', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          _buildStatusHistory(incident.statusHistory),
        ],
      ),
    );
  }

  Widget _buildStatusHistory(List<IncidentStatus> history) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final status = history[index];
        return TimelineTile(
          alignment: TimelineAlign.manual,
          lineXY: 0.1,
          isFirst: index == 0,
          isLast: index == history.length - 1,
          indicatorStyle: IndicatorStyle(
            width: 20,
            color: Theme.of(context).primaryColor,
          ),
          endChild: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(status.name, style: Theme.of(context).textTheme.titleMedium),
          ),
        );
      },
    );
  }

  Widget _buildAttachmentsTab(Incident incident) {
    if (incident.attachments.isEmpty) {
      return const Center(child: Text('No attachments.'));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(8.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8.0,
        mainAxisSpacing: 8.0,
      ),
      itemCount: incident.attachments.length,
      itemBuilder: (context, index) {
        return _buildAttachmentPreview(incident.attachments[index]);
      },
    );
  }

  Widget _buildCommentsTab(Incident incident) {
    return const Center(child: Text('Comments will be displayed here.'));
  }

  Widget _buildCostingTab(Incident incident) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Costing Details', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('Total Estimated Cost'),
            trailing: Text(
              '\$${incident.cost?.toStringAsFixed(2) ?? '0.00'}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentPreview(String path) {
    final file = File(path);
    final isImage = ['jpg', 'jpeg', 'png'].any((ext) => path.toLowerCase().endsWith(ext));
    final isVideo = ['mp4', 'mov'].any((ext) => path.toLowerCase().endsWith(ext));

    if (isImage) {
      return Image.file(file, fit: BoxFit.cover);
    } else if (isVideo) {
      return VideoPlayerWidget(videoPath: path);
    } else {
      return Container(
        color: Colors.grey[300],
        child: const Icon(Icons.insert_drive_file, size: 50),
      );
    }
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final String videoPath;

  const VideoPlayerWidget({super.key, required this.videoPath});

  @override
  _VideoPlayerWidgetState createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _videoPlayerController;
  late ChewieController _chewieController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      _videoPlayerController = VideoPlayerController.file(File(widget.videoPath));
      await _videoPlayerController.initialize();
      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: false,
        looping: false,
      );
    } catch (e) {
      print("Error initializing video player: $e");
    }
    if (mounted) {
       setState(() {
         _isLoading = false;
       });
    }
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!_videoPlayerController.value.isInitialized) {
      return const Center(child: Icon(Icons.error, color: Colors.red,));
    }
    return Chewie(
      controller: _chewieController,
    );
  }
}
