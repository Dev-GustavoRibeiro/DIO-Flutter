import 'package:flutter/material.dart';
import '../../../app/app_routes.dart';
import '../widgets/challenge_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'DIO Flutter Labs',
      applicationVersion: '1.0.0',
      applicationIcon: Icon(
        Icons.rocket_launch_rounded,
        color: Theme.of(context).colorScheme.primary,
        size: 40,
      ),
      children: [
        const SizedBox(height: 12),
        const Text(
          'Este aplicativo reúne quatro desafios práticos de Flutter e Dart desenvolvidos durante as trilhas da DIO (Digital Innovation One) em um portfólio único, profissional e modular.',
          style: TextStyle(fontSize: 14, height: 1.3),
        ),
        const SizedBox(height: 8),
        const Text(
          'Desenvolvido com: Flutter, Dio Client, Back4App API, Provider State Management, e Firebase Firestore.',
          style: TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  @override
  Widget build(context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('DIO Flutter Labs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => _showAboutDialog(context),
            tooltip: 'Sobre o Projeto',
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Beautiful Premium Hero Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [theme.colorScheme.primary, theme.colorScheme.primary.withOpacity(0.75)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.primary.withOpacity(0.3),
                      blurRadius: 16,
                      spreadRadius: 2,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.folder_shared_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Meu Portfólio de Desafios',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Explore a integração de APIs externas, banco de dados Back4App, controle reativo com Provider e sincronização real-time via Firebase.',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              // Section Title
              Text(
                'Desafios Implementados',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 16),
              // Cards list
              ChallengeCard(
                title: 'Consulta de CEP',
                description: 'Consulta no ViaCEP, verificação de duplicidade e CRUD completo no Back4App.',
                icon: Icons.map_rounded,
                iconBackgroundColor: Colors.teal.withOpacity(0.1),
                iconColor: Colors.teal,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.cep),
              ),
              const SizedBox(height: 14),
              ChallengeCard(
                title: 'Agenda de Contatos',
                description: 'Cadastro de contatos com foto de perfil e salvamento do path da imagem no Back4App.',
                icon: Icons.contact_phone_rounded,
                iconBackgroundColor: Colors.orange.withOpacity(0.1),
                iconColor: Colors.orange,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.contacts),
              ),
              const SizedBox(height: 14),
              ChallengeCard(
                title: 'Lista de Tarefas',
                description: 'To-do reativo com gerenciamento de estado via Provider e persistência no Back4App.',
                icon: Icons.task_alt_rounded,
                iconBackgroundColor: Colors.pink.withOpacity(0.1),
                iconColor: Colors.pink,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.tasks),
              ),
              const SizedBox(height: 14),
              ChallengeCard(
                title: 'Chat por Salas',
                description: 'Comunicação em tempo real separada por salas utilizando Firebase Cloud Firestore.',
                icon: Icons.forum_rounded,
                iconBackgroundColor: Colors.blue.withOpacity(0.1),
                iconColor: Colors.blue,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.chatUserName),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
