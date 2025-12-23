import 'package:flutter/foundation.dart';

import 'incident_status.dart';

class Incident {
  final String? id;
  final String? title;
  final String? projectId;
  final String? siteId;
  final String? wbsId;
  final String? subcontractor;
  final String? type; // Error/Waste
  final String? description;
  final double? quantity;
  final double? timeLossHours;
  final double? equipmentHours;
  final String? severity;
  final String? rootCause;
  final String? correctiveAction;
  final String? assignee;
  final DateTime? dueDate;
  final DateTime? createdAt;
  final double? latitude;
  final double? longitude;
  final IncidentStatus status;
  final List<IncidentStatus> statusHistory;
  final List<String> attachments;
  final String? reporter;
  final double? cost;

  Incident({
    this.id,
    this.title,
    this.projectId,
    this.siteId,
    this.wbsId,
    this.subcontractor,
    this.type,
    this.description,
    this.quantity,
    this.timeLossHours,
    this.equipmentHours,
    this.severity,
    this.rootCause,
    this.correctiveAction,
    this.assignee,
    this.dueDate,
    this.createdAt,
    this.latitude,
    this.longitude,
    required this.status,
    required this.statusHistory,
    this.attachments = const [],
    this.reporter,
    this.cost,
  });
}
