import 'package:flutter/material.dart';

class CommentTile extends StatelessWidget {
  final dynamic comment;
  final int depth;

  const CommentTile({
    super.key,
    required this.comment,
    this.depth = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        left: depth * 12,
        bottom: 12,
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            comment.by ?? "anonymous",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(comment.text ?? ""),
        ],
      ),
    );
  }
}
