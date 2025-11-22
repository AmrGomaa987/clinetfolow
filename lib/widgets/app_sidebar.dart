import 'package:flutter/material.dart';
import 'package:clientflow/theme.dart';

class AppSidebar extends StatelessWidget {
  final String currentRoute;
  final Function(String) onNavigate;

  const AppSidebar({
    super.key,
    required this.currentRoute,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        border: Border(
          right: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.royalBlue,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.business_center, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  'ClientFlow',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              children: [
                SidebarItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Dashboard',
                  isActive: currentRoute == 'dashboard',
                  onTap: () => onNavigate('dashboard'),
                ),
                const SizedBox(height: 4),
                SidebarItem(
                  icon: Icons.people_outline,
                  label: 'Customers',
                  isActive: currentRoute == 'customers',
                  onTap: () => onNavigate('customers'),
                ),
                const SizedBox(height: 4),
                SidebarItem(
                  icon: Icons.apartment_outlined,
                  label: 'Companies',
                  isActive: currentRoute == 'companies',
                  onTap: () => onNavigate('companies'),
                ),
                const SizedBox(height: 4),
                SidebarItem(
                  icon: Icons.group_outlined,
                  label: 'Users',
                  isActive: currentRoute == 'users',
                  onTap: () => onNavigate('users'),
                ),
                const SizedBox(height: 4),
                SidebarItem(
                  icon: Icons.receipt_long_outlined,
                  label: 'Transactions',
                  isActive: currentRoute == 'transactions',
                  onTap: () => onNavigate('transactions'),
                ),
                const SizedBox(height: 4),
                SidebarItem(
                  icon: Icons.description_outlined,
                  label: 'Invoices',
                  isActive: currentRoute == 'invoices',
                  onTap: () => onNavigate('invoices'),
                ),
                const SizedBox(height: 4),
                SidebarItem(
                  icon: Icons.account_balance_outlined,
                  label: 'Bank Accounts',
                  isActive: currentRoute == 'accounts',
                  onTap: () => onNavigate('accounts'),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Text(
                    'SETTINGS',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                SidebarItem(
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  isActive: currentRoute == 'settings',
                  onTap: () => onNavigate('settings'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const SidebarItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.royalBlue.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: isActive
                ? Border.all(color: AppColors.royalBlue.withValues(alpha: 0.3), width: 1)
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isActive
                    ? AppColors.royalBlue
                    : (isDark ? AppColors.darkText : AppColors.lightText),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isActive
                      ? AppColors.royalBlue
                      : (isDark ? AppColors.darkText : AppColors.lightText),
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
