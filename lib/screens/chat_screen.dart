import 'package:flutter/material.dart';

import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;

import 'package:hive_flutter/hive_flutter.dart';

import 'package:quadtalk/models/chat_message.dart';

import 'package:quadtalk/models/persona.dart'; // Import personas

import 'package:quadtalk/providers/chat_provider.dart';

import 'package:quadtalk/widgets/input_bar.dart';

import 'package:quadtalk/widgets/message_bubble.dart';

import 'package:quadtalk/services/export_service.dart';

import 'package:provider/provider.dart';

import 'package:go_router/go_router.dart';



class ChatScreen extends StatefulWidget {

  final String conversationId;



  const ChatScreen({super.key, required this.conversationId});



  @override

  State<ChatScreen> createState() => _ChatScreenState();

}



class _ChatScreenState extends State<ChatScreen> {

  late final ChatProvider _chatProvider;

  String? _selectedPersonaName;
  String? _currentConversationId; // Track current conversation ID



  @override

  void initState() {

    super.initState();

    _chatProvider = ChatProvider();

    // Check if a persona is already selected for this conversation

    _loadPersona();

  }



  void _loadPersona() {
    // Start with the base conversation ID
    _currentConversationId = widget.conversationId;
    
    final conversationBox = Hive.box('conversations');
    final conversation = conversationBox.get(_currentConversationId);
    
    if (conversation != null && conversation['persona'] != null) {
      setState(() {
        _selectedPersonaName = conversation['persona'];
      });
    }
  }



  void _savePersonaToConversation(String personaName, String conversationId) {
    final conversationBox = Hive.box('conversations');
    conversationBox.put(conversationId, {
      'id': conversationId,
      'persona': personaName,
      'lastMessage': '',
      'timestamp': DateTime.now(),
    });
  }



  void _selectPersona(Persona persona) {
    // Create a unique conversation ID for this persona
    final newConversationId = '${widget.conversationId}_${persona.name.toLowerCase().replaceAll(' ', '_')}';
    
    _savePersonaToConversation(persona.name, newConversationId);
    
    setState(() {
      _selectedPersonaName = persona.name;
      _currentConversationId = newConversationId;
    });
  }



