import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/user_provider.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/search_field.dart';
import '../widgets/user_card.dart';
import 'user_detail_screen.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<UserProvider>().fetchUsers();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<UserProvider>().clearSearch();
    FocusScope.of(context).unfocus();
  }

  void _openUserDetails(UserModel user) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UserDetailScreen(user: user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          Consumer<UserProvider>(
            builder: (context, provider, _) {
              if (provider.status != UserStatus.loaded) {
                return const SizedBox.shrink();
              }

              final count = provider.filteredUsers.length;
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Chip(
                  visualDensity: VisualDensity.compact,
                  side: BorderSide.none,
                  backgroundColor: colorScheme.primaryContainer,
                  label: Text(
                    '$count ${count == 1 ? 'user' : 'users'}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: SearchField(
                    controller: _searchController,
                    onChanged: context.read<UserProvider>().updateSearchQuery,
                    onClear: _clearSearch,
                  ),
                ),
                Expanded(
                  child: Consumer<UserProvider>(
                    builder: (context, provider, _) {
                      switch (provider.status) {
                        case UserStatus.initial:
                        case UserStatus.loading:
                          return const LoadingWidget();
                        case UserStatus.error:
                          return AppErrorWidget(
                            message: provider.errorMessage ??
                                'Something went wrong. Please try again.',
                            onRetry: provider.retry,
                          );
                        case UserStatus.loaded:
                          final users = provider.filteredUsers;
                          if (users.isEmpty) {
                            return _EmptyState(
                              searchQuery: provider.searchQuery.trim(),
                              onClearSearch: _clearSearch,
                            );
                          }
                          return _ResponsiveUserList(
                            users: users,
                            onRefresh: provider.retry,
                            onUserTap: _openUserDetails,
                          );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResponsiveUserList extends StatelessWidget {
  const _ResponsiveUserList({
    required this.users,
    required this.onRefresh,
    required this.onUserTap,
  });

  final List<UserModel> users;
  final Future<void> Function() onRefresh;
  final ValueChanged<UserModel> onUserTap;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;

          if (width >= 680) {
            final crossAxisCount = width >= 1020 ? 3 : 2;
            final cardHeight = (112 * textScale).clamp(112.0, 180.0);

            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              physics: const AlwaysScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: cardHeight,
              ),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return UserCard(
                  user: user,
                  onTap: () => onUserTap(user),
                );
              },
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: users.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final user = users[index];
              return UserCard(
                user: user,
                onTap: () => onUserTap(user),
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.searchQuery,
    required this.onClearSearch,
  });

  final String searchQuery;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasQuery = searchQuery.isNotEmpty;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  hasQuery
                      ? Icons.person_search_rounded
                      : Icons.group_off_rounded,
                  size: 34,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                hasQuery ? 'No matching users' : 'No users found',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                hasQuery
                    ? 'We couldn\'t find any users matching "$searchQuery".'
                    : 'There are currently no users to display.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              if (hasQuery) ...[
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: onClearSearch,
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Clear search'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
