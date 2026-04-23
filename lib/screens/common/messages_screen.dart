import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../utils/constants.dart';
import '../../providers/firebase_message_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/user.dart';
import '../../models/message.dart';
import '../../services/mock_service.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _messageController = TextEditingController();
  late FirebaseMessageProvider _messageProvider;
  late UserProvider _userProvider;
  User? _currentUser;
  String? _selectedPartnerId;
  List<Message> _currentMessages = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _messageProvider = Provider.of<FirebaseMessageProvider>(context, listen: false);
      _userProvider = Provider.of<UserProvider>(context, listen: false);
      _currentUser = _userProvider.currentUser;

      if (_currentUser != null) {
        _messageProvider.loadConversations(userId: _currentUser!.uid);
        _messageProvider.loadMessagesBetweenUsers(_currentUser!.uid, _currentUser!.uid); // Load current messages
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<FirebaseMessageProvider, UserProvider>(
      builder: (context, messageProvider, userProvider, child) {
        _currentUser = userProvider.currentUser;
        final conversations = messageProvider.conversations;
        final currentMessages = messageProvider.currentMessages;

        // Update current messages if needed
        if (_selectedPartnerId != null && _currentMessages != currentMessages) {
          _currentMessages = currentMessages;
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Messages'),
            backgroundColor: AppColors.primaryGreen,
            foregroundColor: Colors.white,
          ),
          body: Row(
            children: [
              // Conversations List
              Expanded(
                flex: 1,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(color: AppColors.divider, width: 1),
                    ),
                  ),
                  child: conversations.isEmpty
                      ? const Center(child: Text('No conversations yet'))
                      : ListView.builder(
                          itemCount: conversations.length,
                          itemBuilder: (context, index) {
                            final conversation = conversations[index];
                            return _buildConversationItem(conversation);
                          },
                        ),
                ),
              ),

              // Chat View
              Expanded(
                flex: 2,
                child: _selectedPartnerId != null
                    ? _buildChatView(_currentMessages)
                    : _buildEmptyChatView(),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Map<String, dynamic>> _buildConversations(List<Message> messages) {
    final conversations = <String, Map<String, dynamic>>{};

    for (final message in messages) {
      final partnerId = message.senderId == _currentUser?.uid
          ? message.receiverId
          : message.senderId;

      if (!conversations.containsKey(partnerId)) {
        conversations[partnerId] = {
          'partnerId': partnerId,
          'lastMessage': message,
          'unreadCount': 0,
          'timestamp': message.timestamp,
        };
      } else {
        // Update with more recent message
        final existing = conversations[partnerId]!;
        if (message.timestamp.isAfter(existing['timestamp'])) {
          existing['lastMessage'] = message;
          existing['timestamp'] = message.timestamp;
        }
      }
    }

    // Sort by timestamp (most recent first)
    final sortedConversations = conversations.values.toList()
      ..sort((a, b) => b['timestamp'].compareTo(a['timestamp']));

    return sortedConversations;
  }

  Widget _buildConversationItem(Map<String, dynamic> conversation) {
    final partnerId = conversation['partnerId'] as String;
    final lastMessage = conversation['lastMessage'] as Message?;
    final unreadCount = conversation['unreadCount'] as int;

    // Get partner user details
    final partnerUser = _getUserById(partnerId);
    final partnerName = partnerUser?.name ?? partnerId;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedPartnerId = partnerId;
        });
        // Load messages between users
        _messageProvider.loadMessagesBetweenUsers(_currentUser!.uid, partnerId);
        // Mark messages as read
        _messageProvider.markMessagesAsRead(_currentUser!.uid, partnerId);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        color: _selectedPartnerId == partnerId
            ? AppColors.primaryGreen.withOpacity(0.1)
            : Colors.transparent,
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: _getRoleColor(partnerUser?.role ?? UserRole.ngo),
              backgroundImage: partnerUser?.profileImageUrl?.isNotEmpty == true
                  ? (partnerUser!.profileImageUrl!.startsWith('assets/')
                      ? AssetImage(partnerUser.profileImageUrl!)
                      : NetworkImage(partnerUser.profileImageUrl!))
                  : null,
              child: (partnerUser?.profileImageUrl?.isEmpty ?? true)
                  ? Text(
                      partnerName.isNotEmpty ? partnerName[0].toUpperCase() : '?',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          partnerName,
                          style: TextStyle(
                            fontWeight: unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
                            color: AppColors.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (partnerUser?.role != null)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getRoleColor(partnerUser!.role).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            partnerUser.role.toString().split('.').last.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              color: _getRoleColor(partnerUser.role),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lastMessage?.content ?? 'No messages yet',
                    style: TextStyle(
                      fontSize: 14,
                      color: unreadCount > 0
                          ? AppColors.primaryGreen
                          : AppColors.onSurface.withOpacity(0.7),
                      fontWeight: unreadCount > 0 ? FontWeight.w500 : FontWeight.normal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (unreadCount > 0)
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppColors.primaryGreen,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  User? _getUserById(String userId) {
    // Try to get from mock service first
    try {
      return MockService().getUserById(userId);
    } catch (e) {
      // Fallback to current user if it's the current user
      if (_currentUser?.uid == userId) {
        return _currentUser;
      }
      return null;
    }
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.restaurant:
        return Colors.green;
      case UserRole.ngo:
        return Colors.blue;
      case UserRole.admin:
        return Colors.purple;
      default:
        return AppColors.primaryGreen;
    }
  }

  Widget _buildEmptyChatView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 80,
            color: AppColors.primaryGreen.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Select a conversation to start messaging',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatView(List<Message> messages) {
    return Column(
      children: [
        // Chat Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.divider, width: 1),
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primaryGreen,
                child: Text(
                  _selectedPartnerId?.isNotEmpty == true
                      ? _selectedPartnerId![0].toUpperCase()
                      : '?',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _selectedPartnerId ?? 'Unknown User',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Messages List
        Expanded(
          child: messages.isEmpty
              ? const Center(child: Text('No messages yet'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    return _buildMessageBubble(message);
                  },
                ),
        ),

        // Message Input
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.divider, width: 1),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FloatingActionButton(
                onPressed: _sendMessage,
                mini: true,
                backgroundColor: AppColors.primaryGreen,
                child: const Icon(Icons.send, color: Colors.white),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBubble(Message message) {
    final isMe = message.senderId == _currentUser?.uid;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.6,
        ),
        decoration: BoxDecoration(
          color: isMe ? AppColors.primaryGreen : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(4),
            bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.content,
              style: TextStyle(
                color: isMe ? Colors.white : AppColors.onSurface,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('HH:mm').format(message.timestamp),
              style: TextStyle(
                color: isMe ? Colors.white.withOpacity(0.7) : AppColors.onSurface.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty ||
        _selectedPartnerId == null ||
        _currentUser == null) return;

    final messageContent = _messageController.text.trim();
    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: _currentUser!.uid,
      receiverId: _selectedPartnerId!,
      content: messageContent,
      timestamp: DateTime.now(),
      isRead: false,
    );

    // Clear the text field immediately for better UX
    _messageController.clear();

    // Send message using FirebaseMessageProvider
    final success = await _messageProvider.sendMessage(
      senderId: _currentUser!.uid,
      receiverId: _selectedPartnerId!,
      content: messageContent,
    );

    if (success) {
      // Show success feedback
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Message sent successfully'),
          duration: Duration(seconds: 1),
        ),
      );
    } else {
      // Show error feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to send message: ${_messageProvider.error ?? "Unknown error"}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}