import 'package:flutter/material.dart';

import '../models/dish_model.dart';
import '../models/restaurant_model.dart';
import '../screens/account_screen.dart';
import '../screens/add_destination_information_screen.dart';
import '../screens/add_position_screen.dart';
import '../screens/all_restaurants_screen.dart';
import '../screens/caisse_screen.dart';
import '../screens/cancel_order_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/chat_screen.dart';
import '../screens/courier_asking_screen.dart';
import '../screens/create_shop_screen.dart';
import '../screens/faq_screen.dart';
import '../screens/favoris_screen.dart';
import '../screens/files_and_links_screen.dart';
import '../screens/filter_item_screen.dart';
import '../screens/find_location_screen.dart';
import '../screens/first_step_reset_password.dart';
import '../screens/food_detail_screen.dart';
import '../screens/help_screen.dart';
import '../screens/home_screen.dart';
import '../screens/item_search_screen.dart';
import '../screens/language_screen.dart';
import '../screens/location_permission_screen.dart';
import '../screens/messages_container.dart';
import '../screens/notifications_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/order_done_screen.dart';
import '../screens/order_food_screen.dart';
import '../screens/orders_container.dart';
import '../screens/otp_screen.dart';
import '../screens/password_set_screen.dart';
import '../screens/politics_screen.dart';
import '../screens/profil_creation.dart';
import '../screens/race_screen.dart';
import '../screens/rate_screen.dart';
import '../screens/restaurant_screen.dart';
import '../screens/restaurants_menu_screen.dart';
import '../screens/second_step_reset_password.dart';
import '../screens/shop_detail_screen.dart';
import '../screens/shopping_store_screen.dart';
import '../screens/signin_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/third_party_informations_screen.dart';
import '../screens/final_step_reset_password.dart';

class AppRoutes {
  static const String splash = '/';
  static const String locationpermissionscreen = '/locationpermissionscreen';
  static const String homescreen = '/homescreen';
  static const String signin = '/signin';
  static const String otpscreen = '/otpscreen';
  static const String passwordsetscreen = '/passwordsetscreen';
  static const String shoppingstore = '/shoppingstore';
  static const String onboarding = '/onboarding';
  static const String profilcreation = '/profilcreation';
  static const String chatscreen = '/chatscreen';
  static const String shopdetailscreen = '/shopdetailscreen';
  static const String filesandlinksscreen = '/filesandlinksscreen';
  static const String orderfoodscreen = '/orderfoodscreen';
  static const String favorisscreen = '/favorisscreen';
  static const String ordersscreen = '/ordersscreen';
  static const String messagescreen = '/messagescreen';
  static const String itemsearchscreen = '/itemsearchscreen';
  static const String filteritemscreen = '/filteritemscreen';
  static const String restaurantsmenuscreen = '/restaurantsmenuscreen';
  static const String courieraskingscreen = '/courieraskingscreen';
  static const String racescreen = '/racescreen';
  static const String restaurantscreen = '/restaurantscreen';
  static const String fooddetailscreen = '/fooddetailscreen';
  static const String cartscreen = '/cartscreen';
  static const String caissescreen = '/caissescreen';
  static const String adddestinationinformationscreen =
      '/adddestinationinformationscreen';
  static const String addpositionscreen = '/addpositionscreen';

  static const String thirdpartyinformationsscreen =
      '/thirdpartyinformationsscreen';
  static const String findlocationscreen = '/findlocationscreen';
  static const String accountscreen = '/accountscreen';
  static const String notificationsscreen = '/notificationsscreen';
  static const String languagescreen = '/languagescreen';
  static const String helpscreen = '/helpscreen';
  static const String faqscreen = '/faqscreen';
  static const String politicsscreen = '/politicsscreen';
  static const String cancelorderscreen = '/cancelorderscreen';
  static const String ratescreen = '/ratescreen';
  static const String orderdonescreen = '/orderdonescreen';
  static const String createshopscreen = '/createshopscreen';
  static const String firststepresetpassword = '/firststepresetpassword';
  static const String secondstepresetpassword = '/secondstepresetpassword';
  static const String finalstepresetpassword = '/finalstepresetpassword';
  static const String allrestaurantsscreen = '/allrestaurantsscreen';
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _createRoute(const SplashScreen());
      case onboarding:
        return _createRoute(OnboardingScreen());
      case signin:
        return _createRoute(const SigninScreen());
      case locationpermissionscreen:
        return _createRoute(const LocationPermissionScreen());
      case homescreen:
        return _createRoute(const HomeScreen());
      case favorisscreen:
        return _createRoute(const FavorisScreen());
      // case ordersscreen:
      //   return _createRoute(const OrdersScreen());
      // case messagescreen:
      //   return _createRoute(const MessagesScreen());
      case otpscreen:
        final args = settings.arguments as String;
        return _createRoute(OtpScreen(phoneNumber: args));
      case passwordsetscreen:
        return _createRoute(const PasswordSetScreen());
      case shoppingstore:
        return _createRoute(const ShoppingStoreScreen());
      case profilcreation:
        return _createRoute(const ProfilCreation());
      case chatscreen:
        final args = settings.arguments as Map<String, dynamic>;
        return _createRoute(ChatScreen(
          shopName: args['shopName'],
          shopImage: args['shopImage'],
          item: args['item'],
          isCustomerService: args['isCustomerService'] ?? false,
        ));
      case shopdetailscreen:
        final args = settings.arguments as Map<String, dynamic>;
        return _createRoute(ShopDetailScreen(
          shopName: args['name'],
          shopImage: args['image'],
        ));
      case filesandlinksscreen:
        return _createRoute(const FilesAndLinksScreen());
      case orderfoodscreen:
        return _createRoute(const OrderFoodScreen());
      case itemsearchscreen:
        //final args = settings.arguments as String?;

