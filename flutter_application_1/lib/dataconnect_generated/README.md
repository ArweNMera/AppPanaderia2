# dataconnect_generated/generated.dart SDK

## Installation
```sh
flutter pub get firebase_data_connect
flutterfire configure
```
For more information, see [Flutter for Firebase installation documentation](https://firebase.google.com/docs/data-connect/flutter-sdk#use-core).

## Data Connect instance
Each connector creates a static class, with an instance of the `DataConnect` class that can be used to connect to your Data Connect backend and call operations.

### Connecting to the emulator

```dart
String host = 'localhost'; // or your host name
int port = 9399; // or your port number
ExampleConnector.instance.dataConnect.useDataConnectEmulator(host, port);
```

You can also call queries and mutations by using the connector class.
## Queries

### ListAvailableProducts
#### Required Arguments
```dart
// No required arguments
ExampleConnector.instance.listAvailableProducts().execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListAvailableProductsData, void>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.listAvailableProducts();
ListAvailableProductsData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
final ref = ExampleConnector.instance.listAvailableProducts().ref();
ref.execute();

ref.subscribe(...);
```


### GetBakeryDetails
#### Required Arguments
```dart
String bakeryId = ...;
ExampleConnector.instance.getBakeryDetails(
  bakeryId: bakeryId,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<GetBakeryDetailsData, GetBakeryDetailsVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.getBakeryDetails(
  bakeryId: bakeryId,
);
GetBakeryDetailsData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String bakeryId = ...;

final ref = ExampleConnector.instance.getBakeryDetails(
  bakeryId: bakeryId,
).ref();
ref.execute();

ref.subscribe(...);
```

## Mutations

### CreateUser
#### Required Arguments
```dart
// No required arguments
ExampleConnector.instance.createUser().execute();
```



#### Return Type
`execute()` returns a `OperationResult<CreateUserData, void>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await ExampleConnector.instance.createUser();
CreateUserData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
final ref = ExampleConnector.instance.createUser().ref();
ref.execute();
```


### CreateReview
#### Required Arguments
```dart
String bakeryId = ...;
String comment = ...;
int rating = ...;
ExampleConnector.instance.createReview(
  bakeryId: bakeryId,
  comment: comment,
  rating: rating,
).execute();
```

#### Optional Arguments
We return a builder for each query. For CreateReview, we created `CreateReviewBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class CreateReviewVariablesBuilder {
  ...
   CreateReviewVariablesBuilder productId(String? t) {
   _productId.value = t;
   return this;
  }

  ...
}
ExampleConnector.instance.createReview(
  bakeryId: bakeryId,
  comment: comment,
  rating: rating,
)
.productId(productId)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<CreateReviewData, CreateReviewVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await ExampleConnector.instance.createReview(
  bakeryId: bakeryId,
  comment: comment,
  rating: rating,
);
CreateReviewData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String bakeryId = ...;
String comment = ...;
int rating = ...;

final ref = ExampleConnector.instance.createReview(
  bakeryId: bakeryId,
  comment: comment,
  rating: rating,
).ref();
ref.execute();
```

