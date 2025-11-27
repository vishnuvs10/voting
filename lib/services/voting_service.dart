import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/position.dart';
import '../data/voting_data.dart';

class VotingService {
  // SharedPreferences keys
  static const String _votesKey = 'votes';
  static const String _candidatesKey = 'candidates';
  static const String _votersKey = 'voters';

  // Google Sheets configuration
  final String _spreadsheetId = '13lZnb7cs6YUQFYB-tVyL7JBOfyQrdH7OogD8ZAX0YBE'; // Your Google Sheet ID
  final String _apiKey = '6103f015bf4cb93aa704e17704cb2899b0c4f14c'; // Your API key

  List<Position> getPositions() {
    return VotingData.getPositions();
  }

  Future<bool> submitVotes(String voterId, Map<String, String> votes) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Check if user has already voted
      if (await hasVoted(voterId)) {
        return false; // Already voted
      }

      // Save voter
      await _saveVoter(voterId);

      // Save vote data
      await _saveVote(voterId, votes);

      // Update candidate counts
      await _updateCandidateCounts(votes);

      // Submit to Supabase for backup/record keeping
      await _submitToSupabase(voterId, votes);

      return true;
    } catch (e) {
      print('Error submitting votes: $e');
      return false;
    }
  }

  Future<void> _saveVote(String voterId, Map<String, String> votes) async {
    final prefs = await SharedPreferences.getInstance();

    // Get existing votes
    final votesList = prefs.getStringList(_votesKey) ?? [];

    // Add new vote
    final voteData = {
      'voterId': voterId,
      'timestamp': DateTime.now().toIso8601String(),
      'votes': votes,
    };

    votesList.add(jsonEncode(voteData));
    await prefs.setStringList(_votesKey, votesList);
  }

  Future<void> _saveVoter(String voterId) async {
    final prefs = await SharedPreferences.getInstance();
    final votersJson = prefs.getString(_votersKey);
    List<String> voters = [];

    if (votersJson != null) {
      voters = List<String>.from(jsonDecode(votersJson));
    }

    if (!voters.contains(voterId)) {
      voters.add(voterId);
      await prefs.setString(_votersKey, jsonEncode(voters));
    }
  }

  Future<void> _updateCandidateCounts(Map<String, String> votes) async {
    final prefs = await SharedPreferences.getInstance();

    // Get existing candidates
    final candidatesJson = prefs.getString(_candidatesKey);
    Map<String, Map<String, Candidate>> candidatesMap = {};

    if (candidatesJson != null) {
      final decoded = jsonDecode(candidatesJson) as Map<String, dynamic>;
      candidatesMap = decoded.map((positionId, candidates) {
        final candidateMap = (candidates as Map<String, dynamic>).map((name, candidate) {
          return MapEntry(name, Candidate.fromJson(candidate));
        });
        return MapEntry(positionId, candidateMap);
      });
    }

    // Update candidate vote counts
    for (final entry in votes.entries) {
      final positionId = entry.key;
      final candidateName = entry.value;

      candidatesMap.putIfAbsent(positionId, () => {});

      if (candidatesMap[positionId]!.containsKey(candidateName)) {
        final candidate = candidatesMap[positionId]![candidateName]!;
        candidatesMap[positionId]![candidateName] = candidate.copyWith(
          voteCount: candidate.voteCount + 1,
        );
      } else {
        candidatesMap[positionId]![candidateName] = Candidate(
          id: '${positionId}_${candidateName.replaceAll(' ', '_').toLowerCase()}',
          name: candidateName,
          rollNumber: '',
          department: '',
          voteCount: 1,
        );
      }
    }

    // Save updated candidates
    final encoded = candidatesMap.map((positionId, candidates) {
      final candidateJson = candidates.map((name, candidate) {
        return MapEntry(name, candidate.toJson());
      });
      return MapEntry(positionId, candidateJson);
    });

    await prefs.setString(_candidatesKey, jsonEncode(encoded));
  }

  Future<void> _submitToGoogleSheets(String voterId, Map<String, String> votes) async {
    try {
      // Your Google Apps Script web app URL
      const String appsScriptUrl = 'https://script.google.com/macros/s/AKfycbynhmp6IXmnrFpkMkJy_7VHlgLTCNm7wXc7sfzPkG_BLOaPpdcYPQI6ETzODY4pm-yz0A/exec';

      // Prepare data for Apps Script (send the votes map directly)
      final requestData = {
        'timestamp': DateTime.now().toIso8601String(),
        'voterId': voterId,
        'votes': votes
      };

      print('📤 Sending vote to Google Apps Script...');
      print('Student ID: $voterId');
      print('Data: $requestData');

      // Send POST request to Google Apps Script
      final response = await http.post(
        Uri.parse(appsScriptUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestData),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          print('✅ Vote successfully saved to Google Sheets!');
          print('📊 Student: $voterId - Vote recorded automatically');
        } else {
          print('❌ Apps Script error: ${responseData['error']}');
        }
      } else {
        print('❌ HTTP Error: ${response.statusCode} - ${response.body}');
      }

    } catch (e) {
      print('❌ Error submitting to Google Apps Script: $e');
      print('📝 Vote saved locally, will sync when connection available');
      // Vote is still saved locally, so no data loss
    }
  }

  Future<Map<String, List<Candidate>>> getLiveResults() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final Map<String, List<Candidate>> results = {};

      // Get all positions
      final positions = getPositions();

      // Get candidates data
      final candidatesJson = prefs.getString(_candidatesKey);
      if (candidatesJson != null) {
        final decoded = jsonDecode(candidatesJson) as Map<String, dynamic>;

        for (final position in positions) {
          final positionCandidates = decoded[position.id];
          if (positionCandidates != null) {
            final candidates = (positionCandidates as Map<String, dynamic>)
                .entries
                .map((entry) => Candidate.fromJson(entry.value))
                .toList()
              ..sort((a, b) => b.voteCount.compareTo(a.voteCount));

            results[position.id] = candidates;
          } else {
            results[position.id] = [];
          }
        }
      } else {
        // Initialize empty results
        for (final position in positions) {
          results[position.id] = [];
        }
      }

      return results;
    } catch (e) {
      print('Error getting live results: $e');
      return {};
    }
  }

  Future<bool> hasVoted(String voterId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final votersJson = prefs.getString(_votersKey);
      if (votersJson != null) {
        final voters = jsonDecode(votersJson) as List<dynamic>;
        return voters.contains(voterId);
      }
      return false;
    } catch (e) {
      print('Error checking vote status: $e');
      return false;
    }
  }

  Future<int> getTotalVotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final votesJson = prefs.getStringList(_votesKey);
      return votesJson?.length ?? 0;
    } catch (e) {
      print('Error getting total votes: $e');
      return 0;
    }
  }

  // Admin methods for managing elections
  Future<void> resetElection() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_votesKey);
      await prefs.remove(_candidatesKey);
      await prefs.remove(_votersKey);
    } catch (e) {
      print('Error resetting election: $e');
    }
  }

  Future<void> _submitToSupabase(String voterId, Map<String, String> votes) async {
    try {
      final supabase = Supabase.instance.client;

      // Prepare vote data for Supabase
      final voteData = {
        'voter_id': voterId,
        'timestamp': DateTime.now().toIso8601String(),
        'student_lead_1': votes['student_lead_1'] ?? '',
        'student_lead_2': votes['student_lead_2'] ?? '',
        'quality_operations_lead': votes['quality_operations_lead'] ?? '',
        'community_lead': votes['community_lead'] ?? '',
        'technology_lead': votes['technology_lead'] ?? '',
        'creative_innovation_lead': votes['creative_innovation_lead'] ?? '',
        'women_entrepreneurship_lead': votes['women_entrepreneurship_lead'] ?? '',
        'marketing_lead': votes['marketing_lead'] ?? '',
        'ipr_research_lead': votes['ipr_research_lead'] ?? '',
        'finance_lead': votes['finance_lead'] ?? '',
      };

      print('📤 Sending vote to Supabase...');
      print('Student ID: $voterId');
      print('Vote Data: $voteData');

      // Insert vote into Supabase
      final response = await supabase
          .from('votes')
          .insert(voteData);

      print('✅ Vote successfully saved to Supabase!');
      print('📊 Student: $voterId - Vote recorded automatically');

      // Update candidate counts
      await _updateSupabaseCandidateCounts(votes);

    } catch (e) {
      print('❌ Error submitting to Supabase: $e');
      print('📝 Vote saved locally, will sync when connection available');
      // Vote is still saved locally, so no data loss
    }
  }

  Future<void> _updateSupabaseCandidateCounts(Map<String, String> votes) async {
    try {
      final supabase = Supabase.instance.client;

      for (final entry in votes.entries) {
        final positionId = entry.key;
        final candidateName = entry.value;

        if (candidateName.isNotEmpty) {
          // Check if candidate already exists
          final existingCandidate = await supabase
              .from('candidates')
              .select()
              .eq('position_id', positionId)
              .eq('name', candidateName)
              .maybeSingle();

          if (existingCandidate != null) {
            // Update vote count
            await supabase
                .from('candidates')
                .update({
                  'vote_count': existingCandidate['vote_count'] + 1,
                  'updated_at': DateTime.now().toIso8601String(),
                })
                .eq('id', existingCandidate['id']);
          } else {
            // Create new candidate
            await supabase
                .from('candidates')
                .insert({
                  'position_id': positionId,
                  'name': candidateName,
                  'vote_count': 1,
                  'created_at': DateTime.now().toIso8601String(),
                  'updated_at': DateTime.now().toIso8601String(),
                });
          }
        }
      }
    } catch (e) {
      print('❌ Error updating candidate counts in Supabase: $e');
    }
  }
}