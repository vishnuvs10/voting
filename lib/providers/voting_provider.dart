import 'package:flutter/foundation.dart';
import '../models/position.dart';
import '../services/voting_service.dart';

class VotingProvider extends ChangeNotifier {
  final VotingService _votingService = VotingService();

  // Local vote storage (temporary until submission)
  final Map<String, String> _currentVotes = {};

  // Live results
  Map<String, List<Candidate>> _liveResults = {};
  bool _isLoading = false;

  // Getters
  Map<String, String> get currentVotes => Map.unmodifiable(_currentVotes);
  Map<String, List<Candidate>> get liveResults => Map.unmodifiable(_liveResults);
  bool get isLoading => _isLoading;

  // Vote management
  void setVote(String positionId, String candidateName) {
    if (candidateName.trim().isEmpty) {
      _currentVotes.remove(positionId);
    } else {
      _currentVotes[positionId] = candidateName.trim();
    }
    notifyListeners();
  }

  void removeVote(String positionId) {
    _currentVotes.remove(positionId);
    notifyListeners();
  }

  String? getVoteForPosition(String positionId) {
    return _currentVotes[positionId];
  }

  bool hasVotedForPosition(String positionId) {
    return _currentVotes.containsKey(positionId);
  }

  bool hasVotedForAnyPosition() {
    return _currentVotes.isNotEmpty;
  }

  // Submission
  Future<bool> submitVotes(String voterId) async {
    if (_currentVotes.isEmpty) {
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final success = await _votingService.submitVotes(voterId, _currentVotes);
      if (success) {
        _currentVotes.clear();
      }
      return success;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Live results
  Future<void> loadLiveResults() async {
    _isLoading = true;
    notifyListeners();

    try {
      _liveResults = await _votingService.getLiveResults();
    } catch (e) {
      print('Error loading live results: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Candidate> getResultsForPosition(String positionId) {
    return _liveResults[positionId] ?? [];
  }

  Future<int> getTotalVotes() async {
    return await _votingService.getTotalVotes();
  }

  Future<bool> hasVoted(String voterId) async {
    return await _votingService.hasVoted(voterId);
  }

  // Reset
  void clearCurrentVotes() {
    _currentVotes.clear();
    notifyListeners();
  }
}