class GitCommit {
  final String hash;
  final String author;
  final String email;
  final DateTime date;
  final String message;
  final int? additions;
  final int? deletions;
  final List<String>? changedFiles;

  GitCommit({
    required this.hash,
    required this.author,
    required this.email,
    required this.date,
    required this.message,
    this.additions,
    this.deletions,
    this.changedFiles,
  });

  factory GitCommit.fromMap(Map<String, dynamic> map) {
    return GitCommit(
      hash: map['hash'],
      author: map['author'],
      email: map['email'],
      date: DateTime.parse(map['date']),
      message: map['message'],
      additions: map['additions'],
      deletions: map['deletions'],
      changedFiles: map['changedFiles'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'hash': hash,
      'author': author,
      'email': email,
      'date': date.toIso8601String(),
      'message': message,
      'additions': additions,
      'deletions': deletions,
      'changedFiles': changedFiles,
    };
  }

  GitCommit copyWith({
    String? hash,
    String? author,
    String? email,
    DateTime? date,
    String? message,
    int? additions,
    int? deletions,
    List<String>? changedFiles,
  }) {
    return GitCommit(
      hash: hash ?? this.hash,
      author: author ?? this.author,
      email: email ?? this.email,
      date: date ?? this.date,
      message: message ?? this.message,
      additions: additions ?? this.additions,
      deletions: deletions ?? this.deletions,
      changedFiles: changedFiles ?? this.changedFiles,
    );
  }
}
