//
//  WeatherCache.swift
//  WeatherApp
//
//  Created by Anastasiia Bugaeva on 13.04.2026.
//

import CoreData
import Foundation

@MainActor
final class WeatherCache {

    static let shared = WeatherCache()

    private let container: NSPersistentContainer

    private init() {
        let c = NSPersistentContainer(name: "WeatherApp")
        c.loadPersistentStores { _, error in
            if let error {
                assertionFailure("CoreData failed to load: \(error)")
            }
        }
        c.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        container = c
    }

    private var context: NSManagedObjectContext { container.viewContext }

    func save(_ response: WeatherResponse, latitude: Double, longitude: Double)
    {
        let ctx = context
        deleteExisting(latitude: latitude, longitude: longitude, in: ctx)

        guard
            let entity = NSEntityDescription.entity(
                forEntityName: "CachedWeather",
                in: ctx
            ),
            let json = encode(response)
        else { return }

        let object = NSManagedObject(entity: entity, insertInto: ctx)
        object.setValue(latitude, forKey: "latitude")
        object.setValue(longitude, forKey: "longitude")
        object.setValue(Date(), forKey: "savedAt")
        object.setValue(json, forKey: "json")

        try? ctx.save()
    }

    func load(latitude: Double, longitude: Double) -> (
        response: WeatherResponse, savedAt: Date
    )? {
        let request = NSFetchRequest<NSManagedObject>(
            entityName: "CachedWeather"
        )
        request.predicate = NSPredicate(
            format: "latitude == %lf AND longitude == %lf",
            latitude,
            longitude
        )
        request.fetchLimit = 1

        guard let object = (try? context.fetch(request))?.first,
            let json = object.value(forKey: "json") as? String,
            let savedAt = object.value(forKey: "savedAt") as? Date,
            let response = decode(json)
        else { return nil }

        return (response, savedAt)
    }
}

extension WeatherCache {

    fileprivate func deleteExisting(
        latitude: Double,
        longitude: Double,
        in ctx: NSManagedObjectContext
    ) {
        let request = NSFetchRequest<NSManagedObject>(
            entityName: "CachedWeather"
        )
        request.predicate = NSPredicate(
            format: "latitude == %lf AND longitude == %lf",
            latitude,
            longitude
        )

        (try? ctx.fetch(request))?.forEach { ctx.delete($0) }
    }
}

extension WeatherCache {

    fileprivate func encode(_ response: WeatherResponse) -> String? {
        let mirror = CodableWeatherResponse(response)
        guard let data = try? JSONEncoder().encode(mirror) else { return nil }

        return String(data: data, encoding: .utf8)
    }

    fileprivate func decode(_ json: String) -> WeatherResponse? {
        guard let data = json.data(using: .utf8),
            let mirror = try? JSONDecoder().decode(
                CodableWeatherResponse.self,
                from: data
            )
        else { return nil }

        return mirror.toWeatherResponse()
    }
}
