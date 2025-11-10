library dataconnect_generated/generated.dart;
import 'package:firebase_data_connect/firebase_data_connect.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

part 'create_user.dart';

part 'list_available_products.dart';

part 'create_review.dart';

part 'get_bakery_details.dart';







class ExampleConnector {
  
  
  CreateUserVariablesBuilder createUser () {
    return CreateUserVariablesBuilder(dataConnect, );
  }
  
  
  ListAvailableProductsVariablesBuilder listAvailableProducts () {
    return ListAvailableProductsVariablesBuilder(dataConnect, );
  }
  
  
  CreateReviewVariablesBuilder createReview ({required String bakeryId, required String comment, required int rating, }) {
    return CreateReviewVariablesBuilder(dataConnect, bakeryId: bakeryId,comment: comment,rating: rating,);
  }
  
  
  GetBakeryDetailsVariablesBuilder getBakeryDetails ({required String bakeryId, }) {
    return GetBakeryDetailsVariablesBuilder(dataConnect, bakeryId: bakeryId,);
  }
  

  static ConnectorConfig connectorConfig = ConnectorConfig(
    'us-east4',
    'example',
    'flutterapplication1',
  );

  ExampleConnector({required this.dataConnect});
  static ExampleConnector get instance {
    return ExampleConnector(
        dataConnect: FirebaseDataConnect.instanceFor(
            connectorConfig: connectorConfig,
            sdkType: CallerSDKType.generated));
  }

  FirebaseDataConnect dataConnect;
}

