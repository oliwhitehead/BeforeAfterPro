import Foundation
import SwiftData

enum ModelStore {
    private static var schema: Schema {
        // Keep the starter entity in the schema so existing stores retain their records.
        Schema([Job.self, PhotoPair.self, BusinessProfile.self, Item.self, JobReferenceCounter.self])
    }

    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Self.schema
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory,
            cloudKitDatabase: .none
        )
        return try ModelContainer(for: schema, configurations: [configuration])
    }

    static func makeContainer(at storeURL: URL) throws -> ModelContainer {
        let schema = Self.schema
        let configuration = ModelConfiguration(schema: schema, url: storeURL, cloudKitDatabase: .none)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
