final _emailPattern = RegExp(r'^[\w.+-]+@([\w-]+\.)+[\w-]{2,}$');

/// Plausibility check for an e-mail address the user typed; surrounding
/// spaces are ignored. The server still decides whether it is deliverable.
bool isValidEmail(String value) => _emailPattern.hasMatch(value.trim());
