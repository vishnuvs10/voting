import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/position.dart';
import '../providers/voting_provider.dart';

class PositionCard extends StatefulWidget {
  final Position position;
  final String voterId;

  const PositionCard({
    super.key,
    required this.position,
    required this.voterId,
  });

  @override
  State<PositionCard> createState() => _PositionCardState();
}

class _PositionCardState extends State<PositionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final TextEditingController _candidateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();

    // Load existing vote if any
    final votingProvider = context.read<VotingProvider>();
    final existingVote = votingProvider.getVoteForPosition(widget.position.id);
    if (existingVote != null) {
      _candidateController.text = existingVote;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _candidateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: _getBorderColor(),
            width: 1.5,
          ),
        ),
        child: ExpansionTile(
          title: Text(
            widget.position.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            widget.position.description,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
          trailing: Icon(
            _getTrailingIcon(),
            color: _getBorderColor(),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter Candidate Name',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _candidateController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Full name of the candidate',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFE94560)),
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                    ),
                    onChanged: (value) {
                      final votingProvider = context.read<VotingProvider>();
                      if (value.trim().isNotEmpty) {
                        votingProvider.setVote(widget.position.id, value.trim());
                      } else {
                        votingProvider.removeVote(widget.position.id);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Consumer<VotingProvider>(
                    builder: (context, votingProvider, child) {
                      final hasVote = votingProvider.hasVotedForPosition(widget.position.id);
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: hasVote
                              ? const Color(0xFFE94560).withOpacity(0.2)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              hasVote ? Icons.check_circle : Icons.radio_button_unchecked,
                              color: hasVote ? const Color(0xFFE94560) : Colors.white.withOpacity(0.5),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              hasVote ? 'Voted for: ${votingProvider.getVoteForPosition(widget.position.id)}' : 'No vote selected',
                              style: TextStyle(
                                color: hasVote ? const Color(0xFFE94560) : Colors.white.withOpacity(0.7),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getBorderColor() {
    final votingProvider = context.watch<VotingProvider>();
    final hasVote = votingProvider.hasVotedForPosition(widget.position.id);
    return hasVote ? const Color(0xFFE94560) : Colors.white.withOpacity(0.3);
  }

  IconData _getTrailingIcon() {
    final votingProvider = context.watch<VotingProvider>();
    final hasVote = votingProvider.hasVotedForPosition(widget.position.id);
    return hasVote ? Icons.check_circle : Icons.keyboard_arrow_down;
  }
}