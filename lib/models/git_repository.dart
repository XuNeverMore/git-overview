class GitRepository {
  final String path;
  final String name;
  final String? description;
  final String? branch;
  final DateTime lastAccessed;

  GitRepository({
    required this.path,
    required this.name,
    this.description,
    this.branch,
    required this.lastAccessed,
  });

  factory GitRepository.fromMap(Map<String, dynamic> map) {
    return GitRepository(
      path: map['path'],
      name: map['name'],
      description: map['description'],
      branch: map['branch'],
      lastAccessed: DateTime.parse(map['lastAccessed']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'path': path,
      'name': name,
      'description': description,
      'branch': branch,
      'lastAccessed': lastAccessed.toIso8601String(),
    };
  }

  GitRepository copyWith({
    String? path,
    String? name,
    String? description,
    String? branch,
    DateTime? lastAccessed,
  }) {
    return GitRepository(
      path: path ?? this.path,
      name: name ?? this.name,
      description: description ?? this.description,
      branch: branch ?? this.branch,
      lastAccessed: lastAccessed ?? DateTime.now(),
    );
  }
}
