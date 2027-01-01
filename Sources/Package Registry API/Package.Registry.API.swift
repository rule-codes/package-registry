#if API
    public import Git
    public import Interface
    public import Package_Registry
    public import Version

    extension Package.Registry {

        @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
        public struct API: API.Interface, Sendable {

            public protocol Interface {

                func releases(
                    of package: Package.Registry.Identifier
                ) async throws(Package.Registry.Refusal) -> Package.Registry.Linked<Package.Registry.Releases>

                func release(
                    of package: Package.Registry.Identifier,
                    at version: Version.Semantic
                ) async throws(Package.Registry.Refusal) -> Package.Registry.Linked<Package.Registry.Release>

                func manifest(
                    of package: Package.Registry.Identifier,
                    at version: Version.Semantic,
                    variant: Package.Registry.Manifest.Variant?
                ) async throws(Package.Registry.Refusal) -> Package.Registry.Redirectable<Package.Registry.Manifest>

                func archive(
                    of package: Package.Registry.Identifier,
                    at version: Version.Semantic
                ) async throws(Package.Registry.Refusal) -> Package.Registry.Redirectable<Package.Registry.Archive>

                func identifiers(
                    url: Git.Remote.Location
                ) async throws(Package.Registry.Refusal) -> Package.Registry.Identifiers

                func publish(
                    of package: Package.Registry.Identifier,
                    at version: Version.Semantic,
                    submission: Package.Registry.Submission
                ) async throws(Package.Registry.Refusal) -> Package.Registry.Publication
            }
        }
    }
#endif
