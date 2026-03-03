# expense_app
# Note
This app uses "imperative navigation" with the `Navigator.push()` and `Navigator.pop()` methods. The list screen adds the Add/Edit screen to the navigation stack and waits for a `Expense` object to be returned using `async/await`. This makes it easy to send data back without needing a shared state manager. This method was chosen because the app only has two screens with a simple parent-child relationship. Imperative navigation is more than enough without the extra trouble of named routes or a routing package like GoRouter.
A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
