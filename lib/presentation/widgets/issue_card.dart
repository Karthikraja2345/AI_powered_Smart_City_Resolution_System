import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/issue.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/helpers.dart';

class IssueCard extends StatelessWidget {
  final Issue issue;

  const IssueCard({Key? key, required this.issue}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => IssueDetailScreen(issueId: issue.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppIcons.getCategoryColor(issue.category)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      AppIcons.getCategoryIcon(issue.category),
                      color: AppIcons.getCategoryColor(issue.category),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          issue.title,
                          style: AppTextStyles.headline3,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          StringUtils.formatCategoryName(issue.category),
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  _buildStatusChip(issue.status),
                ],
              ),
              const SizedBox(height: 12),

              // Description
              Text(
                issue.description,
                style: AppTextStyles.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              // Footer
              Row(
                children: [
                  Icon(
                    AppIcons.getUrgencyIcon(issue.urgency),
                    size: 16,
                    color: AppIcons.getUrgencyColor(issue.urgency),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    StringUtils.capitalize(issue.urgency),
                    style: AppTextStyles.caption.copyWith(
                      color: AppIcons.getUrgencyColor(issue.urgency),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.location_on_outlined, size: 16),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      issue.address,
                      style: AppTextStyles.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    DateFormatter.formatRelativeTime(issue.createdAt),
                    style: AppTextStyles.caption,
                  ),
                ],
              ),

              // Upvotes
              if (issue.upvotes > 0) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.thumb_up_outlined, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${issue.upvotes} ${issue.upvotes == 1 ? "upvote" : "upvotes"}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'submitted':
        color = AppColors.info;
        break;
      case 'in_progress':
        color = AppColors.warning;
        break;
      case 'resolved':
        color = AppColors.success;
        break;
      case 'rejected':
        color = AppColors.error;
        break;
      default:
        color = AppColors.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        StringUtils.capitalize(status.replaceAll('_', ' ')),
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class IssueDetailScreen extends ConsumerWidget {
  final String issueId;

  const IssueDetailScreen({Key? key, required this.issueId}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Issue Details'),
      ),
      body: Center(
        child: Text('Issue Detail: $issueId'),
      ),
    );
  }
}
