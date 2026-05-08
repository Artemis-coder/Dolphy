import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/airport_step.dart';

class VerticalStepperWidget extends StatelessWidget {
  final List<AirportStep> steps;
  final Function(String) onStepCompleted;

  const VerticalStepperWidget({
    super.key,
    required this.steps,
    required this.onStepCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      itemCount: steps.length,
      itemBuilder: (context, index) {
        final step = steps[index];
        final isLast = index == steps.length - 1;
        final isActive = !step.isCompleted && (index == 0 || steps[index - 1].isCompleted);
        final isPending = !step.isCompleted && !isActive;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Column for Time and Indicator
              SizedBox(
                width: 60,
                child: Column(
                  children: [
                    if (step.estimatedTime != null)
                      Text(
                        DateFormat('HH:mm').format(step.estimatedTime!),
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isActive ? const Color(0xFF1A237E) : Colors.grey[400],
                        ),
                      ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          if (!isLast)
                            Container(
                              width: 3,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    step.isCompleted ? Colors.green : (isActive ? const Color(0xFF1A237E) : Colors.grey[300]!),
                                    steps[index + 1].isCompleted ? Colors.green : Colors.grey[300]!,
                                  ],
                                ),
                              ),
                            ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 500),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: step.isCompleted 
                                  ? Colors.green 
                                  : (isActive ? const Color(0xFF1A237E) : Colors.grey[300]),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isActive ? Colors.blue.withOpacity(0.3) : Colors.transparent,
                                width: 4,
                              ),
                              boxShadow: isActive ? [
                                BoxShadow(
                                  color: const Color(0xFF1A237E).withOpacity(0.3),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                )
                              ] : [],
                            ),
                            child: step.isCompleted 
                                ? const Icon(Icons.check, size: 14, color: Colors.white) 
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Content Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            step.title,
                            style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: isPending ? Colors.grey[400] : Colors.black87,
                            ),
                          ),
                        ),
                        if (step.durationMinutes != null && !isPending)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.timer_outlined, size: 12, color: Colors.grey[600]),
                                const SizedBox(width: 4),
                                Text(
                                  "${step.durationMinutes} min",
                                  style: GoogleFonts.outfit(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (isActive) ...[
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 500),
                        opacity: 1.0,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                            border: Border.all(color: Colors.grey[100]!),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.description,
                                style: GoogleFonts.outfit(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (step.preparation.isNotEmpty)
                                _buildInfoSection(
                                  "À PRÉPARER", 
                                  step.preparation, 
                                  Icons.fact_check_outlined,
                                  Colors.blue[700]!,
                                  Colors.blue[50]!,
                                ),
                              if (step.tips.isNotEmpty)
                                _buildInfoSection(
                                  "CONSEILS", 
                                  step.tips, 
                                  Icons.lightbulb_outline,
                                  Colors.orange[800]!,
                                  Colors.orange[50]!,
                                ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: () => onStepCompleted(step.id),
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 54),
                                  backgroundColor: const Color(0xFF1A237E),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                child: Text(
                                  "J'ai passé cette étape",
                                  style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else if (isPending)
                      Text(
                        "En attente des étapes précédentes",
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          color: Colors.grey[400],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoSection(String title, List<String> items, IconData icon, Color color, Color bgColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: color,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 4, left: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("• ", style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                Expanded(
                  child: Text(
                    item, 
                    style: GoogleFonts.outfit(fontSize: 13, color: Colors.black87),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
