class Position {
  final String id;
  final String title;
  final String description;
  final List<Candidate> candidates;

  Position({
    required this.id,
    required this.title,
    required this.description,
    required this.candidates,
  });

  factory Position.fromJson(Map<String, dynamic> json) {
    return Position(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      candidates: (json['candidates'] as List<dynamic>?)
          ?.map((candidate) => Candidate.fromJson(candidate))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'candidates': candidates.map((candidate) => candidate.toJson()).toList(),
    };
  }
}

class Candidate {
  final String id;
  final String name;
  final String rollNumber;
  final String department;
  final int voteCount;
  final String? imageUrl;

  Candidate({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.department,
    this.voteCount = 0,
    this.imageUrl,
  });

  factory Candidate.fromJson(Map<String, dynamic> json) {
    return Candidate(
      id: json['id'],
      name: json['name'],
      rollNumber: json['rollNumber'],
      department: json['department'],
      voteCount: json['voteCount'] ?? 0,
      imageUrl: json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rollNumber': rollNumber,
      'department': department,
      'voteCount': voteCount,
      'imageUrl': imageUrl,
    };
  }

  Candidate copyWith({
    String? id,
    String? name,
    String? rollNumber,
    String? department,
    int? voteCount,
    String? imageUrl,
  }) {
    return Candidate(
      id: id ?? this.id,
      name: name ?? this.name,
      rollNumber: rollNumber ?? this.rollNumber,
      department: department ?? this.department,
      voteCount: voteCount ?? this.voteCount,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}