  Future<void> _exportChat(bool asJson) async {

    try {

      if (kIsWeb) {

        ScaffoldMessenger.of(context).showSnackBar(

          const SnackBar(

            content: Text('Export not available on web platform'),

            backgroundColor: Colors.orange,

          ),

        );

        return;

      }



      String filePath;
      if (asJson) {
        filePath = await ExportService.exportConversationAsJson(_currentConversationId ?? widget.conversationId);
      } else {
        filePath = await ExportService.exportConversation(_currentConversationId ?? widget.conversationId);
      }



      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(

          SnackBar(

            content: Text('Chat exported to: $filePath'),

            backgroundColor: Colors.green,

            action: SnackBarAction(

              label: 'OK',

              onPressed: () {},

            ),

          ),

        );

      }

    } catch (e) {

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(

          SnackBar(

            content: Text('Export failed: $e'),

            backgroundColor: Colors.red,

          ),

        );

      }

    }

  }



  @override

  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    final chatProvider = Provider.of<ChatProvider>(context);



    return Scaffold(

      appBar: AppBar(

        title: Text(_selectedPersonaName ?? 'Select a Persona'),

        elevation: 0,

        backgroundColor: theme.colorScheme.surface,

        leading: _selectedPersonaName != null 
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                setState(() {
                  _selectedPersonaName = null;
                  _currentConversationId = widget.conversationId; // Reset to base conversation ID
                });
              },
              tooltip: 'Back to Persona Selection',
            )

          : IconButton(

              icon: const Icon(Icons.arrow_back),

              onPressed: () {

                context.go('/dashboard');

              },

              tooltip: 'Back to Dashboard',

            ),

        actions: _selectedPersonaName != null ? [

          PopupMenuButton<String>(

            icon: const Icon(Icons.more_vert),

            onSelected: (value) async {

              if (value == 'export_txt') {

                await _exportChat(false);

              } else if (value == 'export_json') {

                await _exportChat(true);

              }

            },

            itemBuilder: (context) => [

              const PopupMenuItem(

                value: 'export_txt',

                child: Row(

                  children: [

                    Icon(Icons.description),

                    SizedBox(width: 8),

                    Text('Export as TXT'),

                  ],

                ),

              ),

              const PopupMenuItem(

                value: 'export_json',

                child: Row(

                  children: [

                    Icon(Icons.code),

                    SizedBox(width: 8),

                    Text('Export as JSON'),

                  ],

                ),

              ),

            ],

          ),

        ] : null,

      ),

      body: _selectedPersonaName == null

          ? _buildPersonaSelection()

          : _buildChatView(chatProvider),

    );

  }



  Widget _buildPersonaSelection() {

    return Container(

      decoration: BoxDecoration(

        gradient: LinearGradient(

          begin: Alignment.topCenter,

          end: Alignment.bottomCenter,

          colors: [

            Theme.of(context).colorScheme.surface,

            Theme.of(context).colorScheme.surface.withAlpha(230),

          ],

        ),

      ),

      child: SingleChildScrollView(

        padding: const EdgeInsets.all(24.0),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // Header

            Center(

              child: Column(

                children: [

                  Container(

                    width: 80,

                    height: 80,

                    decoration: BoxDecoration(

                      shape: BoxShape.circle,

                      gradient: LinearGradient(

                        colors: [

                          Theme.of(context).colorScheme.primary,

                          Theme.of(context).colorScheme.secondary,

                        ],

                      ),

                      boxShadow: [

                        BoxShadow(

                          color: Theme.of(context).colorScheme.primary.withAlpha(77),

                          blurRadius: 20,

                          spreadRadius: 2,

                        ),

                      ],

                    ),

                    child: const Icon(

                      Icons.person_search,

                      size: 40,

                      color: Colors.white,

                    ),

                  ),

                  const SizedBox(height: 24),

                  Text(

                    'Choose Your AI Persona',

                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(

                      fontWeight: FontWeight.bold,

                      color: Theme.of(context).colorScheme.primary,

                    ),

                    textAlign: TextAlign.center,

                  ),

                  const SizedBox(height: 12),

                  Text(

                    'Select a specialized AI assistant for your conversation',

                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(

                      color: Theme.of(context).colorScheme.onSurface.withAlpha(180),

                    ),

                    textAlign: TextAlign.center,

                  ),

                ],

              ),

            ),

            

            const SizedBox(height: 32),

            

            // Persona Grid

            LayoutBuilder(

              builder: (context, constraints) {

                // Responsive grid: optimized for web and mobile

                int crossAxisCount = 1;

                double childAspectRatio = 0.85;

                double crossAxisSpacing = 16;

                double mainAxisSpacing = 16;

                

                if (constraints.maxWidth > 800) {

                  crossAxisCount = 2;

                  childAspectRatio = 0.9;

                  crossAxisSpacing = 20;

                  mainAxisSpacing = 20;

                }

                if (constraints.maxWidth > 1200) {

                  crossAxisCount = 3;

                  childAspectRatio = 0.95;

                  crossAxisSpacing = 24;

                  mainAxisSpacing = 24;

                }

                

                return GridView.builder(

                  shrinkWrap: true,

                  physics: const NeverScrollableScrollPhysics(),

                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(

                    crossAxisCount: crossAxisCount,

                    childAspectRatio: childAspectRatio,

                    crossAxisSpacing: crossAxisSpacing,

                    mainAxisSpacing: mainAxisSpacing,

                  ),

                  itemCount: personas.length,

                  itemBuilder: (context, index) {

                    final persona = personas[index];

                    return _buildPersonaCard(context, persona);

                  },

                );

              },

            ),

          ],

        ),

      ),

    );

  }



  Widget _buildPersonaCard(BuildContext context, Persona persona) {

    // Platform-aware sizing for better cross-platform experience

    final isDesktop = !kIsWeb && 

        (defaultTargetPlatform == TargetPlatform.windows || 

         defaultTargetPlatform == TargetPlatform.macOS || 

         defaultTargetPlatform == TargetPlatform.linux);

    

    return Card(

      elevation: isDesktop ? 6 : 4,

      margin: EdgeInsets.all(isDesktop ? 8 : 4),

      child: AnimatedContainer(

        duration: const Duration(milliseconds: 300),

        curve: Curves.easeInOut,

        child: Material(

          color: Colors.transparent,

          child: InkWell(

            borderRadius: BorderRadius.circular(isDesktop ? 20 : 24),

            onTap: () {

              _selectPersona(persona);

              // Force rebuild to show chat view after persona selection

              setState(() {});

            },

            child: Container(

              height: isDesktop ? 140 : 160,

              decoration: BoxDecoration(

                borderRadius: BorderRadius.circular(isDesktop ? 20 : 24),

                gradient: LinearGradient(

                  colors: [

                    persona.primaryColor.withAlpha(200),

                    persona.secondaryColor.withAlpha(220),

                  ],

                  begin: Alignment.topLeft,

                  end: Alignment.bottomRight,

                ),

                boxShadow: [

                  BoxShadow(

                    color: persona.primaryColor.withAlpha(51),

                    blurRadius: isDesktop ? 25 : 20,

                    offset: Offset(0, isDesktop ? 12 : 10),

                  ),

                ],

                border: Border.all(

                  color: persona.primaryColor.withAlpha(100),

                  width: isDesktop ? 1.5 : 1,

                ),

              ),

            child: Padding(

              padding: const EdgeInsets.all(20.0),

              child: Column(

                mainAxisAlignment: MainAxisAlignment.center,

                children: [

                  // Persona Icon with Animation

                  Hero(

                    tag: 'persona-${persona.name}',

                    child: Container(

                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(

                        shape: BoxShape.circle,

                        color: persona.primaryColor.withAlpha(50),

                        boxShadow: [

                          BoxShadow(

                            color: persona.primaryColor.withAlpha(77),

                            blurRadius: 15,

                            spreadRadius: 2,

                          ),

                        ],

                      ),

                      child: Icon(

                        persona.icon,

                        size: 36,

                        color: persona.primaryColor,

                      ),

                    ),

                  ),

                  

                  const SizedBox(height: 16),

                  

                  // Persona Name

                  Text(

                    persona.name,

                    textAlign: TextAlign.center,

                    style: TextStyle(

                      color: Colors.white,

                      fontSize: isDesktop ? 18 : 16,

                      fontWeight: FontWeight.bold,

                    ),

                  ),

                  

                  const SizedBox(height: 8),

                  

                  // Persona Role

                  Text(

                    persona.role,

                    textAlign: TextAlign.center,

                    style: TextStyle(

                      color: Colors.white70,

                      fontSize: isDesktop ? 16 : 14,

                    ),

                  ),

                  

                  SizedBox(height: isDesktop ? 12 : 8),

                  

                  // Domain Badge

                  Container(

                    padding: EdgeInsets.symmetric(

                      horizontal: isDesktop ? 16 : 12, 

                      vertical: isDesktop ? 6 : 4

                    ),

                    decoration: BoxDecoration(

                      borderRadius: BorderRadius.circular(isDesktop ? 14 : 12),

                      color: Colors.white.withAlpha(30),

                    ),

                    child: Text(

                      persona.domain,

                      textAlign: TextAlign.center,

                      style: TextStyle(

                        color: Colors.white,

                        fontSize: isDesktop ? 14 : 12,

                        fontWeight: FontWeight.w500,

                      ),

                    ),

                  ),

                  ],

                ),

              ),

            ),

          ),

        ),

      ),

    );

  }



  Widget _buildChatView(ChatProvider chatProvider) {

    final theme = Theme.of(context);

    return Container(

      decoration: BoxDecoration(

        gradient: LinearGradient(

          colors: [

            theme.colorScheme.surface,

            theme.colorScheme.surface.withAlpha(230),

          ],

          begin: Alignment.topCenter,

          end: Alignment.bottomCenter,

        ),

      ),

      child: Column(

        children: [

          Expanded(

            child: ValueListenableBuilder<Box>(

              valueListenable: Hive.box('messages').listenable(),

              builder: (context, box, _) {

                final messages = box.values
                    .where(
                        (msg) => msg['conversationId'] == (_currentConversationId ?? widget.conversationId))
                    .toList();



                return ListView.builder(

                  padding: const EdgeInsets.symmetric(

                      horizontal: 16.0, vertical: 8.0),

                  itemCount: messages.length,

                  itemBuilder: (context, index) {

                    final message = ChatMessage.fromMap(

                        Map<String, dynamic>.from(messages[index]));

                    return MessageBubble(

                      message: message.text,

                      isMe: message.isUserMessage,

                    );

                  },

                );

              },

            ),

          ),

          if (chatProvider.isLoading)

            Padding(

              padding: EdgeInsets.all(8.0),

              child: Column(

                mainAxisSize: MainAxisSize.min,

                children: [

                  CircularProgressIndicator(),

                  SizedBox(height: 8),

                  Text(

                    'AI is thinking...',

                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(

                      color: Theme.of(context).colorScheme.onSurface.withAlpha(150),

                      fontStyle: FontStyle.italic,

                    ),

                  ),

                ],

              ),

            ),

          InputBar(

            onSendMessage: (message) {
              if (_selectedPersonaName != null) {
                chatProvider.sendMessage(
                    message, _currentConversationId ?? widget.conversationId, _selectedPersonaName!);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please select a persona first'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },

          ),

        ],

      ),

    );

  }

}

