import 'package:flutter/material.dart';

import '../../core/models/app_role.dart';
import '../../core/models/domain_models.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/app_drawers.dart';
import '../../core/widgets/notifications_button.dart';
import '../applications/applications_module.dart';
import '../applications/volunteer_applications_page.dart';
import '../events/events_module.dart';
import '../participations/volunteer_participations_page.dart';
import '../profile/profile_module.dart';
import '../settings/organizer_settings_page.dart';

class ChatModule extends StatelessWidget {
  const ChatModule({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ChatListPage(state: state);
  }
}

class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final user = state.currentUser!;
        final List<ChatThreadItem> threads = state.threadsForCurrentUser();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Чаты'),
            automaticallyImplyLeading: false,
            leading: const DrawerMenuButton(),
            actions: [NotificationsButton(state: state)],
          ),
          drawer: user.role == AppRole.organizer
              ? OrganizerMenuDrawer(
                  state: state,
                  onHome: () => goMenuHome(context),
                  onEvents: () =>
                      openMenuPage(context, EventsModule(state: state)),
                  onApplications: () =>
                      openMenuPage(context, ApplicationsModule(state: state)),
                  onChats: () =>
                      openMenuPage(context, ChatModule(state: state)),
                  onProfile: () =>
                      openMenuPage(context, ProfileModule(state: state)),
                  onSettings: () => openMenuPage(
                    context,
                    OrganizerSettingsPage(state: state),
                  ),
                  onLogout: state.logout,
                )
              : VolunteerMenuDrawer(
                  state: state,
                  onHome: () => goMenuHome(context),
                  onApplications: () => openMenuPage(
                    context,
                    VolunteerApplicationsPage(state: state),
                  ),
                  onParticipations: () => openMenuPage(
                    context,
                    VolunteerParticipationsPage(state: state),
                  ),
                  onChats: () =>
                      openMenuPage(context, ChatModule(state: state)),
                  onProfile: () =>
                      openMenuPage(context, ProfileModule(state: state)),
                  onLogout: state.logout,
                ),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              if (threads.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Диалогов пока нет.'),
                  ),
                ),
              for (final thread in threads)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        _displayName(
                          user.role,
                          thread,
                        ).substring(0, 1).toUpperCase(),
                      ),
                    ),
                    title: Text(_displayName(user.role, thread)),
                    subtitle: Text(thread.eventTitle),
                    trailing: Text(_shortTime(thread.updatedAt)),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ChatDialogPage(state: state, thread: thread),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _displayName(AppRole role, ChatThreadItem thread) {
    return role == AppRole.organizer
        ? thread.volunteerName
        : thread.organizerName;
  }

  String _shortTime(DateTime dateTime) {
    final DateTime local = dateTime.toLocal();
    final String hour = local.hour.toString().padLeft(2, '0');
    final String minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class ChatDialogPage extends StatefulWidget {
  const ChatDialogPage({super.key, required this.state, required this.thread});

  final AppState state;
  final ChatThreadItem thread;

  @override
  State<ChatDialogPage> createState() => _ChatDialogPageState();
}

class _ChatDialogPageState extends State<ChatDialogPage> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final user = widget.state.currentUser!;
        final List<ChatMessageItem> messages = widget.state.messagesForThread(
          widget.thread.id,
        );
        final String title = user.role == AppRole.organizer
            ? widget.thread.volunteerName
            : widget.thread.organizerName;

        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            actions: [NotificationsButton(state: widget.state)],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(24),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  widget.thread.eventTitle,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final bool isMine = message.senderId == user.id;
                    return Align(
                      alignment: isMine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        constraints: const BoxConstraints(maxWidth: 280),
                        decoration: BoxDecoration(
                          color: isMine
                              ? const Color(0xFF2C9FD9)
                              : const Color(0xCC0A224D),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              message.text,
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _time(message.createdAt),
                              style: TextStyle(
                                fontSize: 11,
                                color: isMine
                                    ? const Color(0xFFE8F7FF)
                                    : const Color(0xBCE7F7FF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          minLines: 1,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            hintText: 'Введите сообщение',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () {
                          widget.state.sendMessageToThread(
                            threadId: widget.thread.id,
                            text: _messageController.text,
                            sentAt: DateTime.now().toLocal(),
                          );
                          _messageController.clear();
                        },
                        child: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _time(DateTime dateTime) {
    final DateTime local = dateTime.toLocal();
    final String hour = local.hour.toString().padLeft(2, '0');
    final String minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
