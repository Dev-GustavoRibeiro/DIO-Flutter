import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/network/back4app_client.dart';
import '../core/network/viacep_client.dart';
import '../modules/cep/controllers/cep_controller.dart';
import '../modules/cep/pages/cep_form_page.dart';
import '../modules/cep/pages/cep_page.dart';
import '../modules/cep/repositories/cep_repository.dart';
import '../modules/chat/controllers/chat_controller.dart';
import '../modules/chat/pages/chat_page.dart';
import '../modules/chat/pages/rooms_page.dart';
import '../modules/chat/pages/user_name_page.dart';
import '../modules/chat/repositories/chat_repository.dart';
import '../modules/contacts/controllers/contact_controller.dart';
import '../modules/contacts/pages/contact_details_page.dart';
import '../modules/contacts/pages/contact_form_page.dart';
import '../modules/contacts/pages/contacts_page.dart';
import '../modules/contacts/repositories/contact_repository.dart';
import '../modules/home/pages/home_page.dart';
import '../modules/tasks/controllers/task_controller.dart';
import '../modules/tasks/pages/task_form_page.dart';
import '../modules/tasks/pages/tasks_page.dart';
import '../modules/tasks/repositories/task_repository.dart';
import 'app_routes.dart';
import 'app_theme.dart';

class AppWidget extends StatelessWidget {
  const AppWidget({Key? key}) : super(key: key);

  @override
  Widget build(context) {
    return MultiProvider(
      providers: [
        // Network Clients
        Provider(create: (ctx) => Back4AppClient()),
        Provider(create: (ctx) => ViaCepClient()),

        // Repositories
        Provider(
          create: (ctx) => CepRepository(
            back4AppClient: ctx.read<Back4AppClient>(),
            viaCepClient: ctx.read<ViaCepClient>(),
          ),
        ),
        Provider(
          create: (ctx) => ContactRepository(
            back4AppClient: ctx.read<Back4AppClient>(),
          ),
        ),
        Provider(
          create: (ctx) => TaskRepository(
            back4AppClient: ctx.read<Back4AppClient>(),
          ),
        ),
        Provider(
          create: (ctx) => ChatRepository(),
        ),

        // Controllers (State management)
        ChangeNotifierProvider(
          create: (ctx) => CepController(
            cepRepository: ctx.read<CepRepository>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => ContactController(
            contactRepository: ctx.read<ContactRepository>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => TaskController(
            taskRepository: ctx.read<TaskRepository>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => ChatController(
            chatRepository: ctx.read<ChatRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'DIO Flutter Labs',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.home,
        routes: {
          AppRoutes.home: (ctx) => const HomePage(),
          
          // CEP
          AppRoutes.cep: (ctx) => const CepPage(),
          AppRoutes.cepForm: (ctx) => const CepFormPage(),
          
          // Contacts
          AppRoutes.contacts: (ctx) => const ContactsPage(),
          AppRoutes.contactForm: (ctx) => const ContactFormPage(),
          AppRoutes.contactDetails: (ctx) => const ContactDetailsPage(),
          
          // Tasks
          AppRoutes.tasks: (ctx) => const TasksPage(),
          AppRoutes.taskForm: (ctx) => const TaskFormPage(),
          
          // Chat
          AppRoutes.chatUserName: (ctx) => const UserNamePage(),
          AppRoutes.chatRooms: (ctx) => const RoomsPage(),
          AppRoutes.chatRoom: (ctx) => const ChatPage(),
        },
      ),
    );
  }
}
