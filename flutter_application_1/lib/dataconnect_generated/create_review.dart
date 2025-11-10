part of 'example.dart';

class CreateReviewVariablesBuilder {
  String bakeryId;
  Optional<String> _productId = Optional.optional(nativeFromJson, nativeToJson);
  String comment;
  int rating;

  final FirebaseDataConnect _dataConnect;  CreateReviewVariablesBuilder productId(String? t) {
   _productId.value = t;
   return this;
  }

  CreateReviewVariablesBuilder(this._dataConnect, {required  this.bakeryId,required  this.comment,required  this.rating,});
  Deserializer<CreateReviewData> dataDeserializer = (dynamic json)  => CreateReviewData.fromJson(jsonDecode(json));
  Serializer<CreateReviewVariables> varsSerializer = (CreateReviewVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreateReviewData, CreateReviewVariables>> execute() {
    return ref().execute();
  }

  MutationRef<CreateReviewData, CreateReviewVariables> ref() {
    CreateReviewVariables vars= CreateReviewVariables(bakeryId: bakeryId,productId: _productId,comment: comment,rating: rating,);
    return _dataConnect.mutation("CreateReview", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class CreateReviewReviewInsert {
  final String id;
  CreateReviewReviewInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateReviewReviewInsert otherTyped = other as CreateReviewReviewInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  CreateReviewReviewInsert({
    required this.id,
  });
}

@immutable
class CreateReviewData {
  final CreateReviewReviewInsert review_insert;
  CreateReviewData.fromJson(dynamic json):
  
  review_insert = CreateReviewReviewInsert.fromJson(json['review_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateReviewData otherTyped = other as CreateReviewData;
    return review_insert == otherTyped.review_insert;
    
  }
  @override
  int get hashCode => review_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['review_insert'] = review_insert.toJson();
    return json;
  }

  CreateReviewData({
    required this.review_insert,
  });
}

@immutable
class CreateReviewVariables {
  final String bakeryId;
  late final Optional<String>productId;
  final String comment;
  final int rating;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreateReviewVariables.fromJson(Map<String, dynamic> json):
  
  bakeryId = nativeFromJson<String>(json['bakeryId']),
  comment = nativeFromJson<String>(json['comment']),
  rating = nativeFromJson<int>(json['rating']) {
  
  
  
    productId = Optional.optional(nativeFromJson, nativeToJson);
    productId.value = json['productId'] == null ? null : nativeFromJson<String>(json['productId']);
  
  
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateReviewVariables otherTyped = other as CreateReviewVariables;
    return bakeryId == otherTyped.bakeryId && 
    productId == otherTyped.productId && 
    comment == otherTyped.comment && 
    rating == otherTyped.rating;
    
  }
  @override
  int get hashCode => Object.hashAll([bakeryId.hashCode, productId.hashCode, comment.hashCode, rating.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['bakeryId'] = nativeToJson<String>(bakeryId);
    if(productId.state == OptionalState.set) {
      json['productId'] = productId.toJson();
    }
    json['comment'] = nativeToJson<String>(comment);
    json['rating'] = nativeToJson<int>(rating);
    return json;
  }

  CreateReviewVariables({
    required this.bakeryId,
    required this.productId,
    required this.comment,
    required this.rating,
  });
}

