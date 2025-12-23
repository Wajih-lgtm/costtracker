enum IncidentStatus {
  draft,
  submitted,
  pmApproved,
  pmRejected,
  financePending,
  financeApproved,
  inCorrection,
  closed,
}

class IncidentStatusManager {
  static bool isValidTransition(IncidentStatus from, IncidentStatus to) {
    switch (from) {
      case IncidentStatus.draft:
        return to == IncidentStatus.submitted;
      case IncidentStatus.submitted:
        return to == IncidentStatus.pmApproved || to == IncidentStatus.pmRejected;
      case IncidentStatus.pmApproved:
        return to == IncidentStatus.financePending;
      case IncidentStatus.pmRejected:
        return to == IncidentStatus.inCorrection;
      case IncidentStatus.financePending:
        return to == IncidentStatus.financeApproved;
      case IncidentStatus.financeApproved:
        return to == IncidentStatus.closed;
      case IncidentStatus.inCorrection:
        return to == IncidentStatus.submitted;
      case IncidentStatus.closed:
        return false; // No transitions from closed
    }
  }
}
