import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/voting_provider.dart';
import '../data/voting_data.dart';
import '../models/position.dart';

class LiveResultsWidget extends StatefulWidget {
  const LiveResultsWidget({super.key});

  @override
  State<LiveResultsWidget> createState() => _LiveResultsWidgetState();
}

class _LiveResultsWidgetState extends State<LiveResultsWidget>
    with TickerProviderStateMixin {
  late TabController _resultsTabController;

  @override
  void initState() {
    super.initState();
    _resultsTabController = TabController(length: 2, vsync: this);

    // Load initial results
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VotingProvider>().loadLiveResults();
    });
  }

  @override
  void dispose() {
    _resultsTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<VotingProvider>(
      builder: (context, votingProvider, child) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Statistics Header
              _buildStatisticsHeader(votingProvider),

              const SizedBox(height: 20),

              // Results Tabs
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TabBar(
                  controller: _resultsTabController,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    color: const Color(0xFFE94560),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  tabs: const [
                    Tab(text: 'Detailed Results'),
                    Tab(text: 'Charts'),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Tab Content
              Expanded(
                child: TabBarView(
                  controller: _resultsTabController,
                  children: [
                    _buildDetailedResults(votingProvider),
                    _buildChartsView(votingProvider),
                  ],
                ),
              ),

              // Refresh Button
              Container(
                margin: const EdgeInsets.only(top: 16),
                child: ElevatedButton.icon(
                  onPressed: () => votingProvider.loadLiveResults(),
                  icon: const Icon(Icons.refresh, color: Color(0xFFE94560)),
                  label: const Text(
                    'Refresh Results',
                    style: TextStyle(color: Color(0xFFE94560)),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatisticsHeader(VotingProvider votingProvider) {
    return FutureBuilder<int>(
      future: votingProvider.getTotalVotes(),
      builder: (context, snapshot) {
        final totalVotes = snapshot.data ?? 0;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                icon: Icons.how_to_vote,
                label: 'Total Votes',
                value: totalVotes.toString(),
                color: const Color(0xFFE94560),
              ),
              _buildStatItem(
                icon: Icons.groups,
                label: 'Positions',
                value: VotingData.getPositions().length.toString(),
                color: const Color(0xFF0F3460),
              ),
              _buildStatItem(
                icon: Icons.access_time,
                label: 'Live',
                value: 'Now',
                color: Colors.green,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedResults(VotingProvider votingProvider) {
    final positions = VotingData.getPositions();

    return ListView.builder(
      itemCount: positions.length,
      itemBuilder: (context, index) {
        final position = positions[index];
        final candidates = votingProvider.getResultsForPosition(position.id);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: ExpansionTile(
            title: Text(
              position.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              '${candidates.length} candidates',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
            children: [
              if (candidates.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No votes yet',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                )
              else
                ...candidates.map((candidate) => _buildCandidateResult(candidate)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCandidateResult(Candidate candidate) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              candidate.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE94560).withOpacity(0.8),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              '${candidate.voteCount} votes',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartsView(VotingProvider votingProvider) {
    final positions = VotingData.getPositions();

    return ListView.builder(
      itemCount: positions.length,
      itemBuilder: (context, index) {
        final position = positions[index];
        final candidates = votingProvider.getResultsForPosition(position.id);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                position.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              if (candidates.isEmpty)
                Center(
                  child: Text(
                    'No data to display',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                )
              else
                _buildSimpleBarChart(candidates),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSimpleBarChart(List<Candidate> candidates) {
    final maxVotes = candidates.isNotEmpty
        ? candidates.map((c) => c.voteCount).reduce((a, b) => a > b ? a : b)
        : 1;

    return Column(
      children: candidates.map((candidate) {
        final percentage = maxVotes > 0 ? candidate.voteCount / maxVotes : 0.0;
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  candidate.name,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: Stack(
                  children: [
                    Container(
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: percentage,
                      child: Container(
                        height: 20,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE94560),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${candidate.voteCount}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}