---
name: ios-mini-redux
description: Build an iOS feature using Mini Redux architecture. Use when the user wants to build a feature or a screen and mentions mini redux or redux.
---

If the project doesn't have MiniRedux (swift-mini-redux) in the Package.swift yet, add it for them. Add .`package(url: "https://github.com/ba01ei/swift-mini-redux", exact: "0.2.1"),` to the top level `dependencies` of the package, then add `.product(name: "MiniRedux", package: "swift-mini-redux"),` to the `dependencies` of the target.

If the project doesn't use Package.swift, exit and recommend the user to use `ios-convert-to-spm` skill to convert the project to SPM.

Once MiniRedux is included, use `import MiniRedux`.

The core idea of MiniRedux is that each view is backed by a store. All business logic should be in the store. To display some updatable content, the view uses `store.someProperty`; to handle an action, the view calls `store.send(.someAction)`, e.g. `store.send(.someButtonTapped)`.

Once we have MiniRedux added to package.swift (resolve the package if necessary to get the library on the disk), check README.md in MiniRedux package (downloaded on disk through spm) on how to use it. Search the code if necessary.

When you implement, follow these best practices:

1. the action names should be past tense words or phrases indicating what happened (not what the action is about to do). E.g. if the action is triggered when user taps button abc, then it should be capped abcTapped.

2. the store name should match the view name. E.g. `CounterView` should have a `CounterStore`.

3. make sure that all business logic are implemented in the store rather than view. The view should not have any `@State var` other than the store. E.g. if we want to implement a sheet that the view can present, instead of adding a `@State var presentingSheet`, we should add `var presentingSheet` in the store, and make the store a `@Bindable var` and call `.sheet(isPresented: $store.presentingSheet) { ... }`

4. when there is any async operation, avoid using Combine or `.publisher` effect of . Try to use async/await. In the MiniRedux store, return a `.run` effect to run the async function with await.

5. if there is a helper function that's generic, reusable, and not tied to a view, make a separate helper file and implement the function there, instead of in the store. Ideally it's a static function defined like `enum SomeHelper { static func someFunction() {} }`.