import 'package:flutter/material.dart'; // This import seems correct.
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/models/message.dart'; // Corrected import path.
import 'package:myapp/models/user.dart' as AppUser; // Added import for User model with alias to avoid ambiguity
class ChatScreen extends StatefulWidget {
  final String bookingId;

  const ChatScreen({Key? key, required this.bookingId}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final SupabaseClient _supabaseClient = Supabase.instance.client;
  late final RealtimeChannel _messagesChannel;
  
  List<Message> _messages = [];
  late final AppUser.User? _currentUser; // Added field for current user, using alias

  @override
  void initState() {
    super.initState();
 _fetchCurrentUser().then((_) => _fetchMessages()); // Fetch user first, then messages
    _subscribeToMessages();
  }
 
  Future<void> _fetchMessages() async {
    try {
 _currentUser = _supabaseClient.auth.currentUser != null ? User.fromJson(_supabaseClient.auth.currentUser!.toJson()) : null; // Fetch current user

      final List<dynamic> response = await _supabaseClient
 .from('messages')
        .select('*')
        .eq('booking_id', widget.bookingId)
        .order('timestamp', ascending: true);

      setState(() {
        _messages = response.map((json) => Message.fromJson(json)).toList();
      });
    } catch (e) {
      // Handle error fetching messages
      print('Error fetching messages: $e');
    }
  }

  Future<void> _fetchCurrentUser() async {
 try {
 final currentUser = _supabaseClient.auth.currentUser;
      if (currentUser != null) {
 setState(() {
 _currentUser = AppUser.User.fromJson(currentUser.toJson()); // Fetch current user, using alias
 });
      }
    } catch (e) {
 print('Error fetching current user: $e');
    }
  }

  void _subscribeToMessages() {
    _messagesChannel = _supabaseClient.channel('public:messages');
    _messagesChannel.on(
 RealtimeListenTypes.postgresChanges, // Corrected enum usage
      ChannelFilter(event: 'INSERT', schema: 'public', table: 'messages', filter: 'booking_id=eq.${widget.bookingId}'),
      (payload, [ref]) {
        setState(() {
          if (payload['new'] != null) {
            _messages.add(Message.fromJson(payload['new'] as Map<String, dynamic>));
          }
        });
      },
      onError: (e) => print('Realtime error: $e'), // Add error handling for realtime
    ).subscribe();
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    await _supabaseClient.from('messages').insert({
 'booking_id': widget.bookingId,
 'sender_id': _currentUser!.id, // Use current user's ID
 'text': _messageController.text.trim(),
    });
    _messageController.clear();
  }

  @override

  Widget build(BuildContext context) {
 if (_currentUser == null) return const Center(child: CircularProgressIndicator()); // Show loading if user not fetched
    // You might want to fetch the provider's name to display here
    // This would require fetching the booking and then the provider user
    return Scaffold(
      appBar: AppBar(
        title: const Text('Provider Chat'), // Replace with actual provider name
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index]; // Use message variable
                return Align(
                  alignment: message.senderId == _currentUser!.id ? Alignment.centerRight : Alignment.centerLeft, // Compare with current user's ID
                  child: Container(
                    padding: const EdgeInsets.all(12.0),
                    margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                    decoration: BoxDecoration(
                      color: message.senderId == _currentUser!.id ? Theme.of(context).primaryColor : Colors.blueGrey[100], // Compare with current user's ID
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(message.text, style: TextStyle(color: message.senderId == _currentUser!.id ? Colors.white : Colors.black)), // Use message text
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Enter your message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                FloatingActionButton(
                  onPressed: _sendMessage,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messagesChannel.unsubscribe();
    _messageController.dispose();
    super.dispose();
  }
}