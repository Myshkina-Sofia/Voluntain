import '../models/app_role.dart';
import 'capability.dart';

class PermissionMatrix {
  static final Map<AppRole, Set<Capability>> _rules = {
    AppRole.volunteer: {
      Capability.register,
      Capability.editProfile,
      Capability.searchEvents,
      Capability.submitApplications,
      Capability.eventChat,
      Capability.participateAndGetHours,
      Capability.leaveReviews,
    },
    AppRole.organizer: {
      Capability.register,
      Capability.editProfile,
      Capability.searchEvents,
      Capability.createOrganization,
      Capability.createProjectsAndEvents,
      Capability.reviewApplications,
      Capability.communicateWithVolunteers,
      Capability.confirmParticipationAndHours,
      Capability.viewOwnAnalytics,
      Capability.eventChat,
      Capability.manageOrganizationMembers,
    },
    AppRole.admin: {
      Capability.searchEvents,
      Capability.blockUsersGlobally,
      Capability.moderateEventsAndReviews,
      Capability.verifyOrganizations,
      Capability.manageDirectories,
      Capability.viewAudit,
    },
  };

  static bool can(AppRole role, Capability capability) {
    return _rules[role]?.contains(capability) ?? false;
  }

  static Set<Capability> allFor(AppRole role) {
    return _rules[role] ?? <Capability>{};
  }
}
