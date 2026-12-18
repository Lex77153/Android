import 'package:flutter/material.dart';

import '../models/report.dart';
import 'formatters.dart';
import 'report_card.dart';
import 'report_photo.dart';

// Большая карточка для карусели «Недавно исправлено».
// Без Hero: в ленте ниже уже есть то же обращение с таким же тегом.
class FeaturedCard extends StatelessWidget {
  final Report report;

  const FeaturedCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: GestureDetector(
        onTap: () => openReportDetails(context, report),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ReportPhoto(report: report, borderRadius: 24, hero: false),
            // Затемнение снизу, чтобы белый текст читался на любом фото.
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xB3000000)],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '✓ Исправлено за ${report.daysToFix} дн.',
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    report.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${report.address} · ${formatDate(report.fixedAt ?? report.createdAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
