import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'features/donors/data/donor_results_page.dart';
import 'features/donors/data/upload_results_page.dart';
import 'firebase_options.dart';

import 'features/dashboard/ui/main_dashboard.dart';
import 'features/dashboard/ui/sign_in_screen.dart';
import 'features/dashboard/ui/sign_up_screen.dart';
import 'features/dashboard/ui/forgot_password_screen.dart';
import 'features/dashboard/ui/welcome_screen.dart';

import 'features/donors/ui/add_donor_page.dart';
import 'features/donors/ui/donor_detail_page.dart';
import 'features/donors/ui/donors_page.dart';
import 'features/donors/ui/search_page.dart';

import 'features/offers/ui/add_offer_page.dart';
import 'features/offers/ui/edit_offer_page.dart';
import 'features/offers/ui/offers_page.dart';

import 'features/requests/ui/edit_request_page.dart';
import 'features/requests/ui/request_page.dart';
import 'features/requests/ui/requests_list_page.dart';

import 'features/questionnaire/ui/questionnaire_page.dart';

import 'features/chat/ui/messages_screen.dart';

import 'features/donors/data/donor_model.dart';
import 'features/donors/data/offer_model.dart';
import 'features/donors/data/request_model.dart';

import 'package:blood_bank_app/theme/app_theme.dart';
import 'features/users/ui/profile_page.dart';
import 'features/results/ui/upload_results_page.dart';
import 'features/results/ui/donor_results_page.dart';

// Nouvelles importations pour l'administration
import 'admin_home_page.dart';
import 'user_list_page.dart';
import 'user_form_page.dart';
import 'blood_stock_page.dart';
import 'blood_bag_form_page.dart';
import 'donor_home_page.dart'; // Ajoutez cette ligne pour importer la nouvelle page


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const BloodBankApp());
}

class BloodBankApp extends StatelessWidget {
  const BloodBankApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: appTheme,
      debugShowCheckedModeBanner: false,
      title: 'Blood Bank BF',
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/signin': (context) => const SignInScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/forgot_password': (context) => const ForgotPasswordScreen(),
        '/dashboard': (context) => const MainDashboard(),
        '/search_donors': (context) => const SearchPage(),
        '/donors': (context) => const DonorsPage(),
        '/profile': (context) => const ProfilePage(),
        // Route pour la page d'upload des résultats (accessible par l'admin)
        '/admin_upload_results': (context) => const UploadResultsPage(),

        // Route pour la page des résultats du donneur
        '/my_results': (context) => const DonorResultsPage(),

        '/add_donor': (context) => AddDonorPage(
          onAdd: (donor) {
            // logique optionnelle après l'ajout d'un donneur
          },
        ),
        '/donor_details': (context) {
          final donor = ModalRoute.of(context)!.settings.arguments as Donor;
          return DonorDetailPage(donor: donor);
        },
        '/request_donor': (context) {
          final donor = ModalRoute.of(context)!.settings.arguments as Donor;
          return RequestPage(donor: donor);
        },
        '/my_requests': (context) => const RequestsListPage(),
        '/my_offers': (context) => const OffersPage(),
        '/add_offer': (context) => const AddOfferPage(),
        '/questionnaire': (context) => const QuestionnairePage(),
        '/edit_request': (context) {
          final request = ModalRoute.of(context)!.settings.arguments as Request;
          return EditRequestPage(request: request);
        },
        '/edit_offer': (context) {
          final offer = ModalRoute.of(context)!.settings.arguments as Offer;
          return EditOfferPage(offer: offer);
        },
        '/messages': (context) => const MessagesScreen(
          currentUserId: '',
          otherUserId: '',
          otherUserName: '',
        ),

        // Routes de l'administration
        '/admin_home': (context) => const AdminHomePage(),
        '/admin_users': (context) => const UserListPage(),
        '/admin_add_user': (context) => const UserFormPage(),
        '/admin_edit_user': (context) {
          final userId = ModalRoute.of(context)!.settings.arguments as String;
          return UserFormPage(userId: userId);
        },
        '/admin_stock': (context) => const BloodStockPage(),
        '/admin_add_stock': (context) => const BloodBagFormPage(),
        '/admin_edit_stock': (context) {
          final bagId = ModalRoute.of(context)!.settings.arguments as String;
          return BloodBagFormPage(bagId: bagId);
        },
      },
    );
  }
}