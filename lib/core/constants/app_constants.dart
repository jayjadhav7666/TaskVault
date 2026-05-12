// lib/core/constants/app_constants.dart

class AppConstants {
  // Firestore Collections
  static const String usersCollection = 'users';
  static const String tasksCollection = 'tasks';

  // Shared Preferences Keys
  static const String themeKey = 'theme_mode';

  // Validation
  static const int minPasswordLength = 6;
  static const int maxTitleLength = 100;
  static const int maxDescriptionLength = 500;

  // Pagination
  static const int tasksPerPage = 20;
}

class AppStrings {
  // Auth
  static const String appName = 'TaskVault';
  static const String signIn = 'Sign In';
  static const String signUp = 'Sign Up';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String fullName = 'Full Name';
  static const String confirmPassword = 'Confirm Password';
  static const String forgotPassword = 'Forgot Password?';
  static const String alreadyHaveAccount = 'Already have an account?';
  static const String dontHaveAccount = "Don't have an account?";

  // Tasks
  static const String myTasks = 'My Tasks';
  static const String allTasks = 'All Tasks';
  static const String newTask = 'New Task';
  static const String editTask = 'Edit Task';
  static const String taskTitle = 'Task Title';
  static const String description = 'Description';
  static const String assignTo = 'Assign To';
  static const String priority = 'Priority';
  static const String status = 'Status';
  static const String dueDate = 'Due Date';

  // Status labels
  static const String pending = 'Pending';
  static const String inProgress = 'In Progress';
  static const String completed = 'Completed';

  // Priority labels
  static const String high = 'High';
  static const String medium = 'Medium';
  static const String low = 'Low';

  // Messages
  static const String taskCreated = 'Task created successfully!';
  static const String taskUpdated = 'Task updated successfully!';
  static const String taskDeleted = 'Task deleted!';
  static const String accountCreated = 'Account created! Welcome aboard 🎉';
  static const String signedIn = 'Signed in successfully!';
  static const String signedOut = 'Signed out successfully!';
  static const String passwordResetSent = 'Password reset email sent!';
}