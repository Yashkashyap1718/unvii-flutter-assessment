import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../widgets/user_card.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({
    super.key,
    required this.user,
  });

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final avatarColor = avatarColorForUser(user.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Details'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ProfileHeaderCard(
                    user: user,
                    avatarColor: avatarColor,
                  ),
                  const SizedBox(height: 16),
                  _DetailSectionCard(
                    title: 'Contact Information',
                    icon: Icons.contact_mail_outlined,
                    children: [
                      _DetailRow(
                        icon: Icons.person_outline_rounded,
                        label: 'Full Name',
                        value: user.name,
                      ),
                      _DetailRow(
                        icon: Icons.alternate_email_rounded,
                        label: 'Username',
                        value: '@${user.username}',
                      ),
                      _DetailRow(
                        icon: Icons.email_outlined,
                        label: 'Email',
                        value: user.email,
                      ),
                      _DetailRow(
                        icon: Icons.phone_outlined,
                        label: 'Phone',
                        value: user.phone,
                      ),
                      _DetailRow(
                        icon: Icons.language_rounded,
                        label: 'Website',
                        value: user.website,
                        showDivider: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _DetailSectionCard(
                    title: 'Address',
                    icon: Icons.location_on_outlined,
                    children: [
                      _DetailRow(
                        icon: Icons.signpost_outlined,
                        label: 'Street',
                        value: user.address.street,
                      ),
                      _DetailRow(
                        icon: Icons.apartment_outlined,
                        label: 'Suite',
                        value: user.address.suite,
                      ),
                      _DetailRow(
                        icon: Icons.location_city_outlined,
                        label: 'City',
                        value: user.address.city,
                      ),
                      _DetailRow(
                        icon: Icons.markunread_mailbox_outlined,
                        label: 'Zipcode',
                        value: user.address.zipcode,
                        showDivider: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _DetailSectionCard(
                    title: 'Company',
                    icon: Icons.business_outlined,
                    children: [
                      _DetailRow(
                        icon: Icons.apartment_rounded,
                        label: 'Company Name',
                        value: user.company.name,
                        showDivider: user.company.catchPhrase.isNotEmpty ||
                            user.company.bs.isNotEmpty,
                      ),
                      if (user.company.catchPhrase.isNotEmpty)
                        _DetailRow(
                          icon: Icons.format_quote_rounded,
                          label: 'Catchphrase',
                          value: user.company.catchPhrase,
                          showDivider: user.company.bs.isNotEmpty,
                        ),
                      if (user.company.bs.isNotEmpty)
                        _DetailRow(
                          icon: Icons.work_outline_rounded,
                          label: 'Focus',
                          value: user.company.bs,
                          showDivider: false,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.user,
    required this.avatarColor,
  });

  final UserModel user;
  final Color avatarColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              avatarColor.withValues(alpha: 0.14),
              colorScheme.surface,
            ],
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          children: [
            Hero(
              tag: 'user-avatar-${user.id}',
              child: Material(
                color: Colors.transparent,
                child: CircleAvatar(
                  radius: 42,
                  backgroundColor: avatarColor.withValues(alpha: 0.18),
                  foregroundColor: avatarColor,
                  child: Text(
                    user.initials,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: avatarColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user.name,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: avatarColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '@${user.username}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: avatarColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.business_outlined,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    user.company.name,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailSectionCard extends StatelessWidget {
  const _DetailSectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.7,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    SelectableText(
                      value,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 48,
            color: colorScheme.outlineVariant.withValues(alpha: 0.6),
          ),
      ],
    );
  }
}
