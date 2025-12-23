import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:file_picker/file_picker.dart';


import '../../domain/incident_model.dart';
import '../../domain/incident_status.dart';

class CreateIncidentScreen extends ConsumerStatefulWidget {
  const CreateIncidentScreen({super.key});

  @override
  ConsumerState<CreateIncidentScreen> createState() => _CreateIncidentScreenState();
}

class _CreateIncidentScreenState extends ConsumerState<CreateIncidentScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _title;
  String? _projectId;
  String? _siteId;
  String? _wbsId;
  String? _subcontractor;
  String? _type;
  String? _description;
  double? _quantity;
  double? _timeLossHours;
  double? _equipmentHours;
  String? _severity;
  String? _rootCause;
  String? _correctiveAction;
  String? _assignee;
  DateTime? _dueDate;
  double? _latitude;
  double? _longitude;
  final List<String> _attachments = [];

  @override
  void initState() {
    super.initState();
    _captureLocation();
  }

  Future<void> _captureLocation() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      try {
        final position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);
        setState(() {
          _latitude = position.latitude;
          _longitude = position.longitude;
        });
      } catch (e) {
        // Handle error
        debugPrint('Error capturing location: $e');
      }
    }
  }

  Future<void> _addImageAttachment() async {
    final picker = ImagePicker();
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Image'),
        content: const Text('Choose image source'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, ImageSource.camera),
            child: const Text('Camera'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
            child: const Text('Gallery'),
          ),
        ],
      ),
    );

    if (source == null) return;

    final XFile? pickedFile = await picker.pickImage(source: source);
    
    if (pickedFile != null) {
      final tempDir = await getTemporaryDirectory();
      final targetPath = '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      final result = await FlutterImageCompress.compressAndGetFile(
        pickedFile.path,
        targetPath,
        quality: 80,
      );

      if (result != null) {
        setState(() {
          _attachments.add(result.path);
        });
      }
    }
  }
  
    Future<void> _addVideoAttachment() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.video);
    if (result != null && result.files.single.path != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = result.files.single.name;
      final savedFile = await File(result.files.single.path!).copy('${appDir.path}/$fileName');
      setState(() {
        _attachments.add(savedFile.path);
      });
    }
  }


  void _saveAsDraft() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final incident = Incident(
        title: _title,
        projectId: _projectId,
        siteId: _siteId,
        wbsId: _wbsId,
        subcontractor: _subcontractor,
        type: _type,
        description: _description,
        quantity: _quantity,
        timeLossHours: _timeLossHours,
        equipmentHours: _equipmentHours,
        severity: _severity,
        rootCause: _rootCause,
        correctiveAction: _correctiveAction,
        assignee: _assignee,
        dueDate: _dueDate,
        createdAt: DateTime.now(),
        latitude: _latitude,
        longitude: _longitude,
        status: IncidentStatus.draft,
        statusHistory: [IncidentStatus.draft],
        attachments: _attachments,
      );
      // Implement saving logic
      debugPrint("Saving draft: ${incident.title}");
      Navigator.of(context).pop();
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final incident = Incident(
        title: _title,
        projectId: _projectId,
        siteId: _siteId,
        wbsId: _wbsId,
        subcontractor: _subcontractor,
        type: _type,
        description: _description,
        quantity: _quantity,
        timeLossHours: _timeLossHours,
        equipmentHours: _equipmentHours,
        severity: _severity,
        rootCause: _rootCause,
        correctiveAction: _correctiveAction,
        assignee: _assignee,
        dueDate: _dueDate,
        createdAt: DateTime.now(),
        latitude: _latitude,
        longitude: _longitude,
        status: IncidentStatus.submitted,
        statusHistory: [IncidentStatus.draft, IncidentStatus.submitted],
        attachments: _attachments,
      );
      // Implement submission logic
      debugPrint("Submitting incident: ${incident.title}");
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Incident'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter a title' : null,
                onSaved: (value) => _title = value,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Project ID'),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter a project ID' : null,
                onSaved: (value) => _projectId = value,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Site ID'),
                validator: (value) =>
                    value!.isEmpty ? 'Please enter a site ID' : null,
                onSaved: (value) => _siteId = value,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'WBS ID'),
                onSaved: (value) => _wbsId = value,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Subcontractor'),
                onSaved: (value) => _subcontractor = value,
              ),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Type'),
                items: ['Error', 'Waste']
                    .map((label) => DropdownMenuItem(
                          value: label,
                          child: Text(label),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _type = value;
                  });
                },
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                onSaved: (value) => _description = value,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
                onSaved: (value) => _quantity = double.tryParse(value!),
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Time Loss (Hours)'),
                keyboardType: TextInputType.number,
                onSaved: (value) => _timeLossHours = double.tryParse(value!),
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Equipment Hours'),
                keyboardType: TextInputType.number,
                onSaved: (value) => _equipmentHours = double.tryParse(value!),
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Severity'),
                onSaved: (value) => _severity = value,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Root Cause'),
                onSaved: (value) => _rootCause = value,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Corrective Action'),
                onSaved: (value) => _correctiveAction = value,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Assignee'),
                onSaved: (value) => _assignee = value,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Due Date'),
                subtitle: Text(
                    _dueDate == null ? 'Not set' : DateFormat.yMd().format(_dueDate!)),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dueDate ?? DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2101),
                  );
                  if (picked != null && picked != _dueDate) {
                    setState(() {
                      _dueDate = picked;
                    });
                  }
                },
              ),
              if (_latitude != null && _longitude != null)
                Text('Location: $_latitude, $_longitude'),
              const SizedBox(height: 16),
              const Text('Attachments', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _attachments.isNotEmpty
                  ? SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _attachments.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Stack(
                              children: [
                                Image.file(File(_attachments[index]), width: 84, height: 84, fit: BoxFit.cover),
                                Positioned(
                                  top: -14,
                                  right: -14,
                                  child: IconButton(
                                    icon: const Icon(Icons.close_rounded, size: 20, color: Colors.red,),
                                    onPressed: () {
                                      setState(() {
                                        _attachments.removeAt(index);
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    )
                  : const Text("No attachments yet."),
               const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: _addImageAttachment,
                    icon: const Icon(Icons.image),
                    label: const Text('Add Image'),
                  ),
                   const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: _addVideoAttachment,
                    icon: const Icon(Icons.videocam),
                    label: const Text('Add Video'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: _saveAsDraft,
                    child: const Text('Save as Draft'),
                  ),
                  ElevatedButton(
                    onPressed: _submit,
                    child: const Text('Submit'),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
