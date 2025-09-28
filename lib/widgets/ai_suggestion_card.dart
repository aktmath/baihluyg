import 'package:flutter/material.dart';
import '../models/ai_suggestion_model.dart';
import '../theme/app_theme.dart';

class AISuggestionCard extends StatefulWidget {
  final AISuggestionModel suggestion;
  final bool showFullResponse;
  final VoidCallback? onTap;

  const AISuggestionCard({
    Key? key,
    required this.suggestion,
    this.showFullResponse = false,
    this.onTap,
  }) : super(key: key);

  @override
  _AISuggestionCardState createState() => _AISuggestionCardState();
}

class _AISuggestionCardState extends State<AISuggestionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
  }

  Color _getRatingColor() {
    switch (widget.suggestion.rating) {
      case AssessmentRating.excellent:
        return AppTheme.successColor;
      case AssessmentRating.good:
        return AppTheme.warningColor;
      case AssessmentRating.needsImprovement:
        return AppTheme.errorColor;
    }
  }

  IconData _getRatingIcon() {
    switch (widget.suggestion.rating) {
      case AssessmentRating.excellent:
        return Icons.check_circle;
      case AssessmentRating.good:
        return Icons.warning;
      case AssessmentRating.needsImprovement:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Card(
          elevation: 4,
          margin: EdgeInsets.only(bottom: 16),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with AI icon and rating
                  _buildHeader(),

                  SizedBox(height: 16),

                  // Overall Assessment
                  _buildAssessment(),

                  SizedBox(height: 16),

                  // Calorie Balance Status
                  _buildCalorieBalance(),

                  SizedBox(height: 20),

                  // Suggestions
                  _buildSuggestions(),

                  SizedBox(height: 16),

                  // Motivational Message
                  _buildMotivationalMessage(),

                  // Full Response (if enabled)
                  if (widget.showFullResponse) ...[
                    SizedBox(height: 16),
                    _buildFullResponse(),
                  ],

                  SizedBox(height: 12),

                  // Footer with timestamp and expand button
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    Color ratingColor = _getRatingColor();
    IconData ratingIcon = _getRatingIcon();

    return Row(
      children: [
        // AI Avatar
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.psychology,
            color: Colors.white,
            size: 24,
          ),
        ),

        SizedBox(width: 16),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AI Diyetisyen',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                'Beslenme Analizi',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),

        // Rating Badge
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: ratingColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: ratingColor.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                ratingIcon,
                size: 16,
                color: ratingColor,
              ),
              SizedBox(width: 6),
              Text(
                widget.suggestion.ratingDisplayName,
                style: TextStyle(
                  color: ratingColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAssessment() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.analytics,
            color: AppTheme.primaryColor,
            size: 20,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.suggestion.overallAssessment,
              style: TextStyle(
                fontSize: 15,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalorieBalance() {
    Color balanceColor;
    IconData balanceIcon;
    String balanceText;

    if (widget.suggestion.hasGoodBalance) {
      balanceColor = AppTheme.successColor;
      balanceIcon = Icons.balance;
      balanceText = 'Kalori dengesi optimal';
    } else if (widget.suggestion.isOverEating) {
      balanceColor = AppTheme.warningColor;
      balanceIcon = Icons.trending_up;
      balanceText = 'Hedef aşıldı (+${widget.suggestion.calorieBalance} kcal)';
    } else {
      balanceColor = AppTheme.errorColor;
      balanceIcon = Icons.trending_down;
      balanceText =
          'Hedefin altında (${widget.suggestion.calorieBalance} kcal)';
    }

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: balanceColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: balanceColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            balanceIcon,
            color: balanceColor,
            size: 20,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              balanceText,
              style: TextStyle(
                color: balanceColor,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.lightbulb_outline,
              color: AppTheme.primaryColor,
              size: 20,
            ),
            SizedBox(width: 8),
            Text(
              'Öneriler',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        ...widget.suggestion.suggestions.asMap().entries.map((entry) {
          int index = entry.key;
          String suggestion = entry.value;

          return Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.only(top: 6),
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    suggestion,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildMotivationalMessage() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor.withOpacity(0.1),
            AppTheme.secondaryColor.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.favorite,
              color: AppTheme.primaryColor,
              size: 20,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.suggestion.motivationalMessage,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullResponse() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(),
        SizedBox(height: 12),
        Row(
          children: [
            Icon(
              Icons.chat,
              color: AppTheme.textSecondary,
              size: 18,
            ),
            SizedBox(width: 8),
            Text(
              'Tam Yanıt',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Text(
            widget.suggestion.fullResponse,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Row(
      children: [
        Icon(
          Icons.schedule,
          size: 16,
          color: AppTheme.textHint,
        ),
        SizedBox(width: 6),
        Text(
          widget.suggestion.formattedDate,
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textHint,
          ),
        ),
        Spacer(),
        if (!widget.showFullResponse)
          TextButton.icon(
            onPressed: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            icon: Icon(
              _isExpanded ? Icons.expand_less : Icons.expand_more,
              size: 18,
            ),
            label: Text(
              _isExpanded ? 'Daha Az' : 'Detayları Gör',
              style: TextStyle(fontSize: 12),
            ),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
            ),
          ),
      ],
    );
  }
}
