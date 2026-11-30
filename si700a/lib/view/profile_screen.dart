import 'package:flutter/material.dart';

import '../config/app_theme.dart';

import '../bloc/overview_bloc.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.bloc, required this.onSignOut});

  final OverviewBloc bloc;
  final Future<void> Function()? onSignOut;

  @override
  Widget build(BuildContext context) {
    final profile = bloc.profile;
    final weight = profile?.weightKg;
    final height = profile?.heightM;
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppTheme.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // --- CARD 1: INFORMAÇÕES DO USUÁRIO ---
              Container(
                width: double.infinity,
                padding: AppTheme.cardPadding,
                decoration: AppTheme.card,
                child: Column(
                  children: [
                    // Avatar do Usuário
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: AppTheme.accent,
                          child: const Icon(
                            Icons.person,
                            size: 56,
                            color: Colors.white,
                          ),
                        ),
                        // Ícone de editar
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.grey,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.edit,
                            size: 16,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Text(
                      profile?.name ?? 'Nome do Usuário',
                      style: AppTheme.title,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile?.email ?? '',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // --- CARD 2: MÉTRICAS / ESTATÍSTICAS DO ATLETA ---
              Container(
                width: double.infinity,
                padding: AppTheme.cardPadding,
                decoration: AppTheme.card,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatItem(
                      title: 'PESO',
                      value: weight == null
                          ? '—'
                          : '${weight.toStringAsFixed(0)} kg',
                    ),
                    _StatItem(
                      title: 'ALTURA',
                      value: height == null
                          ? '—'
                          : '${height.toStringAsFixed(2)} m',
                    ),
                    StreamBuilder<void>(
                      stream: bloc.changes,
                      builder: (context, snapshot) => _StatItem(
                        title: 'TREINOS',
                        value: '${bloc.summary.total}',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // --- CARD 3: OPÇÕES E CONFIGURAÇÕES ---
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                elevation: 2,
                shadowColor: Colors.black26,
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.flag_outlined,
                        color: AppTheme.accent,
                      ),
                      title: const Text(
                        'Minhas Metas',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {},
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: const Icon(
                        Icons.notifications_none,
                        color: AppTheme.accent,
                      ),
                      title: const Text(
                        'Lembretes de Treino',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {},
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: const Icon(
                        Icons.military_tech_outlined,
                        color: AppTheme.accent,
                      ),
                      title: const Text(
                        'Conquistas',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {},
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: const Icon(Icons.logout, color: AppTheme.accent),
                      title: const Text(
                        'Sair da Conta',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.accent,
                        ),
                      ),
                      trailing: onSignOut == null
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                semanticsLabel: 'Encerrando sessão',
                              ),
                            )
                          : null,
                      onTap: onSignOut,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String value;

  const _StatItem({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
