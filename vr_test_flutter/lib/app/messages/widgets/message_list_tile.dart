import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../../shared/app_colors.dart';

final class AppListTile extends StatelessWidget {
  final MessageModel message;

  const AppListTile({super.key, required this.message});

  Color _getStatusColor(String status) {
    switch (status) {
      case 'AGUARDANDO_PROCESSAMENTO':
        return AppColors.statusAwaiting;
      case 'PROCESSADO_SUCESSO':
        return AppColors.statusSuccess;
      case 'FALHA_PROCESSAMENTO':
        return AppColors.statusError;
      default:
        return AppColors.statusAwaiting;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(bottom: BorderSide(color: AppColors.primary, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message.uuid,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message.message,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getStatusColor(message.status).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _getStatusColor(message.status).withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Text(
              message.status,
              style: TextStyle(
                fontSize: 12,
                color: _getStatusColor(message.status),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
