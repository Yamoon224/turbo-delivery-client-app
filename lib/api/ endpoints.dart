class Endpoints {
  static const String baseUrl =
      'http://147.79.101.226:8001/api/V1/turbo/customer';
  static const String baseUrlResto =
      'http://147.79.101.226:8080/api/V1/turbo/resto';

  static const String baseUrlErp = 'http://147.79.101.226:8000/api/turbo/erp';
  static const String baseUrlFileServe =
      'http://147.79.101.226:8080/api/serve/file/logo/';
  static const String baseUrlFileServeResto =
      'http://147.79.101.226:8080/api/serve/file/';
  static const String baseUrlFileServeCustomer =
      'http://147.79.101.226:8001/api/serve/file/';
  static const String baseUrlFileServeErp =
      'http://147.79.101.226:8000/api/serve/file/';

  static const String stepOne = '/user/register/step/one';
  static const String stepTwo = '/user/register/step/two';
  static const String stepThree = '/user/register/step/three';
  static const String stepFour = '/user/register/step/four';
  static const String refreshToken = '/user/refresh/token';
  static const String login = '/user/login';
  static const String authProfile = '/user/profile';
  static const String updateProfile = '/user/update/profile';
  static const String gender = '/user/gender';
  static const String resetPasswordStepOne = '/user/forget/password/step/one';
  static const String resetPasswordStepTwo = '/user/forget/password/step/two';
  static const String resetPasswordStepFinal =
      '/user/forget/password/step/final';
  static const String getAllFood = '/resto/get/all/food';
  static const String getFoodDetail = '/resto/get/plat/detail/';
  static const String getFoodByRestaurant = '/resto/get/plat/by';
  static const String addToCart = '/commande/add/cart';
  static const String updateCart = '/commande/user/update/cart';
  static const String getCart = '/commande/cart';
  static const String getAddressEnums = '/commande/address/enums';
  static const String addAddress = '/commande/address/add';
  static const String addRecipient = '/commande/recipient/add';
  static const String payMethodEnums = '/commande/paymethod/enums';
  static const String createOrder = '/commande/create/order';
  static const String getOrder = '/commande/user/orders';
  static const String getOrderDetails = '/commande/user/order';
  static const String getAllPrice = '/plat/all/price';
  static const String getAddress = '/commande/get/address';
  static const String getRecipients = '/commande/get/recipients';
  static const String clearCart = '/commande/user/clean/cart/item';

//C.RESTAURANT ENDPOINT
  static const String foodType = '/resto/get/collection';

  static const String listResto = '/resto/get/all/0';

  static const String filterFood = '/resto/plat/filter';

  static const String searchResto = '/resto/search';
  static const String searchFoodInResto = '/resto/plat/search';
  static const String detailsResto = '/resto/detail/';
  static const String getRestoDrink = '/resto/get/resto/drink/';

  static const String allPrice = '/plat/all/price';

//C.FAVORY ENDPOINT
  static const String addFav = '/favory/add';

  static const String userFavList = '/favory/list';

  static const String deleteRestoreFav = '/favory/delete/restore/';
  static const String serviceFee = '/parametre/frais/service';
  static const String deliveryFee = '/frais/livraison/get/by/location';
}
