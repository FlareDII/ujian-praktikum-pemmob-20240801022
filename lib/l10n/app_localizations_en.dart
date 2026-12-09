// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Book Catalog';

  @override
  String get bookCatalog => 'Book Catalog';

  @override
  String get addBook => 'Add Book';

  @override
  String get delete => 'Delete';

  @override
  String get title => 'Title';

  @override
  String get author => 'Author';

  @override
  String get readingStatus => 'Reading Status';

  @override
  String get notRead => 'Not Read';

  @override
  String get read => 'Read';

  @override
  String get location => 'Location';

  @override
  String get bookInfo => 'Book Information';

  @override
  String get bookId => 'Book ID';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get enterBookTitle => 'Enter book title';

  @override
  String get enterAuthorName => 'Enter author name';

  @override
  String get enterApp => 'Enter the App';

  @override
  String get bookCollection => 'My Book Collection';

  @override
  String get summarySettings => 'Summary & Settings';

  @override
  String get bookDetail => 'Book Detail';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get titleRequired => 'Book title cannot be empty';

  @override
  String get authorRequired => 'Author name cannot be empty';

  @override
  String get loading => 'Loading...';

  @override
  String get loadingBooks => 'Loading book list...';

  @override
  String get savingBook => 'Saving book...';

  @override
  String get deletingBook => 'Deleting book...';

  @override
  String get updatingStatus => 'Updating status...';

  @override
  String get bookAdded => 'Book added successfully';

  @override
  String get bookAddOffline => 'Book saved locally (server unreachable)';

  @override
  String get bookAddFailed => 'Failed to add book to the server';

  @override
  String get bookDeleted => 'Book deleted successfully';

  @override
  String get bookDeleteOffline => 'Book deleted locally (server unreachable)';

  @override
  String get bookDeleteFailed => 'Failed to delete book from the server';

  @override
  String get statusUpdated => 'Reading status updated successfully';

  @override
  String get statusUpdatedOffline =>
      'Status updated locally (server unreachable)';

  @override
  String get statusUpdateFailed =>
      'Failed to update reading status on the server';

  @override
  String get connectionError => 'Connection failed. Please check your network.';

  @override
  String deleteConfirm(String title) {
    return 'Delete \"$title\" from the collection?';
  }

  @override
  String get yesDelete => 'Yes, Delete';

  @override
  String get emptyCatalog => 'The book collection is still empty';

  @override
  String get emptyCatalogHint => 'Add a new book using the button below.';

  @override
  String get retry => 'Retry';

  @override
  String get refresh => 'Refresh';

  @override
  String get dataRefreshed => 'Book list refreshed successfully';

  @override
  String get storageWarning => 'Local Storage Problem';

  @override
  String get totalBooks => 'Total Books';

  @override
  String get readCount => 'Read';

  @override
  String get notReadCount => 'Not Read';

  @override
  String get statistics => 'Collection Statistics';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get indonesian => 'Indonesian';

  @override
  String get english => 'English';

  @override
  String get studentProfile => 'Student Profile';

  @override
  String get name => 'Name';

  @override
  String get nim => 'Student ID';

  @override
  String get studyProgram => 'Study Program';

  @override
  String get campus => 'Campus';

  @override
  String get semester => 'Semester';

  @override
  String coordinates(String lat, String lng) {
    return 'Latitude: $lat, Longitude: $lng';
  }

  @override
  String get markAsRead => 'Mark as Read';

  @override
  String get markAsNotRead => 'Mark as Not Read';

  @override
  String get addAnotherBook => 'Add Another Book';

  @override
  String get welcomeTagline =>
      'Track your personal book collection and reading progress.';

  @override
  String get splashCaption => 'Mobile Programming Practicum Exam';

  @override
  String get studentName => 'Student Name';

  @override
  String get knownAs => 'Known As';

  @override
  String get identity => 'Identity';
}
