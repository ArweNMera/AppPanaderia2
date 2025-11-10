part of 'example.dart';

class GetBakeryDetailsVariablesBuilder {
  String bakeryId;

  final FirebaseDataConnect _dataConnect;
  GetBakeryDetailsVariablesBuilder(this._dataConnect, {required  this.bakeryId,});
  Deserializer<GetBakeryDetailsData> dataDeserializer = (dynamic json)  => GetBakeryDetailsData.fromJson(jsonDecode(json));
  Serializer<GetBakeryDetailsVariables> varsSerializer = (GetBakeryDetailsVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetBakeryDetailsData, GetBakeryDetailsVariables>> execute() {
    return ref().execute();
  }

  QueryRef<GetBakeryDetailsData, GetBakeryDetailsVariables> ref() {
    GetBakeryDetailsVariables vars= GetBakeryDetailsVariables(bakeryId: bakeryId,);
    return _dataConnect.query("GetBakeryDetails", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetBakeryDetailsBakery {
  final String id;
  final String name;
  final String address;
  final String openingHours;
  final String phoneNumber;
  final String? websiteUrl;
  final String? profileImageUrl;
  final String? description;
  final List<GetBakeryDetailsBakeryProductsOnBakery> products_on_bakery;
  final List<GetBakeryDetailsBakeryReviewsOnBakery> reviews_on_bakery;
  GetBakeryDetailsBakery.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']),
  address = nativeFromJson<String>(json['address']),
  openingHours = nativeFromJson<String>(json['openingHours']),
  phoneNumber = nativeFromJson<String>(json['phoneNumber']),
  websiteUrl = json['websiteUrl'] == null ? null : nativeFromJson<String>(json['websiteUrl']),
  profileImageUrl = json['profileImageUrl'] == null ? null : nativeFromJson<String>(json['profileImageUrl']),
  description = json['description'] == null ? null : nativeFromJson<String>(json['description']),
  products_on_bakery = (json['products_on_bakery'] as List<dynamic>)
        .map((e) => GetBakeryDetailsBakeryProductsOnBakery.fromJson(e))
        .toList(),
  reviews_on_bakery = (json['reviews_on_bakery'] as List<dynamic>)
        .map((e) => GetBakeryDetailsBakeryReviewsOnBakery.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetBakeryDetailsBakery otherTyped = other as GetBakeryDetailsBakery;
    return id == otherTyped.id && 
    name == otherTyped.name && 
    address == otherTyped.address && 
    openingHours == otherTyped.openingHours && 
    phoneNumber == otherTyped.phoneNumber && 
    websiteUrl == otherTyped.websiteUrl && 
    profileImageUrl == otherTyped.profileImageUrl && 
    description == otherTyped.description && 
    products_on_bakery == otherTyped.products_on_bakery && 
    reviews_on_bakery == otherTyped.reviews_on_bakery;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, name.hashCode, address.hashCode, openingHours.hashCode, phoneNumber.hashCode, websiteUrl.hashCode, profileImageUrl.hashCode, description.hashCode, products_on_bakery.hashCode, reviews_on_bakery.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    json['address'] = nativeToJson<String>(address);
    json['openingHours'] = nativeToJson<String>(openingHours);
    json['phoneNumber'] = nativeToJson<String>(phoneNumber);
    if (websiteUrl != null) {
      json['websiteUrl'] = nativeToJson<String?>(websiteUrl);
    }
    if (profileImageUrl != null) {
      json['profileImageUrl'] = nativeToJson<String?>(profileImageUrl);
    }
    if (description != null) {
      json['description'] = nativeToJson<String?>(description);
    }
    json['products_on_bakery'] = products_on_bakery.map((e) => e.toJson()).toList();
    json['reviews_on_bakery'] = reviews_on_bakery.map((e) => e.toJson()).toList();
    return json;
  }

  GetBakeryDetailsBakery({
    required this.id,
    required this.name,
    required this.address,
    required this.openingHours,
    required this.phoneNumber,
    this.websiteUrl,
    this.profileImageUrl,
    this.description,
    required this.products_on_bakery,
    required this.reviews_on_bakery,
  });
}

@immutable
class GetBakeryDetailsBakeryProductsOnBakery {
  final String id;
  final String name;
  final double price;
  final String? description;
  final String? imageUrl;
  final bool? isAvailable;
  GetBakeryDetailsBakeryProductsOnBakery.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']),
  price = nativeFromJson<double>(json['price']),
  description = json['description'] == null ? null : nativeFromJson<String>(json['description']),
  imageUrl = json['imageUrl'] == null ? null : nativeFromJson<String>(json['imageUrl']),
  isAvailable = json['isAvailable'] == null ? null : nativeFromJson<bool>(json['isAvailable']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetBakeryDetailsBakeryProductsOnBakery otherTyped = other as GetBakeryDetailsBakeryProductsOnBakery;
    return id == otherTyped.id && 
    name == otherTyped.name && 
    price == otherTyped.price && 
    description == otherTyped.description && 
    imageUrl == otherTyped.imageUrl && 
    isAvailable == otherTyped.isAvailable;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, name.hashCode, price.hashCode, description.hashCode, imageUrl.hashCode, isAvailable.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    json['price'] = nativeToJson<double>(price);
    if (description != null) {
      json['description'] = nativeToJson<String?>(description);
    }
    if (imageUrl != null) {
      json['imageUrl'] = nativeToJson<String?>(imageUrl);
    }
    if (isAvailable != null) {
      json['isAvailable'] = nativeToJson<bool?>(isAvailable);
    }
    return json;
  }

  GetBakeryDetailsBakeryProductsOnBakery({
    required this.id,
    required this.name,
    required this.price,
    this.description,
    this.imageUrl,
    this.isAvailable,
  });
}

@immutable
class GetBakeryDetailsBakeryReviewsOnBakery {
  final String id;
  final String customerId;
  final String? comment;
  final int rating;
  final Timestamp createdAt;
  GetBakeryDetailsBakeryReviewsOnBakery.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  customerId = nativeFromJson<String>(json['customerId']),
  comment = json['comment'] == null ? null : nativeFromJson<String>(json['comment']),
  rating = nativeFromJson<int>(json['rating']),
  createdAt = Timestamp.fromJson(json['createdAt']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetBakeryDetailsBakeryReviewsOnBakery otherTyped = other as GetBakeryDetailsBakeryReviewsOnBakery;
    return id == otherTyped.id && 
    customerId == otherTyped.customerId && 
    comment == otherTyped.comment && 
    rating == otherTyped.rating && 
    createdAt == otherTyped.createdAt;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, customerId.hashCode, comment.hashCode, rating.hashCode, createdAt.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['customerId'] = nativeToJson<String>(customerId);
    if (comment != null) {
      json['comment'] = nativeToJson<String?>(comment);
    }
    json['rating'] = nativeToJson<int>(rating);
    json['createdAt'] = createdAt.toJson();
    return json;
  }

  GetBakeryDetailsBakeryReviewsOnBakery({
    required this.id,
    required this.customerId,
    this.comment,
    required this.rating,
    required this.createdAt,
  });
}

@immutable
class GetBakeryDetailsData {
  final GetBakeryDetailsBakery? bakery;
  GetBakeryDetailsData.fromJson(dynamic json):
  
  bakery = json['bakery'] == null ? null : GetBakeryDetailsBakery.fromJson(json['bakery']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetBakeryDetailsData otherTyped = other as GetBakeryDetailsData;
    return bakery == otherTyped.bakery;
    
  }
  @override
  int get hashCode => bakery.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if (bakery != null) {
      json['bakery'] = bakery!.toJson();
    }
    return json;
  }

  GetBakeryDetailsData({
    this.bakery,
  });
}

@immutable
class GetBakeryDetailsVariables {
  final String bakeryId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetBakeryDetailsVariables.fromJson(Map<String, dynamic> json):
  
  bakeryId = nativeFromJson<String>(json['bakeryId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetBakeryDetailsVariables otherTyped = other as GetBakeryDetailsVariables;
    return bakeryId == otherTyped.bakeryId;
    
  }
  @override
  int get hashCode => bakeryId.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['bakeryId'] = nativeToJson<String>(bakeryId);
    return json;
  }

  GetBakeryDetailsVariables({
    required this.bakeryId,
  });
}

