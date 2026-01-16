# Rick and Morty iOS App

A production-style SwiftUI feature that lists Rick and Morty characters, supports search and filtering, and navigates to a details screen.

## Requirements

- iOS 16.0+
- Xcode

## How to Run

1. Unzip the repository
2. Open `RickAndMorty.xcodeproj` in Xcode
3. Select a simulator or device (You must have a registered device on your Developer Account)
4. Press `Cmd + R` to build and run

Note: If an Xcode error appears, go to Signing & Capabilities then change the Team to march your account

### Running Tests

- Press `Cmd + U` to run all unit tests

## Architecture

### Pattern: MVVM + Clean Architecture

I chose MVVM with Clean Architecture because SwiftUI works good with MVVM for presentation purposes, using @ObservableObjects to update the view makes the view state always aligned with the available data.

The Clean Arquitecture separates the layers for a more testable and scalable structure:

```
RickAndMorty/
├── App/                    # App, DI Container, Coordinator
├── Presentation/           # Views and ViewModels
├── Domain/                 # Entities and Repository Protocols
└── Data/                   # Repository implementations and Networking
```

- **Presentation**: Views and ViewModels handle UI logic
- **Domain**: Entities and protocols define business rules
- **Data**: Repository implementations handle API calls

This approach scales well for adding new features/screens without having the need to write boilerplate code, but might need some additional layers depending on the project context and team size. In this case VIPER or Clean Swift (VIP) would work better for very large team and codebase, because they add extra layers that would prevent "god classes" like huge ViewModels making it easier to maintain and test.

## Dependency Injection

For this project I used a simple constructor *Dependency Injection Container* along with Protocols to depend on abstractions not concrete implementations.
The DI Container is created on the App startup and uses the initializers to pass the respective dependencies, this makes possible to Mock services/repositories for testing purposes.
Every ViewModel depends on a Protocol so we can use the app on a mocked version or use it for UITests/UnitTests.

Example:
let container = DIContainer()
let exampleViewModel = container.makeExampleViewModel()

## Testing

- **ViewModel Tests**: State transitions, pagination reset, corner cases 
- **Repository Tests**: JSON decoding, error handling

Those tests were created to make sure the business logic is fully working by focusing on all of the real user possible actions inside the app: search, filter, navigate to details, visualize data.
I've used mocked data to rely on a deterministic context (ex: MockCharacterRepository()), as for the Repository tests, they were implemented to check the correct implementation of decoding logic and failure handling.

For the context of this application would be even better to implement UITests to check all the UI cases when presenting states and if the content is matching what it should. On a larger app with complex navigation the UITests would help to make sure everything is well connected and the app is correctly presenting the data.

## Observability

All the possible states of views are being presented to the final user with loading, empty, error and presentedData directly into the UI, this way the user always knows what is happening to the application.

There are some things to add on a real production context like *Logging* to make bug/crash tracking easier and *Analytics* to understand the user behavior inside the app

## Security

There is no current operation that would lead the app to crash or any unmapped state, no force-unwrapping or sensitive data.
On a Production environment would be a different case, we would need:
- API Key management with Keychain to avois use of a String to store it
- Use of Environment Variables to deal with Production, UAT, Test... 

## Improvements

Some nice to have features would to be able to save favorite characters, see more images of locations and episodes, and add character to compare with another.

To improve the user experience would also be very important to add accessibility features like VoiceOver and Dynamic Type, polish the animations and transitions to have a smooth feeling while using the app.

I would like to improve the UI itself, giving more detail and focus on the characters, I like to add animations and haptic feedback so the user has this "AHA!" feeling while using the app and I think that this is very important, because just doing it for the "Engineering" purpose makes no sense for me, the final user is the meaning of creating apps afterall.
