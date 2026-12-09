import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In id, this message translates to:
  /// **'Katalog Buku'**
  String get appTitle;

  /// No description provided for @bookCatalog.
  ///
  /// In id, this message translates to:
  /// **'Katalog Buku'**
  String get bookCatalog;

  /// No description provided for @addBook.
  ///
  /// In id, this message translates to:
  /// **'Tambah Buku'**
  String get addBook;

  /// No description provided for @delete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get delete;

  /// No description provided for @title.
  ///
  /// In id, this message translates to:
  /// **'Judul'**
  String get title;

  /// No description provided for @author.
  ///
  /// In id, this message translates to:
  /// **'Penulis'**
  String get author;

  /// No description provided for @readingStatus.
  ///
  /// In id, this message translates to:
  /// **'Status Baca'**
  String get readingStatus;

  /// No description provided for @notRead.
  ///
  /// In id, this message translates to:
  /// **'Belum Dibaca'**
  String get notRead;

  /// No description provided for @read.
  ///
  /// In id, this message translates to:
  /// **'Sudah Dibaca'**
  String get read;

  /// No description provided for @location.
  ///
  /// In id, this message translates to:
  /// **'Lokasi'**
  String get location;

  /// No description provided for @bookInfo.
  ///
  /// In id, this message translates to:
  /// **'Informasi Buku'**
  String get bookInfo;

  /// No description provided for @bookId.
  ///
  /// In id, this message translates to:
  /// **'ID Buku'**
  String get bookId;

  /// No description provided for @darkMode.
  ///
  /// In id, this message translates to:
  /// **'Mode Gelap'**
  String get darkMode;

  /// No description provided for @enterBookTitle.
  ///
  /// In id, this message translates to:
  /// **'Masukkan judul buku'**
  String get enterBookTitle;

  /// No description provided for @enterAuthorName.
  ///
  /// In id, this message translates to:
  /// **'Masukkan nama penulis'**
  String get enterAuthorName;

  /// No description provided for @enterApp.
  ///
  /// In id, this message translates to:
  /// **'Masuk ke Aplikasi'**
  String get enterApp;

  /// No description provided for @bookCollection.
  ///
  /// In id, this message translates to:
  /// **'Koleksi Buku Saya'**
  String get bookCollection;

  /// No description provided for @summarySettings.
  ///
  /// In id, this message translates to:
  /// **'Ringkasan & Pengaturan'**
  String get summarySettings;

  /// No description provided for @bookDetail.
  ///
  /// In id, this message translates to:
  /// **'Detail Buku'**
  String get bookDetail;

  /// No description provided for @save.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get close;

  /// No description provided for @titleRequired.
  ///
  /// In id, this message translates to:
  /// **'Judul buku tidak boleh kosong'**
  String get titleRequired;

  /// No description provided for @authorRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama penulis tidak boleh kosong'**
  String get authorRequired;

  /// No description provided for @loading.
  ///
  /// In id, this message translates to:
  /// **'Memuat...'**
  String get loading;

  /// No description provided for @loadingBooks.
  ///
  /// In id, this message translates to:
  /// **'Memuat daftar buku...'**
  String get loadingBooks;

  /// No description provided for @savingBook.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan buku...'**
  String get savingBook;

  /// No description provided for @deletingBook.
  ///
  /// In id, this message translates to:
  /// **'Menghapus buku...'**
  String get deletingBook;

  /// No description provided for @updatingStatus.
  ///
  /// In id, this message translates to:
  /// **'Memperbarui status...'**
  String get updatingStatus;

  /// No description provided for @bookAdded.
  ///
  /// In id, this message translates to:
  /// **'Buku berhasil ditambahkan'**
  String get bookAdded;

  /// No description provided for @bookAddOffline.
  ///
  /// In id, this message translates to:
  /// **'Buku disimpan lokal (server tidak terjangkau)'**
  String get bookAddOffline;

  /// No description provided for @bookAddFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menambahkan buku ke server'**
  String get bookAddFailed;

  /// No description provided for @bookDeleted.
  ///
  /// In id, this message translates to:
  /// **'Buku berhasil dihapus'**
  String get bookDeleted;

  /// No description provided for @bookDeleteOffline.
  ///
  /// In id, this message translates to:
  /// **'Buku dihapus lokal (server tidak terjangkau)'**
  String get bookDeleteOffline;

  /// No description provided for @bookDeleteFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menghapus buku dari server'**
  String get bookDeleteFailed;

  /// No description provided for @statusUpdated.
  ///
  /// In id, this message translates to:
  /// **'Status baca berhasil diperbarui'**
  String get statusUpdated;

  /// No description provided for @statusUpdatedOffline.
  ///
  /// In id, this message translates to:
  /// **'Status diperbarui lokal (server tidak terjangkau)'**
  String get statusUpdatedOffline;

  /// No description provided for @statusUpdateFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal memperbarui status baca di server'**
  String get statusUpdateFailed;

  /// No description provided for @connectionError.
  ///
  /// In id, this message translates to:
  /// **'Koneksi gagal. Periksa jaringan Anda.'**
  String get connectionError;

  /// No description provided for @deleteConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus \"{title}\" dari koleksi?'**
  String deleteConfirm(String title);

  /// No description provided for @yesDelete.
  ///
  /// In id, this message translates to:
  /// **'Ya, Hapus'**
  String get yesDelete;

  /// No description provided for @emptyCatalog.
  ///
  /// In id, this message translates to:
  /// **'Koleksi buku masih kosong'**
  String get emptyCatalog;

  /// No description provided for @emptyCatalogHint.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan buku baru melalui tombol di bawah.'**
  String get emptyCatalogHint;

  /// No description provided for @retry.
  ///
  /// In id, this message translates to:
  /// **'Coba Lagi'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In id, this message translates to:
  /// **'Muat Ulang'**
  String get refresh;

  /// No description provided for @dataRefreshed.
  ///
  /// In id, this message translates to:
  /// **'Daftar buku berhasil dimuat ulang'**
  String get dataRefreshed;

  /// No description provided for @storageWarning.
  ///
  /// In id, this message translates to:
  /// **'Penyimpanan Lokal Bermasalah'**
  String get storageWarning;

  /// No description provided for @totalBooks.
  ///
  /// In id, this message translates to:
  /// **'Total Buku'**
  String get totalBooks;

  /// No description provided for @readCount.
  ///
  /// In id, this message translates to:
  /// **'Sudah Dibaca'**
  String get readCount;

  /// No description provided for @notReadCount.
  ///
  /// In id, this message translates to:
  /// **'Belum Dibaca'**
  String get notReadCount;

  /// No description provided for @statistics.
  ///
  /// In id, this message translates to:
  /// **'Statistik Koleksi'**
  String get statistics;

  /// No description provided for @settings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get language;

  /// No description provided for @indonesian.
  ///
  /// In id, this message translates to:
  /// **'Indonesia'**
  String get indonesian;

  /// No description provided for @english.
  ///
  /// In id, this message translates to:
  /// **'Inggris'**
  String get english;

  /// No description provided for @studentProfile.
  ///
  /// In id, this message translates to:
  /// **'Profil Mahasiswa'**
  String get studentProfile;

  /// No description provided for @name.
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get name;

  /// No description provided for @nim.
  ///
  /// In id, this message translates to:
  /// **'NIM'**
  String get nim;

  /// No description provided for @studyProgram.
  ///
  /// In id, this message translates to:
  /// **'Program Studi'**
  String get studyProgram;

  /// No description provided for @campus.
  ///
  /// In id, this message translates to:
  /// **'Kampus'**
  String get campus;

  /// No description provided for @semester.
  ///
  /// In id, this message translates to:
  /// **'Semester'**
  String get semester;

  /// No description provided for @coordinates.
  ///
  /// In id, this message translates to:
  /// **'Latitude: {lat}, Longitude: {lng}'**
  String coordinates(String lat, String lng);

  /// No description provided for @markAsRead.
  ///
  /// In id, this message translates to:
  /// **'Tandai Sudah Dibaca'**
  String get markAsRead;

  /// No description provided for @markAsNotRead.
  ///
  /// In id, this message translates to:
  /// **'Tandai Belum Dibaca'**
  String get markAsNotRead;

  /// No description provided for @addAnotherBook.
  ///
  /// In id, this message translates to:
  /// **'Tambah Buku Lagi'**
  String get addAnotherBook;

  /// No description provided for @welcomeTagline.
  ///
  /// In id, this message translates to:
  /// **'Catat koleksi buku milikmu dan pantau progres bacaanmu.'**
  String get welcomeTagline;

  /// No description provided for @splashCaption.
  ///
  /// In id, this message translates to:
  /// **'Ujian Praktikum Pemrograman Mobile'**
  String get splashCaption;

  /// No description provided for @studentName.
  ///
  /// In id, this message translates to:
  /// **'Nama Mahasiswa'**
  String get studentName;

  /// No description provided for @knownAs.
  ///
  /// In id, this message translates to:
  /// **'Dikenal Sebagai'**
  String get knownAs;

  /// No description provided for @identity.
  ///
  /// In id, this message translates to:
  /// **'Identitas'**
  String get identity;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
