import '../models/position.dart';

class VotingData {
  static const String organizationName = 'IEDC ASET';
  static const String votingTitle = 'Student Council Elections';

  static List<Position> getPositions() {
    return [
      Position(
        id: 'student_lead_1',
        title: 'Student Lead 1',
        description: 'Lead student representative for overall club activities',
        candidates: [],
      ),
      Position(
        id: 'student_lead_2',
        title: 'Student Lead 2',
        description: 'Co-lead student representative for club operations',
        candidates: [],
      ),
      Position(
        id: 'quality_operations_lead',
        title: 'Quality & Operations Lead',
        description: 'Oversees quality control and operational efficiency',
        candidates: [],
      ),
      Position(
        id: 'community_lead',
        title: 'Community Lead',
        description: 'Manages community engagement and outreach programs',
        candidates: [],
      ),
      Position(
        id: 'technology_lead',
        title: 'Technology Lead',
        description: 'Handles technical aspects and digital initiatives',
        candidates: [],
      ),
      Position(
        id: 'creative_innovation_lead',
        title: 'Creative and Innovation Lead',
        description: 'Drives creative projects and innovative solutions',
        candidates: [],
      ),
      Position(
        id: 'women_entrepreneurship_lead',
        title: 'Women Entrepreneurship Lead',
        description: 'Promotes women entrepreneurship initiatives',
        candidates: [],
      ),
      Position(
        id: 'marketing_lead',
        title: 'Marketing Lead',
        description: 'Manages marketing campaigns and brand visibility',
        candidates: [],
      ),
      Position(
        id: 'ipr_research_lead',
        title: 'IPR and Research Lead',
        description: 'Handles intellectual property and research activities',
        candidates: [],
      ),
      Position(
        id: 'finance_lead',
        title: 'Finance Lead',
        description: 'Manages financial operations and budgeting',
        candidates: [],
      ),
    ];
  }

  static List<Candidate> getSampleCandidates() {
    return [
      Candidate(
        id: 'cand_1',
        name: 'Alice Johnson',
        rollNumber: 'CSE001',
        department: 'Computer Science',
      ),
      Candidate(
        id: 'cand_2',
        name: 'Bob Smith',
        rollNumber: 'ECE002',
        department: 'Electronics',
      ),
      Candidate(
        id: 'cand_3',
        name: 'Carol Williams',
        rollNumber: 'ME003',
        department: 'Mechanical',
      ),
      Candidate(
        id: 'cand_4',
        name: 'David Brown',
        rollNumber: 'CE004',
        department: 'Civil',
      ),
      Candidate(
        id: 'cand_5',
        name: 'Emma Davis',
        rollNumber: 'EEE005',
        department: 'Electrical',
      ),
      Candidate(
        id: 'cand_6',
        name: 'Frank Wilson',
        rollNumber: 'IT006',
        department: 'Information Technology',
      ),
      Candidate(
        id: 'cand_7',
        name: 'Grace Taylor',
        rollNumber: 'CHEM007',
        department: 'Chemical',
      ),
      Candidate(
        id: 'cand_8',
        name: 'Henry Anderson',
        rollNumber: 'BIO008',
        department: 'Biotechnology',
      ),
    ];
  }

  static Position getPositionById(String id) {
    return getPositions().firstWhere(
      (position) => position.id == id,
      orElse: () => throw Exception('Position not found'),
    );
  }
}