        final args = settings.arguments as Map<String, dynamic>?;
        final String? foodType = args?['foodType'] ?? "";
        final List<RestaurantModel> restaurants = args?['restaurants'] ?? [];

        //return _createRoute(ItemSearchScreen(
        //foodType: args,
        return _createRoute(ItemSearchScreen(
          foodType: foodType, // Passez le foodType
          restaurants: restaurants, // Passez la liste des restaurants
        ));

      case filteritemscreen:
        return _createRoute(const FilterItemScreen());
      case restaurantsmenuscreen:
        final args = settings.arguments as Map<String, dynamic>;
        return _createRoute(RestaurantsMenuScreen(
          restaurant: args['restaurant'] as RestaurantModel,
        ));
      case restaurantscreen:
        final args = settings.arguments as RestaurantModel;
        return _createRoute(RestaurantScreen(
          restaurant: args,
        ));
      case courieraskingscreen:
        return _createRoute(const CourierAskingScreen());
      case racescreen:
        final args = settings.arguments as Map<String, dynamic>;
        return _createRoute(RaceScreen(
          hasOrder: args['hasOrder'],
          orderItem: args['orderItem'],
        ));
      case fooddetailscreen:
        final args = settings.arguments as DishModel;
        return _createRoute(FoodDetailScreen(
          food: args,
        ));
      case cartscreen:
        return _createRoute(const CartScreen());
      case caissescreen:
        return _createRoute(const CaisseScreen());
      case adddestinationinformationscreen:
        return _createRoute(const AddDestinationInformationScreen());
      case addpositionscreen:
        final args = settings.arguments as Map<String, dynamic>?;
        return _createRoute(AddPositionScreen(
          typePosition: args?['typePosition'],
        ));
      case thirdpartyinformationsscreen:
        return _createRoute(const ThirdPartyInformationsScreen());
      case findlocationscreen:
        return _createRoute(const FindLocationScreen());
      case accountscreen:
        return _createRoute(const AccountScreen());
      case notificationsscreen:
        return _createRoute(const NotificationsScreen());
      case languagescreen:
        return _createRoute(const LanguageScreen());
      case helpscreen:
        return _createRoute(const HelpScreen());
      case faqscreen:
        return _createRoute(const FaqScreen());
      case politicsscreen:
        return _createRoute(const PoliticsScreen());
      case cancelorderscreen:
        return _createRoute(const CancelOrderScreen());
      case ratescreen:
        return _createRoute(const RateScreen());
      case orderdonescreen:
        final args = settings.arguments as Map<String, dynamic>;
        return _createRoute(OrderDoneScreen(
          orderId: args['orderId'],
        ));
      case createshopscreen:
        return _createRoute(const CreateShopScreen());
      case firststepresetpassword:
        return _createRoute(const FirstStepResetPassword());
      case secondstepresetpassword:
        return _createRoute(const SecondStepResetPassword());
      case finalstepresetpassword:
        return _createRoute(const FinalStepResetPassword());
      case allrestaurantsscreen:
        return _createRoute(const AllRestaurantsScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }

  static Route _createRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = 0.0;
        const end = 1.0;
        const curve = Curves.easeIn;
        var tween =
            Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var opacityAnimation = animation.drive(tween);
        return FadeTransition(
          opacity: opacityAnimation,
          child: child,
        );
      },
    );
  }
}
