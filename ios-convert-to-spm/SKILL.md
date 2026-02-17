---
name: ios-convert-to-spm
description: Converts an existing Xcode app project to use Swift Package Manager for the main app target by moving app code into a local Swift package and linking it. Use when the user wants to convert an Xcode project to SPM, migrate app code to a Swift package, or base an iOS app on SwiftPM.
---

# Convert Xcode Project to Swift Package Manager

Use this workflow to move an existing Xcode app's code into a local Swift package and have the app target depend on that package. The result: app code lives in an SPM package (e.g. `App/`) and the `.xcodeproj` only wires the app target to the package product.

## Workflow

### 1. Choose package layout and name

- **Package name**: Use `App` unless the user wants another name (e.g. `Core`, `MyAppLib`).
- **Location**: Place the package **inside** the same folder that is the project's file-system-synchronized root (e.g. if the root is `MyApp/`, create `MyApp/App/`). Xcode will discover the package from that path.

### 2. Create Swift package structure

Under that root, create:

```
App/
├── Package.swift
├── Sources/
│   └── App/
│       └── (app Swift files go here)
└── Tests/
    └── AppTests/
        └── AppTests.swift
```

- **Package.swift** (if user specified, adjust platforms and Swift tools version to match the project, otherwise use the default here):

```swift
// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "App",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "App", targets: ["App"]),
    ],
    targets: [
        .target(name: "App"),
        .testTarget(name: "AppTests", dependencies: ["App"]),
    ]
)
```

- **Tests/AppTests/AppTests.swift** (minimal test so the package builds):

```swift
import Testing
@testable import App

@Test func example() async throws {
    // Add tests as needed.
}
```

### 3. Move app sources into the package

- Move **all** app Swift sources except the `@main` entry (e.g. `ContentView.swift`) into `App/Sources/App/`.
- Keep in the Xcode project (or add to package resources): `@main` entry swift file, asset catalogs, entitlements, Info.plist, and any non-Swift files that must be in the app bundle.
- If the app uses resources (images, JSON, etc.), add them under e.g. `Sources/App/Resources/` and in `Package.swift` set `resources: [.process("Resources")]` on the `App` target.
- In the `@main` entry Swift file, add `import App`

### 4. Update the Xcode project to use the package

Edit **only** `ProjectName.xcodeproj/project.pbxproj`. No web search or external docs are needed. Add the local Swift package by making these five edits. Use three new unique IDs (24-char hex-style, consistent with existing IDs in the file; e.g. same prefix as other objects).

**4.1. Add a PBXBuildFile** (in the `PBXBuildFile` section at the top of `objects`):

```
		<ID_BUILD> /* App in Frameworks */ = {isa = PBXBuildFile; productRef = <ID_PRODUCT> /* App */; };
```

**4.2. Add the build file to the app target’s Frameworks phase**  
In `PBXFrameworksBuildPhase` for the app target, add `<ID_BUILD> /* App in Frameworks */` to the `files` array.

**4.3. Add the product dependency to the app target**  
In `PBXNativeTarget` for the app target, set `packageProductDependencies` to include `<ID_PRODUCT> /* App */` (replace an empty `()` or append to the list).

**4.4. Add the package reference to the project**  
In `PBXProject`, add a `packageReferences` array (or append to it) with `<ID_REF> /* XCLocalSwiftPackageReference "App" */`. Place it e.g. after `mainGroup` and before `productRefGroup` (or `preferredProjectObjectVersion` if present).

**4.5. Add two new sections** (before `XCConfigurationList`):

**XCLocalSwiftPackageReference** (path is relative to the directory containing the `.xcodeproj`):

```
/* Begin XCLocalSwiftPackageReference section */
		<ID_REF> /* XCLocalSwiftPackageReference "App" */ = {
			isa = XCLocalSwiftPackageReference;
			relativePath = App;
		};
/* End XCLocalSwiftPackageReference section */
```

**XCSwiftPackageProductDependency** (`productName` must match the library name in `Package.swift`):

```
/* Begin XCSwiftPackageProductDependency section */
		<ID_PRODUCT> /* App */ = {
			isa = XCSwiftPackageProductDependency;
			package = <ID_REF> /* XCLocalSwiftPackageReference "App" */;
			productName = App;
		};
/* End XCSwiftPackageProductDependency section */
```

**ID summary:**

| Placeholder   | Use for |
|--------------|--------|
| `<ID_BUILD>` | PBXBuildFile for "App in Frameworks", and in Frameworks phase `files` |
| `<ID_PRODUCT>` | XCSwiftPackageProductDependency; also `productRef` in PBXBuildFile and `packageProductDependencies` on the app target |
| `<ID_REF>`   | XCLocalSwiftPackageReference; also `packageReferences` in PBXProject and `package` in XCSwiftPackageProductDependency |

If the package or product has a different name (e.g. `Core`), replace `App` in the comments, `relativePath`, and `productName` with that name.

### 5. Verify

- Create a run.js file based on the run.js in ./scripts folder, and update the scheme and proj name in the created run.js file to match the current project.
- `chmod +x ./run.js`
- Run `./run.js`

## Summary checklist

- [ ] Create `App/` (or chosen name) under the synced root with `Package.swift`, `Sources/App/`, `Tests/AppTests/`.
- [ ] Move app Swift sources into `Sources/App/`; handle resources in `Package.swift` if needed.
- [ ] Update xcodeproj to include the App package.
- [ ] Create run.js and verify with `./run.js`
